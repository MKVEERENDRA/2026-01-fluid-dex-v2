# Finding: 15-Bit Timestamp Wraparound Causes Stale Dynamic Fees on Idle Pools

## Severity: Low (Known Issue — Acknowledged by Fluid Team)

## Summary

The dynamic fee mechanism stores `lastUpdateTimestamp` using only 15 bits (`block.timestamp & X15`), wrapping every **32,768 seconds (~9.1 hours)**. If a pool with dynamic fees (Fee Version 1) has **zero trading activity** for exactly 32,768 seconds (or any multiple: 65,536s, 98,304s, etc.), the decay calculation computes `timeElapsed_ = 0`, causing `netPriceImpact` to remain at full strength. The next innocent trader pays **elevated, stale dynamic fees** that should have fully decayed to zero hours ago.

**No attacker needed** — this is a natural occurrence for low-volume pools during weekends, holidays, or off-peak hours.

## Sherlock Audit Status

> [!IMPORTANT]  
> This issue was **already identified and acknowledged** in the Sherlock `2026-01-fluid-dex-v2` audit contest. The Fluid team confirmed:
> - The 15-bit truncation is **intentional** for gas optimization
> - The stale fee scenario is considered **"unlikely"** and **"acceptable"**
> - The team would **intervene manually** (creating an internal position) to help affected users if it occurs

## Vulnerability Detail

### Root Cause: 15-Bit Timestamp Storage

