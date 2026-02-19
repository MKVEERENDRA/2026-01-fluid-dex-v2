# Fluid Money Market — CDP Checklist Audit

**Date:** 2026-02-13  
**Protocol:** Fluid Money Market (with DexV2 D3/D4 positions)  
**Scope:** `contracts/protocols/moneyMarket/core/`, `contracts/protocols/dexV2/`

---

## General

### ☑ G-1: If a user's CDP is closed (debt fully paid), what happens to the vault entry in storage? Is storage erased? Are there checks where the variable is used?

**Status: ⚠️ PARTIALLY HANDLED**

**What happens on full payback:**
When a user fully pays back a normal borrow position (type 2), `_updateStorageForPayback()` checks if the remaining raw borrow becomes zero after `toBigNumber()` rounding:

```solidity
// other/helpers.sol:190-193
tokenRawBorrow_ = BM.toBigNumber(tokenRawBorrow_, DEFAULT_COEFFICIENT_SIZE, DEFAULT_EXPONENT_SIZE, ROUND_UP);
if (tokenRawBorrow_ == 0) {
    _deletePosition(nftId_, nftConfig_, positionIndex_);
    positionDeleted_ = POSITION_DELETED;
}
```

In `_deletePosition()` (line 50-67):

```solidity
if (positionIndex_ == numberOfPositions_) {
    delete _positionData[nftId_][positionIndex_]; // Erased
} else {
    _positionData[nftId_][positionIndex_] = _positionData[nftId_][numberOfPositions_]; // Swap-and-pop
    delete _positionData[nftId_][numberOfPositions_]; // Erased
}
_nftConfigs[nftId_] = ... // Updated position count
```

**Position storage IS erased** via `delete`. The `nftConfig` IS updated with a decremented position count.

**However — NFT storage is NOT erased.** When all positions are deleted, the NFT still exists with `numberOfPositions = 0`. The NFT owner can still call `operate()` to create new positions. The NFT itself is never burned.

**Finding:** The `_nftConfigs[nftId_]` mapping still contains the owner address and emode even when all positions are deleted.

**Checks for existence:**

- `operate()` line 49: `if (address(uint160(nftConfig_)) != msg.sender) revert()` — correctly checks ownership
- `liquidate()` reads positions and will get `positionType = 0` for non-existent indices → would hit the final `revert()` at line 619
- `_getHfInfo()` iterates only up to `numberOfPositions`, so 0 positions = no iteration = `debtValue == 0` = `hf = type(uint256).max`

**Verdict:** Position storage is properly cleaned. But NFT metadata persists. No bugs from stale storage reads, but lingering NFT entries exist. **Low severity.**

---

### ☑ G-2: Is it possible to have a condition when a user cannot repay their loan?

**Status: 🔴 YES — CONDITIONAL**

A user **cannot repay** under the following conditions:

1. **Token is paused (USDC/USDT):** If the collateral/debt token contract is paused, `safeTransferFrom` in the `liquidityCallback` will revert. The Money Market has no fallback mechanism.

2. **Token denylist (USDC):** If the user's address is on the token's deny list, transfers will fail.

3. **Liquidity layer issues:** Payback goes through `LIQUIDITY.operate()`. If the Liquidity layer has any issues (paused, out of gas, etc.), repayment fails.

4. **`_verifyAmountLimits()` edge case:** Payback amounts must satisfy `FOUR_DECIMALS <= amount <= X128`. Extremely small dust positions (< 10000 wei of a token) might exist due to rounding but be impossible to repay because the minimum amount is 10000.

```solidity
// helpers.sol:22-24
function _verifyAmountLimits(uint256 amount_) internal pure {
    if (amount_ < FOUR_DECIMALS || amount_ > X128) revert();
}
```

**Most critically:** If a user has a borrow position where `tokenRawBorrow_` after BigNumber expansion < `FOUR_DECIMALS` when converted to actual token amount, the user cannot use normal payback. However, `type(int256).min` (pay-all sentinel value) bypasses this because:

```solidity
if (borrowAmount_ == type(int256).min) {
    paybackAmountRaw_ = tokenRawBorrow_;
    borrowAmount_ = -int256((((tokenRawBorrow_ * borrowExchangePrice_) + 1) / ...) + 1);
}
```

The computed `borrowAmount_` would still need to pass `_verifyAmountLimits()` (line 550).

