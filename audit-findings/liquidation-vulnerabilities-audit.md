# Fluid Money Market — Liquidation Vulnerability Audit

**Date:** 2026-02-13  
**Scope:** `contracts/protocols/moneyMarket/core/liquidateModule/`, `operateModule/`, `callbackModule/`, `other/helpers.sol`  
**Reference:** [Dacian — DeFi Liquidation Vulnerabilities](https://dacian.me/defi-liquidation-vulnerabilities)

---

## Summary Matrix

| #   | Vulnerability Class                                               | Status           | Severity      | Details                                                                    |
| --- | ----------------------------------------------------------------- | ---------------- | ------------- | -------------------------------------------------------------------------- |
| 1   | No Liquidation Incentive                                          | ✅ **MITIGATED** | —             | Per-token liquidation penalty exists                                       |
| 2   | No Incentive To Liquidate Small Positions                         | ⚠️ **PRESENT**   | Medium        | Minimum collateral value check only during operate, not during liquidation |
| 3   | Profitable User Withdraws All Collateral                          | ✅ **MITIGATED** | —             | HF check on every withdrawal                                               |
| 4   | No Mechanism To Handle Bad Debt                                   | 🔴 **PRESENT**   | High          | No insurance fund, no bad debt socialization                               |
| 5   | Partial Liquidation Bypasses Bad Debt Accounting                  | ⚠️ **PARTIAL**   | Medium        | No explicit bad debt accounting at all                                     |
| 6   | No Partial Liquidation Prevents Whale Liquidation                 | ✅ **MITIGATED** | —             | Partial liquidation supported                                              |
| 7   | Attacker Uses Many Small Positions                                | ⚠️ **PARTIAL**   | Low-Med       | Max 10 positions per NFT, but HF loop is bounded                           |
| 8   | Attacker Uses Multiple Positions                                  | ✅ **MITIGATED** | —             | No set corruption risk; positions indexed by integer                       |
| 9   | Attacker Uses Front-Run To Prevent Liquidation                    | ⚠️ **PRESENT**   | Medium        | User can modify positions while liquidatable                               |
| 10  | Attacker Uses Pending Action                                      | ✅ **N/A**       | —             | No multi-block pending actions                                             |
| 11  | Attacker Uses Malicious onERC721Received                          | ✅ **MITIGATED** | —             | No NFT transfer during liquidation                                         |
| 12  | Attacker Uses Yield Vault                                         | ✅ **N/A**       | —             | No external yield vault integration for collateral                         |
| 13  | Liquidation Reverts When Bad Debt > Insurance Fund                | ✅ **N/A**       | —             | No insurance fund used                                                     |
| 14  | Liquidation Reverts From Fixed Bonus                              | ✅ **MITIGATED** | —             | Dynamic penalty capped by maxLiquidationPenalty                            |
| 15  | Liquidation Reverts For Non-18 Decimal Collateral                 | ✅ **MITIGATED** | —             | Comprehensive decimal handling with `_tenPow()`                            |
| 16  | Liquidation Reverts Due To Multiple nonReentrant                  | ✅ **MITIGATED** | —             | Uses `_msgSender` pattern, not standard nonReentrant                       |
| 17  | Liquidation Reverts From Zero Value Token Transfers               | ⚠️ **PARTIAL**   | Low           | Some paths may attempt zero-value LIQUIDITY.operate                        |
| 18  | Liquidation Reverts From Token Deny List                          | ⚠️ **PRESENT**   | Low           | Push mechanism used; USDC denylisted users block liquidation               |
| 19  | Impossible To Liquidate When Only One Borrower                    | ✅ **MITIGATED** | —             | No check on number of borrowers                                            |
| 20  | Incorrect Calculation Of Liquidator Reward                        | ✅ **MITIGATED** | —             | All values converted to consistent USD-denominated values                  |
| 21  | Failure To Prioritize Liquidation Reward                          | ⚠️ **PARTIAL**   | Low-Med       | No fee splitting; protocol takes no fee                                    |
| 22  | Incorrect Calculation Of Protocol Liquidation Fee                 | ✅ **N/A**       | —             | No protocol liquidation fee                                                |
| 23  | Liquidation Fees Not Counted In Min Collateral                    | ⚠️ **PARTIAL**   | Low           | Min collateral check doesn't include penalty                               |
| 24  | Unfair Liquidation As Earned Yield Not Added                      | ✅ **MITIGATED** | —             | Exchange prices refreshed, D3 fees added to collateral                     |
| 25  | Unfair Liquidation As Positive PNL Not Added                      | ✅ **N/A**       | —             | Not a trading protocol                                                     |
| 26  | Unfair Liquidation After L2 Sequencer Grace Period                | ⚠️ **DEPENDS**   | Medium        | Oracle responsibility, not in MM code                                      |
| 27  | Unfair Liquidation As Borrow Interest While Paused                | ✅ **N/A**       | —             | No pause mechanism in MM                                                   |
| 28  | Unfair Liquidation As Repayment Paused While Liquidations Enabled | ✅ **N/A**       | —             | No granular pause                                                          |
| 29  | Late Liquidation As isLiquidatable Doesn't Refresh                | ✅ **MITIGATED** | —             | `_getHfInfo` calls `_getExchangePrices` which recalculates from storage    |
| 30  | Positive PNL, Yield & Rewards Lost When Liquidated                | ⚠️ **PRESENT**   | Medium        | D3/D4 fee stored may be partially lost                                     |
| 31  | No Swap Fee Charged On Liquidation                                | ⚠️ **INFO**      | Informational | DEX operations still charge pool fees                                      |
| 32  | Profitable Self-Liquidation                                       | ⚠️ **PRESENT**   | Medium        | No cool-off period, self-liquidation possible                              |
| 33  | Healthy Borrower Can Be Liquidated                                | ✅ **MITIGATED** | —             | HF check is done before liquidation processing                             |
| 34  | Liquidation Leaves Borrower With Lower Health Score               | 🔴 **PRESENT**   | High          | Liquidator chooses collateral to seize                                     |
| 35  | Corruption Of Collateral Priority Order                           | ✅ **N/A**       | —             | No priority order; liquidator picks                                        |
| 36  | Borrower Replacement                                              | ✅ **N/A**       | —             | No position transfer mechanism                                             |
| 37  | No Gap Between Borrow And Liquidation LTV                         | ✅ **MITIGATED** | —             | CF vs LT gap (e.g., 80% vs 85%)                                            |
| 38  | Borrower Accrues Interest While Auction Running                   | ✅ **N/A**       | —             | No auction mechanism                                                       |
| 39  | No Slippage For Liquidation & Swaps                               | ⚠️ **PRESENT**   | Medium        | No slippage parameter for liquidator on withdraw side                      |

---

## Detailed Analysis

### 1. ✅ No Liquidation Incentive — MITIGATED

**Code reference:** `liquidateModule/main.sol:270-276`, `liquidateModule/helpers.sol:17-20`

Each token has a configurable `liquidationPenalty` (e.g., 5% = 50 basis points). This is read from `tokenConfigs_` and applied as a bonus when calculating the withdraw value given to the liquidator:

```solidity
uint256 liquidationPenalty_ = (tokenConfigs_ >> MSL.BITS_TOKEN_CONFIGS_LIQUIDATION_PENALTY) & X10;
if (liquidationPenalty_ > v_.maxLiquidationPenalty) liquidationPenalty_ = v_.maxLiquidationPenalty;
v_.withdrawValue = ((v_.withdrawValue * (THREE_DECIMALS + liquidationPenalty_)) - 1) / THREE_DECIMALS;
```

The penalty is capped by `maxLiquidationPenalty` which is derived from `(collateralValue - debtValue) / debtValue`, preventing the bonus from exceeding available collateral surplus.

**Verdict:** Properly incentivized.

---

### 2. ⚠️ No Incentive To Liquidate Small Positions — PRESENT (Medium)

**Code reference:** `other/helpers.sol:1064`, `liquidateModule/main.sol:236`

During `operate`, there's a minimum normalized collateral value check:

```solidity
if (isOperate_ && hfInfo_.normalizedCollateralValue < hfInfo_.minNormalizedCollateralValue) revert();
```

And during liquidation, there's a minimum payback threshold:

```solidity
if (v_.paybackValue < 1e16) revert(); // < $0.01
```

**Issue:** The `minNormalizedCollateralValue` check only fires during `operate` (position creation/modification), NOT during liquidation. This means:

- A position _can_ become small through partial liquidation
- After a partial liquidation, the remaining position could be too small for economical liquidation
- No check prevents the remaining debt position from being dust-sized after partial liquidation

**Impact:** Dust positions can accumulate after partial liquidations, especially for D4 positions where both tokens may have small remaining amounts.

**Recommendation:** After partial liquidation, verify the remaining position size is above a minimum threshold, or require full liquidation if the remaining position would be below the threshold.

---

### 3. ✅ Profitable User Withdraws All Collateral — MITIGATED

**Code reference:** `operateModule/helpers.sol:477`, `callbackModule/main.sol:324-326`

Every withdrawal (normal, D3, D4) triggers `_checkHf()`:

```solidity
// Normal withdraw
_checkHf(nftId_, IS_OPERATE);

// D3 withdraw callback
if (s_.isOperate) {
    _checkHf(s_.nftId, IS_OPERATE);
}
```

Users cannot withdraw collateral below the health factor threshold of 1.0.

**Verdict:** Properly handled.

---

### 4. 🔴 No Mechanism To Handle Bad Debt — PRESENT (High)

**Code reference:** `liquidateModule/main.sol:60-65`

```solidity
if (hfInfo_.collateralValue < hfInfo_.debtValue) {
    v_.maxLiquidationPenalty = 0;
} else {
    v_.maxLiquidationPenalty = ((hfInfo_.collateralValue - hfInfo_.debtValue) * THREE_DECIMALS) / hfInfo_.debtValue;
}
```

When `collateralValue < debtValue`:

- `maxLiquidationPenalty` becomes 0 (no incentive)
- There is **no insurance fund**, **no bad debt socialization**, **no protocol backstop**
- The liquidator receives 0% bonus — no rational trustless liquidator will execute
- The protocol relies entirely on prompt liquidation before insolvency

**Impact:** If a position becomes insolvent (e.g., during a flash crash or oracle delay), bad debt will accumulate with no mechanism to resolve it. The insolvent position persists indefinitely since there's no incentive to liquidate it.

**Recommendation:** Implement one or more of:

1. Insurance fund funded by protocol revenue
2. Bad debt socialization across liquidity providers
3. Trusted keeper/liquidator for zero-incentive liquidations
4. Allow any user to close insolvent positions at cost, credited via governance token

---

### 5. ⚠️ Partial Liquidation Bypasses Bad Debt Accounting — PARTIAL (Medium)

**Code reference:** `liquidateModule/main.sol` — entire liquidation flow

Since there is no bad debt accounting mechanism at all (Finding #4), there is nothing to bypass. However, partial liquidation can compound the problem:

- A partial liquidator can cherry-pick the highest-value collateral, leaving the position with less valuable/more volatile collateral
- The remaining position may be less likely to be fully liquidated
- No accounting tracks accumulated bad debt across the system

---

### 6. ✅ No Partial Liquidation — MITIGATED

Partial liquidation is fully supported. The liquidator specifies:

- Which debt position to pay back (`paybackPositionIndex`)
- How much to pay back (can pay back partial amount for normal borrows, or partial amounts for D4)
- Which collateral to seize (`withdrawPositionIndex`)

---

### 7. ⚠️ Attacker Uses Many Small Positions To Prevent Liquidation — PARTIAL (Low-Medium)

**Code reference:** `operateModule/helpers.sol:10`

```solidity
if (positionIndex_ > (_moneyMarketVariables >> MSL.BITS_MONEY_MARKET_VARIABLES_MAX_POSITIONS_PER_NFT) & X10) revert();
```

Limited to max 10 positions per NFT. The `_getHfInfo` loop iterates over all positions:

```solidity
for (uint256 i_ = 1; i_ <= v_.numberOfPositions; i_++) { ... }
```

**Bounded at 10 iterations** — this is safe from OOG. However, each iteration involves multiple storage reads and external calls (`_getExchangePrices`, oracle calls), so gas costs can be significant with 10 complex D3/D4 positions.

**Verdict:** The 10-position cap prevents OOG attacks, but the gas cost of liquidating positions with many D3/D4 positions could still be substantial. Consider checking positions per NFT vs gas limit impact.

---

### 8. ✅ Attacker Uses Multiple Positions To Prevent Liquidation — MITIGATED

Positions are stored in a simple `mapping(uint256 => mapping(uint256 => uint256))` (`_positionData[nftId][positionIndex]`), indexed by integer. The `_deletePosition` function uses a swap-and-pop pattern but with integer indices, not enumerable sets. The liquidation code handles position index shifting correctly:

```solidity
// liquidateModule/main.sol:238-241
if (v_.positionDeleted && params_.withdrawPositionIndex == v_.numberOfPositions) {
    params_.withdrawPositionIndex = params_.paybackPositionIndex;
}
```

**Verdict:** Correctly handles index shifting when payback deletes a position.

---

### 9. ⚠️ Attacker Uses Front-Run To Prevent Liquidation — PRESENT (Medium)

**Key observation:** A liquidatable user can still call `operate()` to modify their positions while liquidatable. Specifically:

1. **Supply more collateral** — This is actually beneficial and expected behavior
2. **Payback debt** — Also beneficial
3. **Collect D3/D4 fees** — Moves fee stored to user, potentially changing position value
4. **Create new positions** — Could add complexity

**More critically:** There's no nonce or blockstamp mechanism. The liquidation HF check happens twice:

- Before liquidation: `hfInfo_.hf >= EIGHTEEN_DECIMALS` → revert
- After liquidation: `_getHfInfo(params_.nftId, IS_LIQUIDATE).hf > hfLimit_` → revert

A user could front-run a liquidation by:

- Paying back a tiny amount of debt (restoring HF momentarily)
- Creating new positions to change the NFT's position structure
- Collecting fees that change stored amounts

**Recommendation:** Consider preventing liquidatable users from performing certain operations, or implement a block-delay mechanism.

---

### 10-12. ✅ N/A — No pending actions, no NFT transfer during liquidation, no yield vault

---

### 14. ✅ Liquidation Reverts From Fixed Bonus — MITIGATED

**Code reference:** `liquidateModule/main.sol:60-65`

The bonus is dynamically computed and capped:

```solidity
v_.maxLiquidationPenalty = ((hfInfo_.collateralValue - hfInfo_.debtValue) * THREE_DECIMALS) / hfInfo_.debtValue;
if (v_.maxLiquidationPenalty > 0) v_.maxLiquidationPenalty -= 1;
```

Then each token's penalty is capped: `if (liquidationPenalty_ > v_.maxLiquidationPenalty) liquidationPenalty_ = v_.maxLiquidationPenalty;`

**Verdict:** The bonus automatically scales down when there's insufficient collateral surplus. The 0.1% rounding-down on `maxLiquidationPenalty` adds an extra safety margin.

---

### 15. ✅ Liquidation Reverts For Non-18 Decimal Collateral — MITIGATED

**Code reference:** `other/helpers.sol:314-362`, `other/helpers.sol:365-374`, `other/helpers.sol:734-753`

Comprehensive decimal handling:

- `_tenPow()` handles decimals 0–18
- `_calculateNumeratorAndDenominatorPrecisions()` converts to internal precision
- `_getPrice()` scales prices: `tokenPrice_ = tokenPrice_ * _tenPow(MAX_TOKEN_DECIMALS - tokenDecimals_)`
- D3/D4 amounts converted from "raw adjusted" to "normal amounts" with explicit precision conversion

**Verdict:** Decimal handling is thorough across all code paths.

---

### 17. ⚠️ Zero Value Token Transfers — PARTIAL (Low)

**Code reference:** `liquidateModule/main.sol:310`

```solidity
LIQUIDITY.operate(vl_.token, -int256(vl_.withdrawAmount), 0, params_.to, ...);
```

While the protocol generally ensures non-zero amounts (minimum $0.01 payback value check), edge cases with D3/D4 positions could theoretically result in one of the two token amounts being 0 while the other is non-zero. The D3 withdraw path explicitly handles this:

```solidity
if (vl_.token0SupplyAmount == 0) vl_.token0SupplyAmount = 1; // Force minimum 1
```

**Verdict:** Mostly handled, but the explicit `= 1` forcing for zero amounts creates a tiny precision discrepancy.

---

### 18. ⚠️ Liquidation Reverts From Token Deny List — PRESENT (Low)

**Code reference:** `liquidateModule/main.sol:310` (push mechanism)

The liquidation uses push: tokens are sent directly to `params_.to`:

```solidity
LIQUIDITY.operate(vl_.token, -int256(vl_.withdrawAmount), 0, params_.to, ...);
```

If `params_.to` is on a USDC deny list, liquidation will revert. However, the liquidator controls `params_.to`:

```solidity
if (params_.to == address(0)) params_.to = msg.sender;
```

**Impact:** Low risk since the liquidator controls the destination. But if the Liquidity Layer's withdrawal mechanism fails for the specific token (external issue), liquidation could still be blocked. The risk is acknowledged.

---

### 20. ✅ Incorrect Calculation Of Liquidator Reward — MITIGATED

All calculations use consistent USD-denominated values:

1. Payback value calculated in USD: `v_.paybackValue = ((paybackAmount_ * tokenPrice_) - 1) / EIGHTEEN_DECIMALS`
2. Withdraw value starts at payback value: `v_.withdrawValue = v_.paybackValue`
3. Scaled by penalty: `v_.withdrawValue * (THREE_DECIMALS + liquidationPenalty_) / THREE_DECIMALS`
4. Converted back to token amounts using the collateral token's price

All rounding is "protocol wins" (round down withdraw, round up payback).

---

### 29. ✅ Late Liquidation — MITIGATED

**Code reference:** `other/helpers.sol:808-820`

`_getHfInfo()` refreshes exchange prices for every position:

```solidity
(uint256 supplyExchangePrice_, ) = _getExchangePrices(token_);
tokenSupply_ = ((tokenSupply_ * supplyExchangePrice_) - 1) / LC.EXCHANGE_PRICES_PRECISION;
```

`_getExchangePrices()` calls `LC.calcExchangePrices()` which recomputes from storage based on elapsed time:

```solidity
borrowExchangePrice_ += (borrowExchangePrice_ * temp_ * secondsSinceLastUpdate_) / ...;
```

**Verdict:** Interest is always recalculated to block.timestamp. No stale data.

---

### 30. ⚠️ D3/D4 Fees May Be Partially Lost During Liquidation — PRESENT (Medium)

**Code reference:** `liquidateModule/main.sol:480-502` (D3 fees), `liquidateModule/main.sol:505-617` (D4 fees as sole collateral)

For D4 positions as "withdraw" targets:

- Only the **fee stored** (accrued fees) serve as collateral
- There is no liquidity to withdraw — only fees can be seized
- If `feeAmountToken0_ == 0 && feeAmountToken1_ == 0`, liquidation reverts:

```solidity
} else {
    revert FluidMoneyMarketError(ErrorTypes.LiquidateModule__InvalidParams);
}
```

**Issue:** If a D4 position's accrued fees are insufficient to cover the withdraw value (which includes the liquidation penalty), the excess is lost / not recoverable. Additionally, after D3 full withdrawal, if residual `withdrawValue_` remains but fee stored is insufficient, the liquidation reverts entirely — leaving the position unliquidatable via that collateral path.

**Impact:** In scenarios where D3 collateral is fully withdrawn but fees don't cover the remaining withdrawValue, the position becomes harder to liquidate.

---

### 32. ⚠️ Profitable Self-Liquidation — PRESENT (Medium)

**Code reference:** `liquidateModule/main.sol:47-49`

```solidity
function liquidate(LiquidateParams memory params_) ... {
    if (params_.to == address(0)) params_.to = msg.sender;
```

There is:

- **No check preventing self-liquidation** (the NFT owner can liquidate themselves)
- **No cool-off period** after borrowing before liquidation becomes possible
- **No single-block borrowing + liquidation prevention**

**Attack Scenario:**

1. Attacker flash-loans collateral tokens
2. Deposits and borrows at maximum leverage
3. Triggers oracle price update (if possible via user-triggered oracle)
4. Self-liquidates, recovering collateral with penalty at the protocol's expense
5. Repays flash loan

**Mitigating factors:**

- The protocol's rounding consistently favors the protocol ("protocol wins")
- The CF vs LT gap (e.g., 80% vs 85%) limits max leverage
- HF limit check after liquidation prevents over-liquidation

**Recommendation:** Add a 1-block cooldown after borrowing before the position can be liquidated.

---

### 34. 🔴 Liquidation Leaves Borrower With Lower Health Score — PRESENT (High)

**Code reference:** `liquidateModule/main.sol:47-49`, `other/structs.sol:75-82`

```solidity
struct LiquidateParams {
    uint256 nftId;
    uint256 paybackPositionIndex;   // Liquidator chooses
    uint256 withdrawPositionIndex;  // Liquidator chooses
    address to;
    bool estimate;
    bytes paybackData;
}
```

**Critical Issue:** The liquidator has **full control** over:

1. **Which debt to repay** (`paybackPositionIndex`)
2. **Which collateral to seize** (`withdrawPositionIndex`)

This allows the liquidator to:

- Pay back the cheapest/most stable debt position
- Seize the most valuable/stable collateral position
- Leave the borrower with a **worse collateral basket** (more volatile, lower collateral factor)

After liquidation, the only check is:

```solidity
if (_getHfInfo(params_.nftId, IS_LIQUIDATE).hf > hfLimit_) revert();
```

This checks that HF doesn't exceed `hfLimit_` (preventing over-liquidation), but does **NOT** check that HF improved compared to pre-liquidation HF. There is no check that:

- The post-liquidation HF > pre-liquidation HF
- The borrower's remaining collateral basket has adequate diversity

**Impact:** Cascading liquidations are possible. A liquidator can strategically choose to seize stable collateral (e.g., USDC from a D3 USDC/ETH position) while paying back a small ETH debt, leaving the borrower with only volatile collateral and triggering immediate re-liquidation.

**Example Attack:**

1. Borrower has: D3 (USDC/ETH) collateral + USDC supply collateral + ETH debt
2. Liquidator seizes the USDC supply position (highest CF, most stable)
3. Pays back minimal ETH debt
4. Borrower now has only D3 (USDC/ETH) collateral against remaining ETH debt
5. Borrower is immediately re-liquidatable due to worse risk profile

**Recommendation:** Implement one or more of:

- Require `post-liquidation HF > pre-liquidation HF`
- Enforce collateral liquidation priority order (riskiest first)
- Require proportional liquidation across all collateral types

---

### 39. ⚠️ No Slippage For Liquidation Withdrawals — PRESENT (Medium)

**Code reference:** `liquidateModule/main.sol:429`, `liquidateModule/main.sol:468`

For D3 collateral seizure:

```solidity
s_.actionData = abi.encode(-int256(vl_.token0SupplyAmount), -int256(vl_.token1SupplyAmount), 0, 0, params_.to);
//                                                                                          ^  ^
//                                                                                     amount0Min  amount1Min (both 0!)
```

Both `amount0Min` and `amount1Min` are hardcoded to 0 in all D3/D4 operations during liquidation. This means:

- The liquidator has no slippage protection on the collateral received
- If the DEX pool price shifts between the HF calculation and the actual withdrawal, the liquidator may receive significantly less value than expected
- MEV bots can sandwich the liquidation transaction

**Impact:** Liquidators may receive less value than expected, reducing liquidation incentives and potentially making some liquidations unprofitable.

**Recommendation:** Allow the liquidator to pass `amount0Min`/`amount1Min` parameters for D3/D4 collateral positions.

---

## Additional Findings Specific to Fluid

### A. 🔴 D3 Collateral Liquidation Uses Pool Price, HF Uses Oracle Price

**Code reference:** `liquidateModule/main.sol:379` vs `other/helpers.sol:899-906`

During HF calculation: Oracle-derived `sqrtPriceX96_` is used:

```solidity
uint256 sqrtPriceX96_ = _calculateSqrtPriceX96(vhf_.token0Price, vhf_.token1Price, ...);
```

During liquidation D3 withdrawal: **Pool price** is used (`AT_POOL_PRICE`):

```solidity
sqrtPriceX96: AT_POOL_PRICE  // Uses actual pool price
```

**Issue:** The token amounts calculated for collateral value (via oracle price) may differ from the actual amounts withdrawn (via pool price). If the pool price deviates significantly from the oracle price (e.g., due to MEV manipulation), the liquidator could receive more or less collateral than expected.

### B. ⚠️ Position Index Shift During Liquidation

**Code reference:** `liquidateModule/main.sol:238-241`

```solidity
if (v_.positionDeleted && params_.withdrawPositionIndex == v_.numberOfPositions) {
    params_.withdrawPositionIndex = params_.paybackPositionIndex;
}
```

This only fixes the case where the withdraw position was the **last** position. If the payback position had a lower index and was deleted (causing the last position to swap into its place), and the withdraw position was somewhere in the middle, the logic is correct. However:

**Edge case:** If `paybackPositionIndex < withdrawPositionIndex < numberOfPositions`, the payback deletion doesn't affect the withdraw position index (correct). But if `paybackPositionIndex == withdrawPositionIndex - 1` AND the last position swaps in, there's no issue because `deletePosition` only moves the last position into the deleted slot.

**Verdict:** Appears correct given the swap-and-pop implementation, but warrants thorough fuzz testing.

### C. ⚠️ \_useFeeStoredForLiquidation Revert When Token1 Fee Insufficient

**Code reference:** `liquidateModule/helpers.sol:58-60`

```solidity
if (feeValue_ < withdrawValue_) {
    // Reverting here because the the fee wont be able to cover the withdraw value
    revert FluidMoneyMarketError(ErrorTypes.LiquidateModule__InvalidParams);
}
```

When processing D3 fees for liquidation, if token0's fee covers part of the withdrawValue but token1's fee cannot cover the remainder, the entire liquidation reverts. This means a liquidator who partially tries to use fee-stored collateral gets nothing.

**Impact:** Liquidations that should partially succeed (seizing all of one token's fees) revert entirely if the second token's fees are insufficient.

---

## Risk Summary

| Severity  | Count | Key Issues                                                                         |
| --------- | ----- | ---------------------------------------------------------------------------------- |
| 🔴 High   | 2     | No bad debt mechanism; Liquidator chooses collateral (cascading liquidation)       |
| ⚠️ Medium | 5     | Small position dust; User front-run; D3/D4 fee loss; Self-liquidation; No slippage |
| ⚠️ Low    | 3     | Zero transfers; Token deny list; Fee priority                                      |
| ℹ️ Info   | 1     | No swap fee on liquidation                                                         |
| ✅ Clean  | 20+   | Most vulnerability classes properly addressed                                      |

---

## Key Recommendations

1. **Bad Debt Handling (Critical):** Implement an insurance fund or bad-debt socialization mechanism. Without this, insolvent positions will persist indefinitely.

2. **Collateral Seizure Priority (High):** Either enforce that the riskiest collateral is seized first, or verify that post-liquidation HF is better than pre-liquidation HF.

3. **Slippage Protection (Medium):** Allow liquidators to specify `amount0Min`/`amount1Min` for D3/D4 collateral positions.

4. **Self-Liquidation Cooldown (Medium):** Add a 1-block delay after borrowing before the position becomes liquidatable.

5. **Dust Prevention (Medium):** After partial liquidation, enforce a minimum remaining position size or force full liquidation if the remainder would be too small.