[controllerModuleInternals.sol:87](file:///home/web3/projects/2026-01-fluid-dex-v2-MKVEERENDRA/fluid-contracts/contracts/protocols/dexV2/dexTypes/common/d3d4common/controllerModuleInternals.sol#L87):

```solidity
((block.timestamp & X15) << DSL.BITS_DEX_V2_VARIABLES2_LAST_UPDATE_TIMESTAMP);
// "We only store the least significant 15 bits of the timestamp"
```

`X15 = 0x7FFF = 32,767`. This means `block.timestamp mod 32768`, wrapping every ~9.1 hours.

### Decay Calculation

[helpers.sol:169-205](file:///home/web3/projects/2026-01-fluid-dex-v2-MKVEERENDRA/fluid-contracts/contracts/protocols/dexV2/dexTypes/common/d3d4common/helpers.sol#L169-L205):

```solidity
uint256 newLastUpdateTimestamp_ = block.timestamp & X15;  // Current time mod 32768
uint256 lastUpdateTimestamp_ = (dexVariables2_ >> ...) & X15;  // Stored time mod 32768

if (newLastUpdateTimestamp_ < lastUpdateTimestamp_) {
    timeElapsed_ = X15 + 1 + newLastUpdateTimestamp_ - lastUpdateTimestamp_; // Handles SINGLE wrap
} else {
    timeElapsed_ = newLastUpdateTimestamp_ - lastUpdateTimestamp_;
}

// Decay logic:
if (timeElapsed_ < decayTimeRemaining_) {
    netPriceImpact_ = (netPriceImpact_ * (decayTimeRemaining_ - timeElapsed_)) / decayTimeRemaining_;
} else {
    netPriceImpact_ = 0; // Full decay
}
```

### The Bug: Multiple Wraps

The wraparound handler only accounts for **a single wrap**. For exact multiples of 32,768 seconds:

```
Example: Pool idle for exactly 32,768 seconds
─────────────────────────────────────────────
Last swap at T = 100:  stored = 100 & 0x7FFF = 100
Next swap at T + 32768 = 32868:  stored = 32868 & 0x7FFF = 100

timeElapsed_ = 100 - 100 = 0  ← SHOULD BE 32,768!

Result: netPriceImpact_ × (60 - 0) / 60 = netPriceImpact_  ← NO DECAY
```

| Real Elapsed | Wrapped `timeElapsed_` | Expected Decay | Actual Decay |
|---|---|---|---|
| 32,768s (1 wrap) | **0** | 100% (full) | **0%** (none!) |
| 32,773s (1 wrap + 5s) | **5** | 100% (full) | **8.3%** (almost none) |
| 65,536s (2 wraps) | **0** | 100% (full) | **0%** (none!) |
| 30,000s (< 1 wrap) | **30,000** | 100% (full) | **100%** ✅ |

### State Persistence

The stale `netPriceImpact` is written back to storage via `_updateDynamicFeeVariables` → `_dexVariables2` at [swapModuleInternals.sol:328](file:///home/web3/projects/2026-01-fluid-dex-v2-MKVEERENDRA/fluid-contracts/contracts/protocols/dexV2/dexTypes/common/d3d4common/swapModuleInternals.sol#L326-L330):

```solidity
_dexVariables2[params_.dexType][params_.dexId] = 
    (params_.dexVariables2 & ~(X102 << DSL.BITS_DEX_V2_VARIABLES2_ACTIVE_LIQUIDITY)) | 
    (activeLiquidity_ << DSL.BITS_DEX_V2_VARIABLES2_ACTIVE_LIQUIDITY);
```

## Impact

### Who Is Affected (Without Any Attacker)

A **natural, non-malicious scenario**:

1. **Friday 5PM**: Large swap in USDT/USDC pool → spikes `netPriceImpact`, `decayTimeRemaining = 60s`
2. **Pool goes idle** for the weekend (low-volume stablecoin pair on L2)
3. **Saturday 2:08 AM** (~9.1 hours later): First trader comes back at exactly T + 32768
4. **Protocol calculates** `timeElapsed_ = 0` → zero decay → full elevated fee still active
5. **Trader pays elevated dynamic fee** from Friday's price spike, ~9 hours stale

### Practical Likelihood

| Chain / Pool Type | Likelihood of 9h+ Inactivity |
|---|---|
| L1 ETH/USDC (high volume) | Very Low |
| L2 niche stablecoin pair | **Medium** |
| L2 low-cap token pair | **High** |
| Any pool during low-activity periods (holidays, weekends) | **Medium** |

### Economic Impact Per Occurrence

- The stale `netPriceImpact` causes the dynamic fee to be calculated as if a recent large trade just happened
- Fee can be anywhere from `minFee` to `maxFee` depending on the stale impact magnitude
- For a pool with `minFee=100 (0.01%)` and `maxFee=2000 (0.2%)`, the overcharge per affected swap could be up to **0.19% extra** (= `maxFee - minFee`)
- On a 100K swap: up to **$190 overcharge**

### Self-Correcting Nature

The bug is **transient** — after the first affected swap, the `lastUpdateTimestamp` gets reset to the current time, and subsequent swaps behave normally until the next 32,768s idle period.

## Proof of Concept

Add this test to [d3Test.t.sol](file:///home/web3/projects/2026-01-fluid-dex-v2-MKVEERENDRA/fluid-contracts/test/foundry/dexV2/d3/d3Test.t.sol):

```solidity
// Step 1: Swap to spike netPriceImpact
_swapIn(dexKey_, swapParams_);  // Fee = normal

// Step 2: Wait exactly 32768 seconds (1 full 15-bit wrap)
vm.warp(block.timestamp + 32768);

// Step 3: Next swap sees ZERO decay — pays full elevated fee
_swapIn(dexKey_, swapParams_);  // Fee = ELEVATED (should be normal after 9h!)

// Step 4: Wait 100 seconds (normal, < 1 wrap)
vm.warp(block.timestamp + 100);

// Step 5: This swap sees full decay — back to normal
_swapIn(dexKey_, swapParams_);  // Fee = normal ✅ (decay works correctly)
```

## Recommendation

Since this is a **known, accepted trade-off** by the Fluid team:

1. **Document prominently** in deployment guides that pool operators should be aware of the 9.1-hour idle window
2. **Controller mitigation**: Controllers using `fetchDynamicFee` should implement their own full-timestamp tracking to override stale fees from the inbuilt mechanism
3. **Monitoring**: Set up alerts for pools that go idle for >8 hours with non-zero `netPriceImpact` to proactively clear the state via a dust swap
4. **Long-term fix**: Consider using more bits for the timestamp (e.g., 32 bits = ~136 years, minimal gas overhead)
