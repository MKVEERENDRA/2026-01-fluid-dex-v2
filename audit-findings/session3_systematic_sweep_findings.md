# Session 3 — Systematic Sweep Findings

## Summary

This document captures all findings from the third systematic audit sweep of the Fluid DEX V2 and Money Market protocols. The sweep covered:

- `base/core/main.sol` (`settle()`, `startOperation()`, `operateAdmin()`)
- `base/core/helpers.sol` (`_callLiquidityLayer()`, `_updateSettledAmountsOnStorage()`)
- `callbackModule/main.sol` + `helpers.sol`
- `operateModule/helpers.sol` + `main.sol`
- `liquidateModule/main.sol`
- `adminModule/main.sol`
- `d1d2common/helpers.sol`
- `d3d4common/helpers.sol`, `controllerModuleInternals.sol`, `swapModuleInternals.sol`
- `moneyMarket/core/base/main.sol` (fallback auth model)
- `moneyMarket/core/other/helpers.sol`

---

## Finding 1 — CONFIRMED FALSE POSITIVE: Admin Module Access Control

**Previous Assessment:** Critical — admin functions only protected by `_onlyDelegateCall`, not `_onlyGovernance`.

**Corrected Assessment:** NOT a vulnerability.

**Analysis:** The `FluidMoneyMarket.fallback()` function (base/main.sol line 254-260) gates ALL admin calls:

```solidity
fallback() external {
    if (_isAuth[msg.sender] == 1 || _getGovernanceAddr() == msg.sender) {
        _spell(ADMIN_MODULE_IMPLEMENTATION, msg.data);
    } else {
        revert FluidMoneyMarketError(ErrorTypes.Base__Unauthorized);
    }
}
```

Only addresses in `_isAuth` (authorized addresses) or governance can reach the admin module. The `_onlyDelegateCall` modifier inside the admin module is a secondary guard ensuring the function is called via delegatecall (not directly on the implementation). The access control is correctly enforced at the proxy level.

**Status:** FALSE POSITIVE — no vulnerability.

---

## Finding 2 — LOW: `_userStoredTokenAmount` Fallback — Temporary Token Lock

**Location:** `contracts/protocols/dexV2/base/core/main.sol` lines 181-193

**Description:** When the Liquidity layer call fails in `settle()` AND `netAmount_ < 0` (tokens going out to user), the protocol stores the owed tokens in `_userStoredTokenAmount[BASE_SLOT][to_][token_]` instead of transferring them:

```solidity
} else if (netAmount_ < 0) {
    // Net tokens going out to user - skip the transfer
    if (borrowAmount_ != 0) _unaccountedBorrowAmount[BASE_SLOT][token_] += borrowAmount_;
    // Since the call is failing we'll skip the transfer and store the amount in the contract
    _userStoredTokenAmount[BASE_SLOT][to_][token_] += uint256(-netAmount_);
    emit LogSettle(address(0), token_, 0, 0, -netAmount_, to_);
}
```

**Issue:** There is no explicit public withdrawal function for `_userStoredTokenAmount`. The stored amount can only be consumed via a future `settle()` call where `storeAmount_` is negative (unstoring). If the Liquidity layer remains in a failed state for an extended period, users cannot recover their owed tokens.

**Severity:** Low — requires Liquidity layer failure, which is an external dependency. The fallback is intentional but lacks a direct recovery path.

**Recommendation:** Add a dedicated `withdrawStoredTokens(address token_)` function that allows users to claim their stored amounts directly, bypassing the Liquidity layer.

---

## Finding 3 — CONFIRMED LOW: D3/D4 Position Cap Drift (Rounding Asymmetry)

**Location:** `contracts/protocols/moneyMarket/core/callbackModule/helpers.sol`

**Description:** When D3/D4 position liquidity increases, the cap is updated with `ROUND_UP`:
```solidity
currentMaxRawAdjustedAmount0_ += SPM.getAmount0Delta(..., ROUND_UP);
// stored as ROUND_UP
```

When liquidity decreases, the cap is updated with `ROUND_DOWN` for the delta but `ROUND_UP` for storage:
```solidity
currentMaxRawAdjustedAmount0_ -= SPM.getAmount0Delta(..., ROUND_DOWN);
// stored as ROUND_UP
```

This means each deposit/withdraw cycle leaves the stored cap slightly higher than the actual amount. Over many cycles, the cap drifts upward, allowing slightly more liquidity than intended.