**Verdict:** ⚠️ Dust positions created by rounding can become impossible to repay if the amount falls below `FOUR_DECIMALS (10000)` threshold. **Medium severity.**

---

### ☑ G-3: How is the pool value calculated? How are borrower fees distributed? Is the calculation correct?

**Status: ✅ HANDLED**

The Money Market delegates token operations to the **Liquidity layer** (`LIQUIDITY.operate()`). Fee distribution happens at the Liquidity layer level, not within the Money Market itself.

Within the Money Market:

- **Exchange prices** are calculated via `LiquidityCalcs.calcExchangePrices()` which reads directly from Liquidity layer storage
- `supplyExchangePrice_` increases over time as borrowers pay interest → suppliers automatically earn yield
- `borrowExchangePrice_` increases over time → borrowers owe more
- The spread between borrow and supply rates is the protocol's revenue

**Rounding consistency (Protocol Wins):**

- Supply amounts rounded **down**: `((amount * precision) - 1) / exchangePrice; if > 0, -= 1`
- Borrow amounts rounded **up**: `((amount * precision) + 1) / exchangePrice + 1`
- Supply values for HF rounded **down**
- Debt values for HF rounded **up**

**Verdict:** Exchange price calculations are sound. The "Protocol Wins" rounding is consistently applied. The Liquidity layer handles fee distribution separately. ✅

---

### ☑ G-4: Is ERC4626 implemented? Inflation (first deposit) attack?

**Status: ✅ N/A**

The Fluid Money Market does **not** implement ERC4626. It uses a custom NFT-based position system where:

- Each NFT represents a collection of positions
- Positions track raw amounts as BigNumbers, not shares
- The exchange price mechanism in the Liquidity layer handles value accrual

No share-based vault = no first deposit inflation attack. ✅

---

## Collaterals — General

### ☑ C-1: Some tokens have a deny list (e.g., USDT/USDC). How can this affect the protocol?

**Status: ⚠️ PRESENT — Low-Medium Risk**

**Impact on Liquidation (most critical):**
The liquidation flow uses "push" transfers. Seized collateral is sent directly to `params_.to`:

```solidity
// liquidateModule/main.sol:310
LIQUIDITY.operate(vl_.token, -int256(vl_.withdrawAmount), 0, params_.to, ...);
```

If `params_.to` is on a deny list, the withdrawal will revert. However, the liquidator controls `params_.to` (defaults to `msg.sender`), so they can use a clean address.

**Impact on Callbacks:**

```solidity
// base/main.sol:33
SafeTransfer.safeTransferFrom(token_, _msgSender, address(LIQUIDITY), amount_);
```

If the user (`_msgSender`) is on a deny list, they cannot supply, payback, or interact with that token at all. Their existing positions remain in storage but become effectively frozen.

**Impact on D3/D4:**
If either token in a D3/D4 pair is denylisted for the Money Market contract's address (`address(this)`), all D3/D4 operations involving that token will fail including liquidation.

