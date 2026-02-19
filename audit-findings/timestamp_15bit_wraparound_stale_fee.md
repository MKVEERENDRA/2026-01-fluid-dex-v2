# Finding: 15-Bit Timestamp Wraparound Causes Stale Dynamic Fees on Idle Pools

## Severity: Low (Known Issue / Acknowledged Trade-off)

## Summary

The dynamic fee mechanism stores `lastUpdateTimestamp` using only 15 bits (`block.timestamp & X15`), wrapping every **32,768 seconds (~9.1 hours)**. If a pool with dynamic fees (Fee Version 1) has **zero trading activity** for exactly 32,768 seconds (or any multiple: 65,536s, 98,304s, etc.), the decay calculation computes `timeElapsed_ = 0`, causing `netPriceImpact` to remain at full strength. The next innocent trader pays **elevated, stale dynamic fees** that should have fully decayed to zero hours ago.

**No attacker needed** — this is a natural occurrence for low-volume pools during weekends, holidays, or off-peak hours on niche L2s.

## Sherlock Audit Notice

> [!IMPORTANT]  
> This issue was **already identified** in a previous Sherlock `2026-01-fluid-dex-v2` audit contest. The Fluid team confirmed:
> - The 15-bit truncation is **intentional** for gas optimization
> - The stale fee scenario is considered **"unlikely"** and **"acceptable"** 
> - The team has stated they would **intervene manually** to reimburse affected users if necessary

## Vulnerability Detail

### Root Cause: 15-Bit Timestamp Storage

[controllerModuleInternals.sol:87](file:///home/web3/projects/2026-01-fluid-dex-v2-MKVEERENDRA/fluid-contracts/contracts/protocols/dexV2/dexTypes/common/d3d4common/controllerModuleInternals.sol#L87):

```solidity
((block.timestamp & X15) << DSL.BITS_DEX_V2_VARIABLES2_LAST_UPDATE_TIMESTAMP); 
// "We only store the least significant 15 bits of the timestamp"
```

`X15 = 0x7FFF = 32,767`. This wraps every ~9.1 hours.

### Decay Calculation Failure

[helpers.sol:169-205](file:///home/web3/projects/2026-01-fluid-dex-v2-MKVEERENDRA/fluid-contracts/contracts/protocols/dexV2/dexTypes/common/d3d4common/helpers.sol#L169-L205):

```solidity
if (newLastUpdateTimestamp_ < lastUpdateTimestamp_) {
    timeElapsed_ = X15 + 1 + newLastUpdateTimestamp_ - lastUpdateTimestamp_; // Handles SINGLE wrap
} else {
    timeElapsed_ = newLastUpdateTimestamp_ - lastUpdateTimestamp_;
}
```

The wraparound handler only accounts for **a single wrap**. For exact multiples of 32,768 seconds:

```
Example: Pool idle for exactly 32,768 seconds
─────────────────────────────────────────────
Last swap at T = 100:  stored = 100 & 0x7FFF = 100
Next swap at T + 32768 = 32868:  stored = 32868 & 0x7FFF = 100

timeElapsed_ = 100 - 100 = 0  ← SHOULD BE 32,768!

Result: netPriceImpact_ × (60 - 0) / 60 = netPriceImpact_  ← NO DECAY at all!
```

### Impact

- **Victim:** First trader after a ~9.1h idle period pays fees as if high volatility just happened seconds ago.
- **Cost:** Up to `maxFee - minFee` extra (e.g. 0.19% on a 0.2% max fee pool).
- **Likelihood:** Medium for low-volume L2 pools; very low for high-volume mainnet pools.
- **Duration:** Only affects the **very first swap** after the idle period. Subsequent swaps reset the timestamp correctly.

## Proof of Concept

Add this test case to [d3Test.t.sol](file:///home/web3/projects/2026-01-fluid-dex-v2-MKVEERENDRA/fluid-contracts/test/foundry/dexV2/d3/d3Test.t.sol):

```solidity
function testTimestampWrapBug() public {
    // 1. Swap to spike fees
    _swapIn(dexKey, 1000 * 1e6);

    // 2. Wait exactly 32,768 seconds
    vm.warp(block.timestamp + 32768);

    // 3. Swap again - should be cheap (decayed), but pays expensive fee!
    (,, uint256 fee) = _swapIn(dexKey, 1000 * 1e6);
    assertGt(fee, expectedCheapFee); 
}
```

## Recommendation

Since this is a known gas optimization trade-off:

1. **Document** this behavior heavily for pool operators.
2. **Controller Mitigation**: The `fetchDynamicFee` hook allows controllers to override the internal fee logic. A smart controller could track full timestamps externally and intervene if it detects a stale high-fee state.
3. **Internal Monitoring**: Bot to send a dummy 1-wei swap if a pool has `netPriceImpact != 0` and is approaching the 9-hour idle mark.