**Severity:** Low — bounded by coefficient precision (~1 bit per operation), not exploitable for significant cap bypass.

---

## Finding 4 — CONFIRMED LOW: D3 Liquidation Price Discrepancy

**Location:** `contracts/protocols/moneyMarket/core/liquidateModule/main.sol`

**Description:** D3 collateral seizure uses the DEX pool's `sqrtPriceX96` (pool spot price) to calculate token amounts, while the Health Factor calculation uses oracle prices. If the pool price diverges significantly from the oracle price, a liquidator can exploit this discrepancy:

- If pool price > oracle price: Liquidator receives more token0 than the oracle-based HF calculation assumes, getting a better deal.
- If pool price < oracle price: Liquidator receives less token0, potentially making liquidation unprofitable.

**Severity:** Low/Medium — requires significant pool price deviation from oracle. The protocol's price change limits (`_verifySqrtPriceX96ChangeLimits`) partially mitigate this, but oracle and pool prices can still diverge.

---

## Finding 5 — CONFIRMED LOW: D4 Liquidation Reverts When No Fees Available

**Location:** `contracts/protocols/moneyMarket/core/liquidateModule/main.sol` (D4 fee seizure path)

**Description:** D4 positions can only have fees seized during liquidation. If no fees are stored (`feeStoredToken0_ == 0 && feeStoredToken1_ == 0`), the liquidation reverts, creating a temporary DoS for liquidating D4 positions that have not yet accrued fees.

**Severity:** Low — D4 positions accrue fees over time; this only affects newly created positions or positions that have had all fees collected.

---

## Finding 6 — NEW MEDIUM: `changeEmode` Does Not Validate D3/D4 Position Tick Ranges Against New Emode Cap Configs

**Location:** `contracts/protocols/moneyMarket/core/base/main.sol` lines 77-186

**Description:** The `changeEmode()` function allows users to switch their NFT position's emode. It validates that collateral/debt classes are consistent between emodes (lines 106-175), but does NOT validate that existing D3/D4 positions' tick ranges are within the new emode's allowed tick range (`minTick`/`maxTick` in `positionCapConfigs_`).

```solidity
// changeEmode only checks:
if (
    ((_getTokenConfigs(currentEmode_, token0Index_) >> MSL.BITS_TOKEN_CONFIGS_COLLATERAL_CLASS) & X3) != 
    ((_getTokenConfigs(newEmode_, token0Index_) >> MSL.BITS_TOKEN_CONFIGS_COLLATERAL_CLASS) & X3)
) {
    revert FluidMoneyMarketError(ErrorTypes.Base__InvalidParams);
}
// NO tick range validation for D3/D4 positions
```

The tick range check is enforced in `_checkAndUpdateCapsForD3D4LiquidityIncrease()` (callbackModule/helpers.sol lines 136-143):
```solidity
if (tickLower_ < minTick_ || tickUpper_ > maxTick_) revert();
```

But this check is only called during liquidity increases, not during `changeEmode`.

**Impact:** A user could:
1. Create a D3/D4 position in emode A with tick range `[-887272, 887272]` (full range, allowed in emode A).
2. Switch to emode B where the allowed tick range is `[-100000, 100000]`.
3. Their position now has a tick range outside the emode B cap, bypassing the tick range restriction.
4. They can continue adding liquidity to this position in the new emode without the tick range being re-validated (since the position already exists).

**Note:** The tick range restriction is per-DEX pool (keyed by `positionId_ = keccak256(abi.encode(D3_POSITION_TYPE, dexKey_))`), not per-emode. So if the same DEX pool is used across emodes, the restriction is the same. However, if different emodes configure different `positionCapConfigs_` for the same DEX pool, this bypass is possible.

**Severity:** Medium — depends on whether different emodes configure different tick range restrictions for the same DEX pool. If they do, this allows bypassing the tick range restriction.

**Recommendation:** In `changeEmode()`, for each D3/D4 position, validate that the position's tick range is within the new emode's `positionCapConfigs_` tick range.

---

## Finding 7 — NEW LOW: `_beforeCreatingIsolatedCollateralPosition` Does Not Validate Existing D3 Positions Against Isolated Cap

**Location:** `contracts/protocols/moneyMarket/core/operateModule/helpers.sol` lines 21-72