**Verdict:** The liquidator-side risk is mitigated by the `params_.to` parameter. The borrower-side risk (frozen positions that can't be repaid) is inherent to any protocol supporting these tokens. **Low-Medium severity.** Consider documenting which tokens are supported and adding a token removal mechanism for emergencies.

---

### ☑ C-2: Some tokens can be `pause()`d. How can this affect the protocol?

**Status: ⚠️ PRESENT — Medium Risk**

If a collateral/debt token is paused:

1. No new supplies/borrows with that token
2. No paybacks → existing debt accrues interest indefinitely
3. No withdrawals → collateral locked
4. **No liquidations involving that token** → bad debt accumulates

The Money Market has **no pause-awareness** — it doesn't check token pause status before attempting operations. All operations will silently revert at the token `transfer` level.

**Critical scenario:** If USDC is paused:

- Borrowers with USDC debt cannot repay
- Positions with USDC collateral cannot be liquidated
- Interest continues to accrue (exchange prices keep increasing)
- When USDC unpauses, some positions may be immediately insolvent

**Verdict:** ⚠️ No mitigation for paused tokens. Interest accrual should ideally be paused for affected tokens, but the protocol delegates this to the Liquidity layer.

---

### ☑ C-3: Does the protocol consider `transfer()` implementation differences (BNB zero-address restriction, zero-amount restriction)?

**Status: ✅ HANDLED**

The protocol uses a custom `SafeTransfer` library:

```solidity
import { SafeTransfer } from "../../../../libraries/safeTransfer.sol";
SafeTransfer.safeTransferFrom(token_, _msgSender, address(LIQUIDITY), amount_);
```

Additionally:

- Native token (ETH) is handled separately with `NATIVE_TOKEN` address (`0xEeeeeEeeeEeEeeEeEeEeeEEEeeeeEeeeeeeeEEeE`)
- Amount limits enforce minimum `FOUR_DECIMALS (10000)` which prevents zero-amount transfers
- Transfers to zero address are prevented by various checks

**Verdict:** ✅ Transfer edge cases handled by SafeTransfer + amount limits.

---

### ☑ C-4: Fee-on-transfer tokens?

**Status: ⚠️ NOT HANDLED — Medium Risk**

The protocol **does not account for fee-on-transfer (deflationary) tokens**. All supply/borrow calculations assume the exact transferred amount equals the specified amount:

```solidity
// operateModule/helpers.sol:421-431
(uint256 supplyExchangePrice_, ) = LIQUIDITY.operate{value: ...}(
    token_, supplyAmount_, 0, ...  // Assumes full amount received
);
supplyAmountRaw_ = ((uint256(supplyAmount_) * LC.EXCHANGE_PRICES_PRECISION) - 1) / supplyExchangePrice_;
```

If a fee-on-transfer token deducts 1% during `safeTransferFrom`, the Liquidity layer receives less than `supplyAmount_` but the Money Market records the full un-deducted amount. Over time:

- The protocol becomes undercollateralized
- Withdrawal of full "recorded" amounts will fail

However, this is somewhat mitigated by the fact that the admin controls which tokens are listed (`_tokenConfigs`), and fee-on-transfer tokens can be explicitly excluded.

**Verdict:** ⚠️ No automatic handling. Relies on admin to not list such tokens. Should be documented as a requirement. **Medium risk if not documented.**

---

### ☑ C-5: Does the protocol use SafeERC20 for non-reverting tokens?

**Status: ✅ HANDLED**

```solidity
// other/helpers.sol:13
import { SafeTransfer } from "../../../../libraries/safeTransfer.sol";

// base/main.sol:33
SafeTransfer.safeTransferFrom(token_, _msgSender, address(LIQUIDITY), amount_);
```

The protocol uses its own `SafeTransfer` library which handles tokens that don't revert. ✅

---

### ☑ C-6: Does the protocol account for rebasing tokens (aTokens, AMPL, UBI)?

**Status: ⚠️ NOT HANDLED**

The Money Market stores position amounts as **raw BigNumber values** and applies exchange price conversion for interest accrual. This works for normal tokens but **not for rebasing tokens** where the actual balance changes independently.

The exchange price mechanism only accounts for Liquidity-layer interest accrual, not external rebasing. If a rebasing token increases its supply, the Money Market's recorded amounts become stale.

No mentions of "rebase", "deflation", or "fee-on-transfer" exist in the codebase.

**Verdict:** ⚠️ Not supported. Admin must not list rebasing tokens. Should be documented.

---

## Collaterals — ERC20 Tokens

### ☑ E-1: Does the contract consider tokens with different decimals?

**Status: ✅ HANDLED — THOROUGHLY**

Decimal handling is one of the strongest aspects of this codebase:

1. **Token decimals stored in config:** `(tokenConfigs_ >> MSL.BITS_TOKEN_CONFIGS_TOKEN_DECIMALS) & X5`
2. **`_tenPow()` function:** Handles powers 0-12 (covering tokens from 6 to 18 decimals)
3. **`_calculateNumeratorAndDenominatorPrecisions()`:** Converts any token to the internal 9-decimal precision
4. **Price scaling:** `tokenPrice_ = tokenPrice_ * _tenPow(MAX_TOKEN_DECIMALS - tokenDecimals_)`
5. **D3/D4 amount conversion:** Explicit precision conversion from "raw adjusted" to "normal amounts"

Every calculation path handles decimal differences explicitly. ✅

---

### ☑ E-2: ERC777/ERC721/ERC677 callback reentrancy?

**Status: ✅ MITIGATED**

The protocol uses the `_handleMsgDetails` modifier as a reentrancy guard:

```solidity
// base/helpers.sol:5-16
modifier _handleMsgDetails() {
    if (_msgSender != address(0)) revert FluidMoneyMarketError(ErrorTypes.Helpers__Reentrancy);
    _msgSender = msg.sender;
    _msgValue = msg.value;
    _;
    _msgSender = address(0);
    _msgValue = 0;
    if (_msgValue > 0) SafeTransfer.safeTransferNative(_msgSender, _msgValue);
}
```

This prevents reentrancy into `operate()` and `liquidate()` since `_msgSender` is set to non-zero during execution. Any reentrant call would revert at the first check.

**However:** The ERC721 `safeTransferFrom()` implements `onERC721Received()` callback:

```solidity
// erc721.sol:89-97
function safeTransferFrom(address from_, address to_, uint256 nftId_) public {
    transferFrom(from_, to_, nftId_);
    if (!(to_.code.length == 0 ||
        IERC721TokenReceiver(to_).onERC721Received(...) == ...selector))
        revert ...;
}
```

The `transferFrom` is an **external function without the `_handleMsgDetails` modifier**. An attacker receiving an NFT via `safeTransferFrom` could potentially use the `onERC721Received` callback to call `transferFrom` again. However, since `_nftConfigs[id_]` is updated BEFORE the callback (ownership is changed in `_transfer` → `_add`), the attacker would already be the owner and could not do anything they couldn't do anyway.

**Verdict:** ✅ Reentrancy guard on main entry points. NFT transfer callbacks are safe because state is updated before callback.

---

### ☑ E-3: Can depositing one stablecoin and withdrawing another create arbitrage?

**Status: ✅ N/A**

The Money Market does not support stablecoin swaps. Each position tracks a specific token. You supply token X and withdraw token X. There is no cross-token withdrawal mechanism.

For D3 positions (dual-token collateral), you deposit token0 + token1 and withdraw token0 + token1 — the ratio is determined by the DEX pool price, not 1:1.

---

### ☑ E-4: How does the protocol handle stablecoin depeg?

**Status: ⚠️ DEPENDS ON ORACLE**

The protocol uses an external `IOracle` contract configured by admin:

```solidity
v_.oracle = IOracle(address(uint160(moneyMarketVariables_)));
tokenPrice_ = oracle_.getPrice(token_, emode_, isOperate_, isCollateral_);
```

The oracle receives `isOperate_` and `isCollateral_` flags, allowing it to return different prices for collateral vs debt calculations and for operate vs liquidate operations.

**Depeg handling depends entirely on the oracle implementation**, which is outside the Money Market's scope. The oracle could:

- Use Chainlink feeds that track real market price (correctly reflects depeg)
- Use a hardcoded 1:1 price (dangerous during depeg)
- Use TWAP which would lag behind a sudden depeg

**Price validation exists:**

```solidity
if (isOperate_) {
    if (tokenPrice_ < 1e9 || tokenPrice_ > 1e27) revert(); // Invalid price
} else {
    if (tokenPrice_ < 10 || tokenPrice_ > 1e27) revert(); // Wider range for liquidation
}
```

Note the asymmetry: liquidation allows prices as low as 10 (vs 1e9 for operate), ensuring liquidations can still proceed during extreme price drops.

**Verdict:** ⚠️ Money Market correctly delegates to oracle. Risk depends on oracle implementation. The wider range for liquidation prices is a good design choice.

---

## NFT (ERC721) Collateral

### ☑ N-1: CryptoPunks / non-standard ERC721?

**Status: ✅ N/A**

NFTs are not used as collateral. The Money Market mints its own ERC721 tokens to represent position bundles. External NFTs are not accepted.

---

### ☑ N-2: `onERC721Received()` reentrancy?

**Status: ✅ MITIGATED** (see E-2 above)

The Money Market's own ERC721 implementation calls `onERC721Received()` during `safeTransferFrom`, but state is updated before the callback. The `_handleMsgDetails` modifier prevents reentrancy into critical functions.

---

## Uniswap LP Positions

### ☑ U-1: How are LP token values determined? Red flag: `pool.getReserves()`?

**Status: ⚠️ MIXED — Critical Design Choice**

**For Health Factor (HF) calculation — uses Oracle price (✅ Safe):**

D3 collateral value is calculated using oracle-derived `sqrtPriceX96`:

```solidity
// other/helpers.sol:899-906
uint256 sqrtPriceX96_ = _calculateSqrtPriceX96(
    vhf_.token0Price,  // From oracle
    vhf_.token1Price,  // From oracle
    token0SupplyExchangePrice_,
    token1SupplyExchangePrice_,
    token0Decimals_, token1Decimals_
);
```

This is the **correct approach** — it values LP positions using oracle prices, NOT pool reserves, preventing price manipulation.

**For actual D3 withdrawal amounts during liquidation — uses pool price (⚠️ Risky):**

```solidity
// liquidateModule/main.sol: D3 withdraw
sqrtPriceX96: AT_POOL_PRICE
```

`AT_POOL_PRICE` is a sentinel that tells `_getD3SupplyAmounts()` to use the actual DEX pool price:

```solidity
if (params_.sqrtPriceX96 == AT_POOL_PRICE) {
    params_.sqrtPriceX96 = (dexVariables_ >> DSL.BITS_DEX_V2_VARIABLES_CURRENT_SQRT_PRICE) & X72;
}
```

**This creates a discrepancy:** HF check uses oracle price to determine liquidation amounts, but actual withdrawal uses pool price which may yield different token amounts. A manipulated pool price could cause:

- More tokens withdrawn than expected (drains pool)
- Fewer tokens withdrawn than expected (liquidator receives less)

**Verdict:** ⚠️ HF uses oracle (correct). Actual D3/D4 operations use pool price (risky during manipulation). This is a known design tradeoff in concentrated liquidity protocols. **Medium-High severity.**

---

### ☑ U-2: What type of LP token / multiple pairs for same tokens?

**Status: ✅ HANDLED**

The protocol identifies DEX pools by a composite `DexKey`:

```solidity
struct DexKey {
    address token0;
    address token1;
    uint24 fee;
    uint24 tickSpacing;
    address controller;
}
```

Different pools for the same token pair are distinguished by `fee`, `tickSpacing`, and `controller`. The `dexId` is computed as `keccak256(abi.encode(dexKey_))`, ensuring unique identification.

**Verdict:** ✅ Multiple pools for same pair are correctly handled through unique DexKey hashing.

---

## Earn Tokens

### ☑ ET-1: Pegged asset depeg (renBTC, etc.)?

**Status: ⚠️ DEPENDS ON ORACLE** (same as E-4)

If a pegged asset is listed, its price comes from the oracle. The protocol does not hardcode any 1:1 peg assumptions.

---

### ☑ ET-2: Earn protocol share calculation?

**Status: ⚠️ PARTIAL CONCERN**

D3 positions act as "smart collateral" by providing liquidity to DexV2 pools and earning fees. The fee accrual calculation is:

```solidity
// other/helpers.sol:452-453
feeAccruedToken0_ = FM.mulDiv(
    feeGrowthInside0X102_ - positionData_.feeGrowthInside0X102,
    positionData_.liquidity, Q102
);
```

This mirrors Uniswap V3's fee calculation which is well-audited. The fee stored is tracked per position via:

```solidity
_positionFeeStored[nftId_][positionId_][dexV2PositionId_]
```

**Potential issue:** Fee amounts are stored as packed 128-bit values. If fees grow very large (extreme trading volume), they could theoretically overflow `X128`. However, this would require astronomical trading volumes.

**Verdict:** ✅ Fee calculation follows battle-tested Uniswap V3 pattern. Low overflow risk.

---

### ☑ ET-3: Share manipulation for staked collateral?

**Status: ✅ N/A**

Collateral is not staked in external protocols. D3 fees are tracked internally using the DexV2 fee growth mechanism, not external share-based protocols.

---

## Oracles

### ☑ O-1: Can the asking price be zero? Is there processing?

**Status: ✅ HANDLED**

```solidity
// other/helpers.sol:744-748
if (isOperate_) {
    if (tokenPrice_ < 1e9 || tokenPrice_ > 1e27) revert(); // Invalid price
} else {
    if (tokenPrice_ < 10 || tokenPrice_ > 1e27) revert(); // Invalid price
}
```

Zero price is explicitly rejected. The minimum price is `10` for liquidation and `1e9` for operate operations. ✅

---

### ☑ O-2: Are price decimals processed correctly?

**Status: ✅ HANDLED**

After getting the raw price from the oracle, the protocol adjusts for token decimals:

```solidity
if (tokenDecimals_ < MAX_TOKEN_DECIMALS) {
    tokenPrice_ = tokenPrice_ * _tenPow(MAX_TOKEN_DECIMALS - tokenDecimals_);
}
```

This normalizes all prices to 18-decimal equivalent. The same adjustment is reversed for D3/D4 sqrtPrice calculations. ✅

---

### ☑ O-3: Chainlink — try/catch? Alternative price sources?

**Status: ⚠️ EXTERNAL — Oracle contract responsibility**

The Money Market calls `oracle_.getPrice(...)` without try/catch:

```solidity
tokenPrice_ = oracle_.getPrice(token_, emode_, isOperate_, isCollateral_);
```

If the oracle reverts (e.g., Chainlink access denied, stale data), the entire `operate()` or `liquidate()` transaction reverts. **There is no fallback oracle.**

**Verdict:** ⚠️ Oracle failure = protocol freeze. This should be documented as a design assumption. The oracle contract itself should implement try/catch and fallback mechanisms.

---

### ☑ O-4: TWAP manipulation?

**Status: ⚠️ EXTERNAL — Unknown**

Whether TWAP is used depends on the oracle implementation. The Money Market treats the oracle as a black box. If TWAP with a short window is used, it would be vulnerable to manipulation.

**For D3/D4 pool prices**: The protocol uses `AT_POOL_PRICE` for actual withdrawal amounts, which is a **spot price** — not TWAP. This is directly manipulable via flash loans.

**Verdict:** ⚠️ HF oracle is external (unknown). D3/D4 pool price is spot = manipulable.

---

### ☑ O-5: Virtual price `balanceOf()` red flag?

**Status: ✅ NOT PRESENT**

The Money Market does not use `balanceOf()` for price calculation. All amounts are tracked via internal storage (`_positionData`, BigNumber encoding). D3 supply amounts are calculated from liquidity and tick ranges, not from `balanceOf()`. ✅

---

## Markets

### ☑ M-1: If one pool is hacked, how does it affect others? Is liquidity isolated?

**Status: ⚠️ PARTIALLY ISOLATED**

**NFT-level isolation:** Each NFT represents an independent set of positions. If one user's NFT is compromised, other users' NFTs are unaffected.

**Token-level isolation via emodes and isolated collateral:**

- Isolated collateral restricts which debt tokens can be borrowed against a specific collateral
- `_isolatedCapConfigs[isolatedTokenIndex][debtTokenIndex]` enforces per-pair borrow caps
- Different emodes can have different collateral factors and liquidation thresholds

**However — Liquidity layer is shared:**

- All supply/borrow operations go through the single `LIQUIDITY` contract
- If the Liquidity layer is compromised, ALL Money Market positions are affected
- DexV2 is also shared — if the DexV2 contract is compromised, all D3/D4 positions are affected

**Verdict:** ⚠️ Position-level isolation is good. But the shared Liquidity layer and DexV2 contract are single points of failure. **Architecture design risk.**

---

## Interest Rate

### ☑ I-1: When is the interest rate calculated? Before or after closing the vault?

**Status: ✅ BEFORE**

Exchange prices are always calculated **before** the operation:

**Payback (closing debt):**

```solidity
// operateModule/helpers.sol:536
(, uint256 borrowExchangePrice_) = _getExchangePrices(token_);
// Then calculate paybackAmountRaw_ using this exchange price
// Then call _updateStorageForPayback()
```

**Liquidation payback:**

```solidity
// liquidateModule/main.sol:93
(, uint256 borrowExchangePrice_) = _getExchangePrices(token_);
// Then calculate paybackAmountRaw_
// Then update storage
```

**HF check:**

```solidity
// other/helpers.sol:811
(uint256 supplyExchangePrice_, ) = _getExchangePrices(token_);
tokenSupply_ = ((tokenSupply_ * supplyExchangePrice_) - 1) / LC.EXCHANGE_PRICES_PRECISION;
```

All interest accrual is calculated from storage data at the current `block.timestamp` before any position changes. ✅

---

## Liquidations

### ☑ L-1: Can the user liquidate their own position with profit? How can HF change beyond typical cases?

**Status: 🔴 YES — Self-Liquidation Possible**

There is **no check preventing self-liquidation**:

```solidity
function liquidate(LiquidateParams memory params_) ... {
    if (params_.to == address(0)) params_.to = msg.sender;
    // No check: msg.sender != owner of nftId_
```

**Non-obvious HF changes:**

1. **Emode change:** User can call `changeEmode()` to switch to a different emode where their collateral has a lower CF — making themselves liquidatable
2. **D3/D4 pool price movement:** DEX pool swaps can change the amount of each token in a D3 position, affecting collateral value
3. **Fee collection timing:** Uncollected D3/D4 fees count as collateral. If fees are collected by the DEX controller, the collateral value drops
4. **Oracle price update:** If oracle is user-triggerable, the user can sandwich their own liquidation

**Self-liquidation profit scenario:**

1. Deposit collateral A, borrow token B at max LTV
2. Oracle price of A drops (or user triggers oracle update)
3. Self-liquidate: pay back some B, receive A + liquidation penalty
4. If the penalty exceeds the price movement, profit is extracted

**Verdict:** 🔴 Self-liquidation is a genuine risk. The "Protocol Wins" rounding and CF/LT gap reduce but don't eliminate profitability. **Medium-High severity.**

---

### ☑ L-2: Interest calculated before or after liquidation?

**Status: ✅ BEFORE** (see I-1)

Exchange prices are calculated in `_getExchangePrices()` which calls `LC.calcExchangePrices()` using the current `block.timestamp`. This happens:

1. During `_getHfInfo()` — before the HF check
2. During payback amount calculation — before token transfer
3. During withdrawal amount calculation — before collateral seizure

All interest is accounted for before any state changes. ✅

---

### ☑ L-3: ERC721 reentrancy risk before HF check during liquidation?

**Status: ✅ MITIGATED**

Liquidation does **not** transfer ERC721 tokens. The NFT representing the position stays with the borrower. Only ERC20 tokens are transferred:

- Debt tokens from liquidator to Liquidity
- Collateral tokens from Liquidity to liquidator

The ERC721 `safeTransferFrom` (which calls `onERC721Received`) is a separate function on the Money Market contract that:

1. Does NOT have `_handleMsgDetails` modifier
2. Does NOT interact with position data during the transfer
3. Only changes ownership mapping

**Verdict:** ✅ No ERC721 callback during liquidation. Reentrancy guard on liquidation entry point.

---

### ☑ L-4 to L-7: Auction Liquidations

**Status: ✅ N/A**

The Fluid Money Market does **not** use an auction mechanism for liquidation. It uses instant liquidation where the liquidator provides debt tokens and receives collateral in a single transaction. No auctions, no bidding, no multi-step process.

---

## Summary of Findings

### Critical / High ⬛

| #   | Finding                                      | Description                                                                                              |
| --- | -------------------------------------------- | -------------------------------------------------------------------------------------------------------- |
| G-2 | Dust positions can't be repaid               | `_verifyAmountLimits()` minimum of `FOUR_DECIMALS` may block repayment of tiny rounded-down positions    |
| U-1 | D3/D4 pool price vs oracle price discrepancy | HF uses oracle price, actual withdrawal uses pool spot price — MEV sandwich risk                         |
| L-1 | Self-liquidation possible                    | No prevention of self-liquidation; combined with emode changes or oracle manipulation, can be profitable |

### Medium ⬛

| #   | Finding                  | Description                                                        |
| --- | ------------------------ | ------------------------------------------------------------------ |
| C-1 | Token deny lists         | Frozen users can't repay or be liquidated                          |
| C-2 | Paused tokens            | Interest accrues while token is paused and repayment is impossible |
| C-4 | Fee-on-transfer tokens   | Not handled, would cause accounting insolvency                     |
| O-3 | No oracle fallback       | Oracle revert = protocol freeze                                    |
| M-1 | Shared Liquidity & DexV2 | Single points of failure                                           |

### Low / Informational ⬛

| #   | Finding                          | Description                               |
| --- | -------------------------------- | ----------------------------------------- |
| G-1 | NFT not burned on position close | NFT metadata persists with 0 positions    |
| C-6 | Rebasing tokens not supported    | Must be documented as admin constraint    |
| O-4 | TWAP manipulation unknown        | Depends on external oracle implementation |

### Not Applicable ⬛

G-4 (ERC4626), E-3 (stablecoin swap), N-1 (CryptoPunks), N-2 (handled), ET-3 (no staking), L-4 to L-7 (no auctions)
