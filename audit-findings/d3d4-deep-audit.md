# Fluid DEX V2 D3/D4 & Money Market — Security Audit Findings (New)

**Date:** 2026-02-17**Auditor:** Security Review — Deep Code Analysis**Scope:** D3/D4 DEX types, Money Market (operate, callback, liquidation modules), associated helpers**Methodology:** Line-by-line code review, adversarial state analysis, cross-contract interaction tracing

> [!NOTE]
> This report contains **new findings only**, complementing the existing [TRUE_POSITIVES.md](file:///home/web3/projects/2026-01-fluid-dex-v2-MKVEERENDRA/audit-findings/TRUE_POSITIVES.md) (M-001 through D-002).

---

## H-001: D4 Liquidation Withdrawal Only Seizes Fees — Debt Remains Untouched

**Severity:** HIGH
**Location:** [liquidateModule/main.sol:505-617](file:///home/web3/projects/2026-01-fluid-dex-v2-MKVEERENDRA/fluid-contracts/contracts/protocols/moneyMarket/core/liquidateModule/main.sol#L505-L617)

### Root Cause

When a D4 position is used as the **withdrawal target** (collateral seizure) during liquidation, the liquidator only receives accrued LP fees. The D4 position's underlying debt is never reduced because the `actionData` encodes zeros for the liquidity change:

your scope is dexV2 d3 d4 types and moneymarkey and its libaraie sand internal files You are a
  senior smart contract security auditor.

  Approach this review as if real funds are at risk.

  Do not assume the code is safe.
  Do not assume the developers are correct.
  Do not rely on comments for correctness.

  Your job is to:

- Analyze the full system behavior.
- Trace state transitions.
- Evaluate economic logic.
- Consider adversarial interactions.
- Identify any condition that could lead to loss of funds, privilege escalation, denial of
  service, broken invariants, or unintended value transfer.

  Rules:

- Think step-by-step before concluding.
- Consider multi-transaction attack paths.
- Consider cross-contract interactions.
- Consider edge cases and boundary conditions.
- Consider upgradeability and initialization risks if applicable.
- Consider realistic attacker capabilities.
- Do not speculate without reasoning.

  For every issue found:

1. Title
2. Severity (Critical / High / Medium / Low / Informational)
3. Root cause
4. Exploit scenario (step-by-step)
5. Impact
6. Recommended mitigation

  If no critical issues exist:

- Identify design weaknesses.
- Identify trust assumptions.
- Identify economic fragili

```solidity
// liquidateModule/main.sol:610 — Only fee collection, no debt reduction
s_.actionData = abi.encode(
    0,  // ← token0 amount change = 0 
    0,  // ← token1 amount change = 0
    feeAmountToken0_,   // fee seized
    feeAmountToken1_,   // fee seized
    params_.to
);
```

Compare to D3 as withdrawal target (lines 395-477), where actual liquidity is removed from the position proportional to `withdrawValue`.

### Exploit Scenario

1. User creates NFT with Normal Supply (collateral) + D4 position (smart debt + fee accrual)
2. D4 position accrues 100 USDC in fees over time
3. Price moves → HF drops below 1.0
4. Liquidator pays back some debt, tries to seize D4 collateral (fees)
5. Liquidator receives 100 USDC fees. D4 debt position of e.g., 50,000 USDC equivalent remains completely untouched
6. If the remaining Normal Supply collateral cannot cover the remaining debt, the position enters bad debt
7. Future liquidation attempts on this D4 position will revert at line 614-616 because fees are now 0

### Impact

Positions where D4 is the only available withdrawal target can become unliquidatable after fees are exhausted, causing permanent bad debt accumulation.

### Recommendation

Consider allowing partial debt unwinding of D4 positions during liquidation, not just fee seizure. Alternatively, ensure D4 positions always coexist with sufficient D3 or Normal Supply collateral.

---

## M-004: Position Cap Decrease Can Underflow Due to BigNumber Compression Loss

**Severity:** MEDIUM
**Location:** [callbackModule/helpers.sol:189-225](file:///home/web3/projects/2026-01-fluid-dex-v2-MKVEERENDRA/fluid-contracts/contracts/protocols/moneyMarket/core/callbackModule/helpers.sol#L189-L225)

### Root Cause

On **increase**, the position cap is stored using `toBigNumber(ROUND_UP)`:

```solidity
// Line 178 — increase path stores with ROUND_UP
BM.toBigNumber(currentMaxRawAdjustedAmount0_, DEFAULT_COEFFICIENT_SIZE, DEFAULT_EXPONENT_SIZE, ROUND_UP)
```

On **decrease**, the stored value is decompressed with `fromBigNumber()` (lossy), then the precise delta is subtracted:

```solidity
// Lines 196-203 — decrease path subtracts precise delta
currentMaxRawAdjustedAmount0_ = BM.fromBigNumber(currentMaxRawAdjustedAmount0_, ...); 
currentMaxRawAdjustedAmount0_ -= SPM.getAmount0Delta(sqrtPriceLower, sqrtPriceUpper, liquidity, ROUND_DOWN);
```

The problem: `fromBigNumber(toBigNumber(x, ROUND_UP))` may produce a value **less** than the original `x` that was added. Since the subtraction uses the precise delta (which equals the original increase amount rounded down), the decompressed stored value could be smaller than the delta, causing underflow.

### Impact

Arithmetic underflow would revert, blocking legitimate withdraw/payback operations. This is a DoS vector — a carefully constructed position with specific tick ranges that maximize BigNumber compression loss could become stuck.

### Recommendation

Add a saturating subtraction:

```solidity
uint256 delta_ = SPM.getAmount0Delta(sqrtPriceLower, sqrtPriceUpper, liquidity, ROUND_DOWN);
currentMaxRawAdjustedAmount0_ = delta_ > currentMaxRawAdjustedAmount0_ ? 0 : currentMaxRawAdjustedAmount0_ - delta_;
```

---

## M-005: HF Calculation Uses Oracle Price for Position Composition — Diverges from Pool Price

**Severity:** MEDIUM (Design Trade-off)
**Location:** [other/helpers.sol:899-920](file:///home/web3/projects/2026-01-fluid-dex-v2-MKVEERENDRA/fluid-contracts/contracts/protocols/moneyMarket/core/other/helpers.sol#L899-L920) vs [liquidateModule/main.sol:398-477](file:///home/web3/projects/2026-01-fluid-dex-v2-MKVEERENDRA/fluid-contracts/contracts/protocols/moneyMarket/core/liquidateModule/main.sol#L398-L477)

### Root Cause

The HF calculation derives `sqrtPriceX96` from **oracle prices**:

```solidity
// other/helpers.sol:899 — oracle-derived price for HF
uint256 sqrtPriceX96_ = _calculateSqrtPriceX96(
    vhf_.token0Price, vhf_.token1Price,  // ← Oracle prices
    token0SupplyExchangePrice_, token1SupplyExchangePrice_, ...
);
// Used to determine token0/token1 split in the position
(token0SupplyAmount_, token1SupplyAmount_, ...) = _getD3SupplyAmounts(..., sqrtPriceX96: sqrtPriceX96_);
```

But the liquidation seizure uses `AT_POOL_PRICE` (actual DEX pool price):

```solidity
// liquidateModule/main.sol — pool price for actual withdrawal
sqrtPriceX96: AT_POOL_PRICE  // ← Actual pool price
```

When oracle and pool prices diverge (e.g., after a large swap), the HF assessment says "healthy" while actual liquidation seizure yields less value, or vice versa.

### Impact

- **Over-estimation:** If oracle price implies more value in a favourable token than the pool actually has, HF appears healthier than reality. Position should be liquidatable but isn't.
- **Under-estimation:** If oracle reports lower value, position appears liquidatable when it's actually healthy, enabling unfair liquidation.

### Recommendation

Document this as a known trade-off. Consider adding a circuit breaker if oracle-pool divergence exceeds a threshold.

---

## M-006: Fee Collection Transfers Tokens Before HF Check (Pattern Concern)

**Severity:** LOW-MEDIUM
**Location:** [callbackModule/main.sol:48-181](file:///home/web3/projects/2026-01-fluid-dex-v2-MKVEERENDRA/fluid-contracts/contracts/protocols/moneyMarket/core/callbackModule/main.sol#L48-L181)

### Root Cause

Fee collection path (`amount0_ == 0 && amount1_ == 0`) transfers fees to the user via `_feeSettle()` before the HF check:

```solidity
// Transfer first
_feeSettle(dexKey_.token0, ..., to_);  // Tokens leave
_feeSettle(dexKey_.token1, ..., to_);

// Check after
if (s_.isOperate) {
    _checkHf(s_.nftId, IS_OPERATE);  // Line 180 — reverts if HF < 1
}
```

### Mitigating Factors

1. `_handleMsgDetails` modifier acts as reentrancy guard (sets `_msgSender`)
2. If `_checkHf` reverts, entire transaction reverts including the transfer (atomic)
3. For D4 fee collection, the `isOperate` flag gates which cases check HF

### Impact

Low practical impact due to transaction atomicity. The pattern is safe but deviates from check-effects-interactions best practice.

---

## L-001: Reserve/Debt Ratio Check in `unchecked` Block

**Severity:** LOW
**Location:** [d4/other/helpers.sol:38-55](file:///home/web3/projects/2026-01-fluid-dex-v2-MKVEERENDRA/fluid-contracts/contracts/protocols/dexV2/dexTypes/d4/other/helpers.sol#L38-L55)

```solidity
unchecked {
    if (debt_ > (reserve_ * TWO_DECIMALS) || reserve_ > (debt_ * TWO_DECIMALS)) 
        revert ...;
}
```

`reserve_ * 100` could wrap around for very large values. However, upstream `_verifyAdjustedAmountLimits` caps values at `X86`, making practical overflow impossible. **Informational only.**

---

## L-002: Dynamic Fee 15-Bit Timestamp Wraps Every ~9.1 Hours

**Severity:** LOW
**Location:** [d3d4common/helpers.sol:169-182](file:///home/web3/projects/2026-01-fluid-dex-v2-MKVEERENDRA/fluid-contracts/contracts/protocols/dexV2/dexTypes/common/d3d4common/helpers.sol#L169-L182)

```solidity
uint256 newLastUpdateTimestamp_ = block.timestamp & X15;  // 0-32767 seconds
```

Wrap-around handling exists at line 174, but if no swap occurs for >9.1 hours, the elapsed time calculation yields the minimum possible interpretation. Dynamic fee decay will be slower than intended during very low-activity periods. **Informational only — functions correctly within design parameters.**

---

## L-003: Position Index Shift During Liquidation — Narrow Edge Case

**Severity:** LOW
**Location:** [liquidateModule/main.sol:236-241](file:///home/web3/projects/2026-01-fluid-dex-v2-MKVEERENDRA/fluid-contracts/contracts/protocols/moneyMarket/core/liquidateModule/main.sol#L236-L241)

When a payback position is deleted during liquidation, the last position is swapped into the deleted slot:

```solidity
if (v_.positionDeleted && params_.withdrawPositionIndex == v_.numberOfPositions) {
    params_.withdrawPositionIndex = params_.paybackPositionIndex;
}
```

Only the specific case where `withdrawPositionIndex == numberOfPositions` is handled. This is correct because only the last position gets moved during deletion. Other positions are unaffected. **Code is correct — documented for completeness.**

---

## Summary

| ID              | Finding                                           | Severity             | Confidence   |
| --------------- | ------------------------------------------------- | -------------------- | ------------ |
| **H-001** | D4 liquidation only seizes fees, debt untouched   | **HIGH**       | High         |
| **M-004** | Cap decrease underflow from BigNumber compression | **MEDIUM**     | High         |
| **M-005** | Oracle vs. pool price divergence in HF            | **MEDIUM**     | High         |
| **M-006** | Fee transfer before HF check                      | **LOW-MEDIUM** | Medium       |
| **L-001** | unchecked mul in reserve/debt ratio               | **LOW**        | Mitigated    |
| **L-002** | 15-bit timestamp wraps every ~9h                  | **LOW**        | By design    |
| **L-003** | Position index shift edge case                    | **LOW**        | Code correct |