**Description:** When a user adds an isolated collateral for the first time (Case 2 in `_beforeCreatingIsolatedCollateralPosition`), the function checks existing NORMAL_BORROW positions against the isolated cap (lines 40-61). However, it does NOT check existing D3 positions (smart collateral) or D4 positions (smart debt) against the isolated cap.

```solidity
for (uint256 i_ = 1; i_ <= numberOfPositions_; i_++) {
    uint256 stepPositionData_ = _positionData[nftId_][i_];
    uint256 stepPositionType_ = (stepPositionData_ >> MSL.BITS_POSITION_DATA_POSITION_TYPE) & X5;
    if (stepPositionType_ == D4_POSITION_TYPE) {
        revert(); // smart debt not allowed
    } else if (stepPositionType_ == NORMAL_BORROW_POSITION_TYPE) {
        // Updates isolated cap for normal borrow
        ...
    }
    // D3 positions are NOT checked against isolated cap
}
```

**Impact:** A user with existing D3 positions could add an isolated collateral without the D3 position's liquidity being counted against the isolated cap. This could allow exceeding the isolated collateral's debt cap.

**Severity:** Low — D3 positions are smart collateral (not debt), so the isolated cap for debt may not apply. However, if the protocol intends to count D3 liquidity against isolated caps, this is a gap.

---

## Finding 8 — INFORMATIONAL: `_calcCenterPrice` Underflow in Unchecked Block

**Location:** `contracts/protocols/dexV2/dexTypes/common/d1d2common/helpers.sol` lines 209-215

**Description:** In `_calcCenterPrice`, when the center price is shifting downward:
```solidity
unchecked {
    oldCenterPrice_ = oldCenterPrice_ > priceShift_ ? oldCenterPrice_ - priceShift_ : 0;
}
```

The comment acknowledges that `oldCenterPrice_` could reach 0 if a lot of time has passed (pool has no swaps for many days/weeks). This is handled gracefully by falling through to the "shifting fully done" case. No vulnerability, but worth noting as a design edge case.

---

## Summary Table

| # | Finding | Severity | Status |
|---|---------|----------|--------|
| 1 | Admin Module Access Control | ~~Critical~~ | FALSE POSITIVE |
| 2 | `_userStoredTokenAmount` Fallback Token Lock | Low | Confirmed |
| 3 | D3/D4 Cap Drift (Rounding) | Low | Confirmed |
| 4 | D3 Liquidation Price Discrepancy | Low/Medium | Confirmed |
| 5 | D4 Liquidation Reverts on No Fees | Low | Confirmed |
| 6 | `changeEmode` Tick Range Bypass | Medium | New |
| 7 | Isolated Cap Missing D3 Check | Low | New |
| 8 | `_calcCenterPrice` Zero Underflow | Info | Confirmed |

---

## Modules Cleared (No Issues Found)

- `settle()` math — all paths verified correct, including `_depositSettle` with `feeAccrued > amount`
- `_callLiquidityLayer()` — all branches verified correct
- `_updateSettledAmountsOnStorage()` — correct
- `_borrowSettle()` / `_paybackSettle()` / `_withdrawSettle()` / `_feeSettle()` — all correct
- `startOperation()` / `operate()` — reentrancy guards and post-checks robust
- `_priceDiffCheck()` — 5% oracle limit enforced correctly
- `_verifyMint()` / `_verifyRedeem()` — bounds correct
- `_getAmountOut()` / `_getAmountIn()` — standard AMM math, correct
- `_updateFeeVersion0()` / `_updateFeeVersion1()` — parameter validation correct
- `_updateFetchDynamicFeeFlag()` — correct
- `_checkAndUpdateCapsForD3D4LiquidityIncrease()` — tick range and cap checks correct
- `_updatePositionCapsForD3D4LiquidityDecrease()` — no underflow risk
- `_updateFeeStoredWithNewFeeAccrued()` — overflow check present (line 62)
- `_updateAndCollectFees()` — correct
- `_handleD3PositionDeletion()` — isolated collateral cleanup correct
- `changeEmode()` — collateral/debt class validation correct (tick range gap noted in Finding 6)
- `_getTokenConfigs()` — emode fallback logic correct
- `_validateDebtForEmode()` — correct
- `_deletePosition()` — swap-and-delete pattern correct
- `_decodeD3D4PositionData()` — tick sign encoding/decoding correct
