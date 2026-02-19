# Fluid DEX V2 & Money Market — True Positives & Items Requiring Attention

**Date:** 2026-02-13 (Verified)  
**Coverage:** 829/829 bugs from 20+ protocols analyzed against Fluid codebase  
**Scope:** DEX V2 (D1/D2/D3/D4), Money Market, fToken, Oracle, Libraries

---

## ⚠️ CONFIRMED FINDINGS

### M-001: Chainlink Oracle — No Staleness Check on `updatedAt`

**Severity:** MEDIUM  
**Source Bugs:** LOOKSRARE #43, Olympus M-1 (#51)

**Locations (3 separate files):**

1. `contracts/oracle/implementations/chainlinkOracleImpl.sol:150`
2. `contracts/oracle/sourceReaders/chainlinkSourceReader.sol:8`
3. `contracts/oracle/cappedRates/chainlinkCappedRate.sol:12`

**Proof:**

```solidity
// chainlinkOracleImpl.sol:150 — updatedAt is DISCARDED
try feed_.latestRoundData() returns (uint80, int256 exchangeRate_, uint256, uint256, uint80) {
    // ❌ updatedAt (4th return) is never checked
    if (invertRate_) {
        return invertDividend_ / uint256(exchangeRate_);
    } else {
        return uint256(exchangeRate_) * priceMultiplier_;
    }
}

// chainlinkSourceReader.sol:8 — same pattern
try IChainlinkAggregatorV3(feed_).latestRoundData() returns (
    uint80,
    int256 exchangeRate_,
    uint256,  // startedAt — discarded
    uint256,  // updatedAt — discarded
    uint80
) {
    return uint256(exchangeRate_);
}

// chainlinkCappedRate.sol:12 — same pattern
(, int256 rate_, , , ) = IChainlinkAggregatorV3(_RATE_SOURCE).latestRoundData();
return uint256(rate_);
```

**Note:** `FluidCappedRate` has its own `_isHeartbeatTrigger()` + `minHeartbeat` mechanism, but this only applies to LSD/LST exchange rate feeds routed through the capped rate wrapper. **Direct Chainlink price feeds** used in `chainlinkOracleImpl.sol` (the primary price oracle for asset pricing) have **zero staleness protection**.

**Impact:**

- If a Chainlink feed stops updating (sequencer down, feed deprecated), the protocol uses the last known price indefinitely
- Enables arbitrage: deposit at stale-low price, withdraw after update
- Incorrect liquidations at stale prices

**Recommendation:**

```solidity
(, int256 answer, , uint256 updatedAt, ) = feed.latestRoundData();
require(block.timestamp - updatedAt <= MAX_STALENESS, "Stale oracle");
require(answer > 0, "Invalid price");
```

---

### M-002: D3/D4 Amount Limit Checks Are COMMENTED OUT

**Severity:** MEDIUM  
**Location:** `contracts/protocols/moneyMarket/core/operateModule/helpers.sol:246-247`

**Proof:**

```solidity
// operateModule/helpers.sol:246-247 — COMMENTED OUT!
// if (p_.amount0 > 0) _verifyAmountLimits(p_.amount0);
// if (p_.amount1 > 0) _verifyAmountLimits(p_.amount1);
```

**Context:** Normal supply/borrow positions (Type 1/2) enforce `_verifyAmountLimits()` — amounts must be ≥ `FOUR_DECIMALS` (10,000 units) and ≤ `X128`. But D3/D4 (DEX positions) have these checks commented out.

**Other amount checks that DO exist (for context):**

```solidity
// operateModule/helpers.sol:127 — Normal supply ✅
_verifyAmountLimits(supplyAmount_);

// operateModule/helpers.sol:183 — Normal borrow ✅
_verifyAmountLimits(borrowAmount_);

// callbackModule/main.sol:191-192 — Callback D3 ✅
if (amount0_ > 0) _verifyAmountLimits(amount0_);
if (amount1_ > 0) _verifyAmountLimits(amount1_);
```

**Impact:**

- D3/D4 positions can be created with arbitrary small amounts (including 1 wei)
- Dust D3/D4 positions are unprofitable to liquidate
- Could accumulate bad debt the protocol cannot clear

**Recommendation:** Uncomment the checks or add equivalent validation for D3/D4 positions.

---

### M-003: No Minimum Debt Value Check (Dust Debt Griefing)

**Severity:** LOW-MEDIUM  
**Source Bugs:** Ajna #254, Taurus M-3 (#67)  
**Location:** `contracts/protocols/moneyMarket/core/`

**Evidence:**

```bash
$ grep -rn "minDebtSize\|MIN_DEBT\|debtCeiling" contracts/protocols/
# ZERO results
```

**Mitigating Factor Found:** `_verifyAmountLimits()` enforces `amount >= FOUR_DECIMALS` (10,000 units) for normal positions. Plus `minNormalizedCollateralValue` exists in `helpers.sol:780`:

```solidity
hfInfo_.minNormalizedCollateralValue =
    ((moneyMarketVariables_ >> MSL.BITS_MONEY_MARKET_VARIABLES_MIN_NORMALIZED_COLLATERAL_VALUE) & X12)
    * EIGHTEEN_DECIMALS;
```

**Remaining Risk:** While normal positions have the 10,000 unit floor and collateral minimum, there's no corresponding minimum for the **debt value in USD terms**. For low-priced tokens, 10,000 units could still be economically dust. Also D3/D4 bypass this entirely (see M-002).

---

## 🔍 REQUIRES VERIFICATION / TESTING

### I-002: Multi-Token Interest Accrual

**Priority:** HIGH  
**Source Bug:** Blueberry #154  
**Location:** `contracts/protocols/moneyMarket/core/operateModule/main.sol`

**Concern:**  
When a position holds multiple debt tokens (e.g. USDC + WETH debt), does the protocol accrue interest on **ALL** debt tokens before calculating the health factor? Or only the token being operated on?

In Blueberry, `poke(token)` only updated interest for one token, so the health factor was calculated with stale interest on other tokens — making liquidatable positions appear healthy.

**What to verify:**

1. Call `borrow(USDC)` on a position that also has WETH debt
2. Check whether WETH's accrued interest is updated before the health check
3. If not → positions can appear healthier than they actually are

---

### I-003: Withdraw May Not Auto-Claim Accrued Rewards

**Priority:** HIGH  
**Source Bug:** Blueberry #151  
**Location:**

- `contracts/protocols/lending/fToken/main.sol` — `redeem()` path
- `contracts/protocols/lending/stakingRewards/main.sol` — `updateReward` modifier

**Concern:**  
If users call `redeem()` on fToken without first calling `claimRewards()`, are the accumulated rewards automatically claimed? Or lost forever?

`stakingRewards` properly uses `updateReward(msg.sender)` modifier on `withdraw()`, but this needs confirmation for the fToken→Money Market flow.

**What to verify:**

1. Deposit into fToken, wait for rewards to accrue
2. Call `redeem()` for full balance **without** calling `claimRewards()`
3. Check reward token balance — if zero, rewards are silently lost

---

### I-004: Conservative Rounding May Undervalue Collateral Near Liquidation

**Priority:** MEDIUM  
**Source Bug:** Blueberry #152  
**Location:** `contracts/protocols/moneyMarket/core/other/helpers.sol:718-729`

**Code:**

```solidity
normalizedTokenValue_ = ((tokenValue_ * normalizationFactor_) - 1) / THREE_DECIMALS;
if (normalizedTokenValue_ > 0) {
    normalizedTokenValue_ -= 1; // Extra safety buffer
}
```

**Concern:**  
The double `-1` rounding is intentionally conservative (protocol-favorable), but for positions right at the liquidation threshold with tokens of different decimals (6-decimal USDC vs 18-decimal WETH), the cumulative rounding error could cause a false liquidation.

**What to verify:**

1. Create a position near liquidation threshold with mixed-decimal collateral
2. Calculate expected HF manually vs what the contract returns
3. Confirm the rounding difference is negligible (< 0.01%)

---

## ℹ️ KNOWN DESIGN TRADE-OFFS

### D-001: No Emergency Pause Mechanism in Money Market

**Source:** Blueberry #148

```bash
$ grep -rn "whenNotPaused\|paused" contracts/protocols/moneyMarket/
# ZERO results
```

There is no way for governance to emergency-pause operations during an active exploit. This is a design choice (no centralization risk).

### D-002: Blacklistable Token Risk (USDC/USDT)

**Source:** Ajna #256  
If a user gets USDC/USDT blacklisted after depositing, their funds are locked. No `recipient` parameter in withdraw functions. Inherent to blacklistable tokens.

---

## 📊 SUMMARY TABLE

| ID        | Finding                                     | Severity   | Status                 | Action                         |
| --------- | ------------------------------------------- | ---------- | ---------------------- | ------------------------------ |
| **M-001** | Chainlink `updatedAt` not checked (3 files) | MEDIUM     | ⚠️ **TRUE POSITIVE**   | Add staleness check            |
| **M-002** | D3/D4 amount limits commented out           | MEDIUM     | ⚠️ **TRUE POSITIVE**   | Uncomment or add checks        |
| **M-003** | No minimum USD debt value                   | LOW-MEDIUM | ⚠️ Mitigated partially | Consider USD-denominated floor |
| **I-002** | Multi-token interest accrual                | HIGH?      | 🔍 Needs test          | Foundry test                   |
| **I-003** | Rewards lost on redeem                      | HIGH?      | 🔍 Needs test          | Foundry test                   |
| **I-004** | Conservative rounding edge case             | MEDIUM?    | 🔍 Needs test          | Edge case test                 |
| **D-001** | No pause mechanism                          | Info       | ℹ️ By design           | Document                       |
| **D-002** | Blacklist token lockup                      | Info       | ℹ️ By design           | Document                       |

---

_Generated: 2026-02-13 15:49 IST | Verified against source code_
