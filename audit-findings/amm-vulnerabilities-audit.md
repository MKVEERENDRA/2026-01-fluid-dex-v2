# Fluid DexV2 — AMM Vulnerability Checklist Audit

**Date:** 2026-02-13  
**Protocol:** Fluid DexV2 (D3 Smart Collateral / D4 Smart Debt pools)  
**Scope:** `contracts/protocols/dexV2/`  
**Type:** Constant Product with Concentrated Liquidity (Uniswap V3 style)  
**Reference:** [Millie — "Cracks in the Code: Understanding the Vulnerabilities of AMM Protocols"](https://paragraph.xyz/@millie)

---

## Protocol Classification

Fluid DexV2 is a **Constant Product AMM with Concentrated Liquidity** (Type 3 in the article), similar to Uniswap V3. Key architectural differences:

1. **No LP tokens** — positions are tracked via Money Market NFTs (D3/D4)
2. **Supply-based exchange prices** — uses a Liquidity layer for capital efficiency
3. **Operation-callback pattern** — all operations wrapped in `startOperation/callback`
4. **Pending transfers** — token movements are tracked as "pending" and settled separately
5. **Controller module** — external controllers can influence fee rates and provide oracle data

---

## Summary Matrix

| #   | Vulnerability Class        | Status           | Severity | Details                                                   |
| --- | -------------------------- | ---------------- | -------- | --------------------------------------------------------- |
| 1   | Reentrancy                 | ✅ **MITIGATED** | —        | Multi-layer reentrancy protection                         |
| 2   | Logic Flow / Tick Handling | ⚠️ **PARTIAL**   | Med      | Tick boundary edge cases with rounding                    |
| 3   | Overflow/Underflow         | ✅ **MITIGATED** | —        | Careful unchecked blocks with bounds                      |
| 4   | Data Validation            | ⚠️ **PARTIAL**   | Med      | No deadline parameter                                     |
| 5   | Incorrect Integration      | ✅ **N/A**       | —        | Original protocol, not a fork                             |
| 6   | Price Manipulation         | ⚠️ **PRESENT**   | High     | `balanceOf()` in settle; pool price vs oracle mismatch    |
| 7   | Access Control             | ✅ **HANDLED**   | —        | Multi-layer auth checks                                   |
| 8   | Compiler Bugs              | ✅ **MITIGATED** | —        | Solidity 0.8.29                                           |
| 9   | SafeERC20                  | ✅ **HANDLED**   | —        | Custom SafeTransfer library                               |
| 10  | Centralization Risks       | ⚠️ **PRESENT**   | Med      | Controller can influence fees; auth can add/remove tokens |
| 11  | Deflationary Token         | ⚠️ **PRESENT**   | Med      | Not handled                                               |
| 12  | Slippage                   | ✅ **HANDLED**   | —        | `amountOutMin` / `amountInMax` in swaps                   |
| 13  | Fee-on-transfer Tokens     | ⚠️ **PRESENT**   | Med      | Not handled                                               |
| 14  | Rebasing Tokens            | ⚠️ **PRESENT**   | Med      | Not handled                                               |

---

## Detailed Analysis

### 1. ✅ Reentrancy — MITIGATED

**Code references:**

- `base/core/helpers.sol:26-30` — `_reentrancyLock` modifier using `ReentrancyLock` library
- `base/core/main.sol:20-34` — `startOperation` / `OC.activateOperation()` pattern
- `base/core/main.sol:80` — settle has `_onlyAfterOperationStarted _reentrancyLock`
- `d3/core/swapModule.sol:28` — Per-pool `PL.lock(dexId_)` in swap operations

**Protection layers:**

1. **Operation Control (OC):** `startOperation` must be called first; reverts if already active. `deactivateOperation` at end.
2. **Reentrancy Lock:** `_reentrancyLock` on `settle()` prevents re-entry during token settlement.
3. **Pool Lock (PL):** Per-pool locks (`PL.lock(dexId_)`) prevent concurrent operations on the same pool.
4. **CEI Pattern in settle:** When `netAmount_ <= 0` (protocol pays), storage is updated BEFORE transfer:

```solidity
// line 122: CEI - update first, pay last
if (netAmount_ <= 0) _updateSettledAmountsOnStorage(token_, supplyAmount_, borrowAmount_, storeAmount_);
// ... transfers happen later
// line 206: When receiving, update AFTER receiving
if (netAmount_ > 0) _updateSettledAmountsOnStorage(token_, supplyAmount_, borrowAmount_, storeAmount_);
```

**Read-only reentrancy consideration:** The `readFromStorage()` and `readFromTransientStorage()` functions are `public view` — no state changes, but could return stale data if called during a callback. Since all critical state is behind locks, this is acceptable.

**Pending transfers pattern:** `PT.requireAllPendingTransfersCleared()` at the end of `startOperation` ensures all token flows are settled before returning.

**Verdict:** Triple-layer protection (operation control + reentrancy lock + pool lock) with correct CEI ordering. ✅

---

### 2. ⚠️ Logic Flow / Tick Handling — PARTIAL (Medium)

**Code reference:** `d3d4common/swapModuleInternals.sol:120-128`

```solidity
if ((params_.swap0To1 && sqrtPriceNextX96_ > sqrtPriceX96_) ||
    (!params_.swap0To1 && sqrtPriceNextX96_ < sqrtPriceX96_))  {
    // Verify deviation is not greater than 0.01%
    // ...
    if (diff_ * FOUR_DECIMALS > sqrtPriceX96_) {
        revert FluidDexV2D3D4Error(ErrorTypes.SwapModule__SqrtPriceDeviationTooHigh);
    }
    sqrtPriceX96_ = sqrtPriceNextX96_;
}
```

**What this handles:** When BigNumber rounding causes the "next" sqrtPrice to be in the wrong direction relative to the swap, the protocol:

1. Checks the deviation is ≤ 0.01%
2. Corrects by accepting the next price

**Potential issue (KyberSwap-style):** The KyberSwap exploit involved double-counting liquidity when `currentTick` sat exactly on a tick boundary. In Fluid DexV2:

- Ticks use BigNumber encoding which introduces rounding
- The 0.01% tolerance allows small deviations
- `_crossTick()` is called when the swap reaches an initialized tick boundary

**The critical question:** When a swap crosses a tick boundary and liquidity is added/removed, is the crossing idempotent? Let me trace the logic:

```solidity
// swapModuleInternals.sol:178-200
if (sqrtPriceX96_ == sqrtPriceNextX96_) {
    // We reached the next tick boundary
    if (v_.initialized) {
        // Cross the tick - add/remove liquidity
        // ... _crossTick() is called
        activeLiquidity_ = uint256(int256(activeLiquidity_) + liquidityDelta_);
    }
    // Move to next tick
    currentTick_ = params_.swap0To1 ? v_.nextTick - 1 : v_.nextTick;
}
```

The `currentTick_ = v_.nextTick - 1` (for swap0To1) prevents the same tick from being crossed twice — **similar to Uniswap V3's approach**. However, with BigNumber-encoded sqrtPrice, tiny rounding errors could theoretically cause tick boundary alignment issues.

**Verdict:** ⚠️ The Uniswap V3-style tick crossing logic is implemented correctly. However, the BigNumber sqrtPrice encoding adds an extra layer of rounding complexity not present in V3. The 0.01% tolerance check is a safety valve. Recommend **extensive fuzz testing** on tick boundaries. **Medium risk.**

---

### 3. ✅ Overflow/Underflow — MITIGATED

**Code references:** Throughout swap and user modules

**1. Solidity 0.8.29** — built-in overflow/underflow checks by default.

**2. Explicit `unchecked` blocks** are used judiciously with documented safety:

```solidity
unchecked {
    // NOTE: This calculation is inside unchecked but it wont overflow because params_.amountIn is limited to X128
    amountInRawAdjusted_ = (params_.amountIn * LC.EXCHANGE_PRICES_PRECISION * c_.token0NumeratorPrecision) / ...;
}
```

**3. Amount limits enforcement:**

```solidity
_verifyAmountLimits(params_.amountIn);         // Validates against X128 max
_verifyAdjustedAmountLimits(amountInRawAdjusted_); // Validates raw adjusted amounts against X86
```

**4. Explicit rounding with safety:**

```solidity
amountOutRawAdjusted_ = (amountOutRawAdjusted_ * ROUNDING_FACTOR_MINUS_ONE) / ROUNDING_FACTOR;
if (amountOutRawAdjusted_ > 0) amountOutRawAdjusted_ -= 1; // Safe: checked > 0
```

**5. SafeGuard for unchecked arithmetic:**

```solidity
if (stepAmountOutRaw_ > X86) {
    revert FluidDexV2D3D4Error(ErrorTypes.SwapModule__StepAmountOutRawExceedsMax);
}
```

**Rounding Error (Velodrome-style):** The protocol uses BigNumber encoding which inherently has precision limits. However, the `ROUNDING_FACTOR` system and consistent "protocol wins" rounding prevent rounding errors from being exploitable.

**Verdict:** ✅ Well-documented unchecked blocks with bounds checking. No Velodrome-style invariant rounding vulnerability.

---

### 4. ⚠️ Data Validation — PARTIAL (Medium)

**What's validated:**

- ✅ `_verifyAmountLimits()` — amounts between `FOUR_DECIMALS` and `X128`
- ✅ `_verifyAdjustedAmountLimits()` — adjusted amounts within bounds
- ✅ `params_.amountOutMin` / `params_.amountInMax` — slippage protection in swaps
- ✅ `params_.amount0Min` / `params_.amount1Min` — minimum amounts in deposits
- ✅ Dex initialization check: `if (dexVariables_ == 0) revert`
- ✅ Token validation: `token_ != NATIVE_TOKEN && msg.value > 0` check

**What's NOT validated:**

**⚠️ No deadline parameter:**

```solidity
function swapIn(SwapInParams calldata params_) external _onlyDelegateCall
    returns (uint256 amountOut_, uint256 protocolFeeAccrued_, uint256 lpFeeAccrued_) {
    // No block.timestamp or deadline check
```

No `deadline` parameter exists in any swap, deposit, or withdraw function. A transaction could sit in the mempool for hours/days and execute at an unfavorable price when conditions have changed significantly. While `amountOutMin` provides slippage protection, it doesn't protect against time-based price changes.

**⚠️ Rebasing token validation (FraxSwap-style):**
No check for fee-on-transfer or rebasing tokens. The `settle()` function uses `balanceOf()`:

```solidity
// main.sol:124
uint256 tokenBalance_ = token_ == NATIVE_TOKEN ?
    (address(this).balance - msg.value) :
    IERC20(token_).balanceOf(address(this));
```

If a rebasing token decreases the contract's balance between operations, the accounting could become inconsistent.

**Verdict:** ⚠️ Amounts well-validated. Missing deadline parameter. No rebasing token protection.

---

### 5. ✅ Incorrect Integration — N/A

Fluid DexV2 is an **original protocol**, not a fork of Uniswap or any other AMM. It was built from scratch with its own:

- BigNumber encoding for precision
- PendingTransfers system
- Operation-callback pattern
- Integration with Liquidity layer

While it draws concepts from Uniswap V3 (concentrated liquidity, tick system), the implementation is distinct. No fork-related integration bugs (like the Uranium Finance multiplier bug) are applicable.

**Verdict:** ✅ Original implementation.

---

### 6. ⚠️ Price Manipulation — PRESENT (High)

**6a. `balanceOf()` usage in settle (Red Flag):**

```solidity
// main.sol:124
uint256 tokenBalance_ = token_ == NATIVE_TOKEN ?
    (address(this).balance - msg.value) :
    IERC20(token_).balanceOf(address(this));
```

`balanceOf()` is used to determine if the DexV2 contract has enough tokens to skip liquidity layer interactions:

```solidity
// main.sol:126
if (netAmount_ > 0 && uint256(netAmount_) < tokenBalance_) {
    // Skip liquidity layer - handle locally
```

**Risk:** An attacker could donate tokens to the DexV2 contract to manipulate this condition, causing token operations to bypass the Liquidity layer. While this wouldn't directly steal tokens, it could:

- Cause accounting mismatches between DexV2's internal state and the Liquidity layer
- Affect the `_unaccountedBorrowAmount` tracking

**Mitigating factor:** The `rebalance()` admin function synchronizes state between DexV2 and the Liquidity layer.

**6b. Pool price vs Oracle price discrepancy:**
As documented in the previous audit, HF calculations use oracle-derived `sqrtPriceX96`, but actual D3/D4 operations use `AT_POOL_PRICE`. This creates an arbitrage vector.

**6c. Flash loan price manipulation:**
The protocol's concentrated liquidity design means that large swaps move the price significantly within tick ranges. A flash loan attacker could:

1. Flash-borrow a large amount of token0
2. Swap token0 → token1, pushing the pool price down significantly
3. Deposit D3 collateral at the manipulated price (getting more favorable amounts)
4. Swap token1 → token0, restoring the price
5. Repay flash loan

The `startOperation/callback` pattern with `PT.requireAllPendingTransfersCleared()` provides some protection by ensuring all token flows balance. However, the **within-operation** price manipulation is still possible if the attacker operates through a single callback.

**Verdict:** 🔴 `balanceOf()` in critical path is a red flag. Flash loan manipulation within concentrated liquidity is a known risk. **High severity for the oracle/pool price mismatch issue.**

---

### 7. ✅ Access Control — HANDLED

```solidity
// adminModule.sol:12-16
modifier onlyGovernance() {
    if (_getGovernanceAddr() != msg.sender) {
        revert FluidDexV2Error(ErrorTypes.DexV2AdminModule__UnauthorizedGovernance);
    }
    _;
}

modifier onlyAuths() {
    if (_isAuth[BASE_SLOT][msg.sender] != 1 && _getGovernanceAddr() != msg.sender) {
        revert FluidDexV2Error(ErrorTypes.DexV2AdminModule__UnauthorizedAuth);
    }
    _;
}
```

**Access control matrix:**
| Function | Access | Notes |
|----------|--------|-------|
| `startOperation` | Public | Entry point for all operations |
| `operate` | `_onlyAfterOperationStarted` | Must be within callback |
| `settle` | `_onlyAfterOperationStarted _reentrancyLock` | Must be within callback, no reentry |
| `operateAdmin` | `onlyAuths` | Auth-restricted admin operations |
| `upgradeTo` | `onlyGovernance` | Governance-only upgrades |
| `updateDexType...` | `onlyGovernance` | Governance-only config changes |
| `addOrRemoveTokens` | `onlyAuths` | Auth-restricted token management |
| `rebalance` | `onlyAuths` | Auth-restricted rebalancing |
| `liquidityCallback` | `msg.sender == LIQUIDITY` | Only from Liquidity layer |

**No unprotected `initialize()`** — the contract uses constructor-based initialization.

**Verdict:** ✅ Comprehensive access control with proper modifier stacking.

---

### 8. ✅ Compiler Bugs — MITIGATED

**Solidity version:** `pragma solidity 0.8.29;`

- **No Vyper** — the protocol is pure Solidity (no Curve-style Vyper reentrancy risks)
- **Solidity 0.8.29** is a recent, well-maintained version
- **ABI encoder v2** is used implicitly (default since 0.8.0)
- **No known critical compiler bugs** for this version

**Verdict:** ✅ Modern compiler version.

---

### 9. ✅ SafeERC20 — HANDLED

```solidity
// base/core/helpers.sol:9
import { SafeTransfer } from "../../../../libraries/safeTransfer.sol";

// Usage throughout:
SafeTransfer.safeTransferFrom(token_, msg.sender, address(this), uint256(netAmount_));
SafeTransfer.safeTransfer(token_, to_, uint256(-netAmount_));
SafeTransfer.safeTransferNative(to_, amount_);
```

Custom `SafeTransfer` library handles:

- Return value checking
- Native token transfers
- No-return-value tokens (USDT)

**Verdict:** ✅ Consistent use of safe transfer patterns.

---

### 10. ⚠️ Centralization Risks — PRESENT (Medium)

**a. Controller can influence fees:**

```solidity
// swapModuleInternals.sol:69-87
if (((params_.dexVariables2 >> DSL.BITS_DEX_V2_VARIABLES2_FETCH_DYNAMIC_FEE_FLAG) & X1 == 1)
    && params_.dexKey.controller != msg.sender) {
    // Use low-level call with gas limit to prevent controller from blocking swaps
    // ...
}
```

The controller can set dynamic fees via an external call. The protocol mitigates this with:

- Gas-limited call to prevent blocking
- Controller bypass when controller IS the swapper

However, a malicious controller could still set extreme fees to extract value from traders.

**b. Auth can add/remove tokens directly:**

```solidity
function addOrRemoveTokens(address token_, int256 amount_) external payable onlyAuths {
```

Auth addresses can deposit or withdraw tokens from the DexV2 contract, potentially draining pool liquidity if compromised.

**c. Governance has upgrade power:**

```solidity
function upgradeTo(address newImplementation_) external onlyGovernance {
```

Standard UUPS proxy upgrade — governance can replace the entire implementation.

**Verdict:** ⚠️ Controller fee influence is a design choice but a centralization risk. Auth token management is powerful. Standard governance upgrade risk. Recommend multisig timelock.

---

### 11. ⚠️ Deflationary Token — PRESENT (Medium)

**Code reference:** `base/core/main.sol:124-143`

The `settle()` function uses `balanceOf()` to determine if tokens were received:

```solidity
uint256 tokenBalance_ = ... IERC20(token_).balanceOf(address(this));

// For callback mode:
IDexV2Callbacks(msg.sender).dexCallback(token_, address(this), uint256(netAmount_));
if ((IERC20(token_).balanceOf(address(this)) - tokenBalance_) < uint256(netAmount_)) {
    revert FluidDexV2Error(ErrorTypes.DexV2Main__BalanceCheckFailed);
}
```

**The Balancer STA attack scenario:**
If a deflationary token (like STA with 1% burn) is used in a DexV2 pool:

1. Each transfer burns 1% of the amount
2. The `balanceOf` check after callback would fail (received < expected)
3. For non-callback transfers using `safeTransferFrom`, the accounting would be incorrect — protocol records `netAmount_` but actually receives less

**For direct `safeTransferFrom`:**

```solidity
SafeTransfer.safeTransferFrom(token_, msg.sender, address(this), uint256(netAmount_));
// No balance check here! Protocol assumes full amount was received
```

This is the classic deflationary token vulnerability where internal accounting diverges from actual balances.

**Verdict:** ⚠️ Deflationary tokens would cause the DexV2 to become underfunded over time. The callback path at least detects the discrepancy, but the direct transfer path does not.

---

### 12. ✅ Slippage — HANDLED

**SwapIn:**

```solidity
if (amountOut_ < params_.amountOutMin) {
    revert FluidDexV2D3D4Error(ErrorTypes.SwapModule__AmountOutLessThanMin);
}
```

**SwapOut:**

```solidity
if (amountIn_ > params_.amountInMax) {
    revert FluidDexV2D3D4Error(ErrorTypes.SwapModule__AmountInMoreThanMax);
}
```

**Deposit (D3):**

```solidity
if (v_.amount0 < params_.amount0Min || v_.amount1 < params_.amount1Min) {
    revert FluidDexV2D3D4Error(ErrorTypes.UserModule__AmountsLessThanMinimum);
}
```

**However — Missing deadline (see #4):** Slippage protection without deadline is weaker because a stale transaction could execute within slippage bounds but at a much worse time-adjusted price.

**During liquidation (Money Market side):**

```solidity
// liquidateModule uses amount0Min = 0, amount1Min = 0 for D3 withdrawals
s_.actionData = abi.encode(-int256(vl_.token0SupplyAmount), -int256(vl_.token1SupplyAmount), 0, 0, params_.to);
```

**Verdict:** ✅ Swap slippage is well-handled. Deposit slippage is handled. No deadline. Liquidation path lacks slippage protection (documented in previous audit).

---

### 13. ⚠️ Fee-on-Transfer Tokens — PRESENT (Medium)

Same as #11. The protocol has no mechanism to detect or handle fee-on-transfer tokens. The callback path's `balanceOf` check would catch the discrepancy and revert, but the direct `safeTransferFrom` path (non-callback) would silently under-fund the protocol.

**Verdict:** ⚠️ Fee-on-transfer tokens are incompatible unless using the callback path.

---

### 14. ⚠️ Rebasing Tokens — PRESENT (Medium)

The protocol tracks supply, borrow, and stored amounts via internal accounting (`PT.addPendingSupply`, `_unaccountedBorrowAmount`, etc.). If a positive rebase increases the contract's token balance, the extra tokens would be "free" — capturable by the next person to call `settle` with appropriate params.

If a negative rebase decreases the contract's balance, the protocol would become underfunded, and withdrawals/borrows would fail.

The `rebalance()` function could partially mitigate this by synchronizing with the Liquidity layer, but rebasing would still corrupt the per-position accounting.

**Verdict:** ⚠️ Rebasing tokens fundamentally incompatible with per-position accounting.

---

## Additional DexV2-Specific Findings

### A. ⚠️ Liquidity Layer Fallback Path — Token Lockup Risk

**Code reference:** `base/core/main.sol:158-201`

```solidity
if (!_callLiquidityLayer(token_, netSupplyAmount_, borrowAmount_, to_, isCallback_)) {
    // Fallback when liquidity layer fails
    if (netAmount_ > 0) {
        // Take funds directly into dex
    } else if (netAmount_ < 0) {
        // Store the amount for later withdrawal
        _userStoredTokenAmount[BASE_SLOT][to_][token_] += uint256(-netAmount_);
    }
}
```

When the Liquidity layer call fails and `netAmount_ < 0` (user should receive tokens):

- Tokens are NOT sent to the user
- Amount is stored in `_userStoredTokenAmount` for later withdrawal
- There is NO explicit function to claim these stored tokens (they can be claimed via a subsequent `settle` with appropriate `storeAmount_`)

**Risk:** If the Liquidity layer consistently fails, user tokens accumulate in `_userStoredTokenAmount` with no straightforward claim mechanism. Users must understand the `settle` function's `storeAmount_` parameter to recover.

---

### B. ⚠️ Controller Gas Limit — Incomplete DoS Protection

**Code reference:** `d3d4common/swapModuleInternals.sol:70-87`

```solidity
if (((params_.dexVariables2 >> DSL.BITS_DEX_V2_VARIABLES2_FETCH_DYNAMIC_FEE_FLAG) & X1 == 1)
    && params_.dexKey.controller != msg.sender) {
    // Use low-level call with gas limit to prevent controller from blocking swaps
```

The protocol uses a gas-limited call to the controller to fetch dynamic fees. This prevents the controller from consuming all gas. However:

- If the controller returns extreme fee values (e.g., 99.99%), the swap would effectively steal value from the trader
- The protocol does NOT validate that the returned fee is within reasonable bounds

**Verdict:** ⚠️ Gas DoS is mitigated. Fee value DoS is not mitigated.

---

### C. ✅ PendingTransfers Clearing — Well-Handled

```solidity
// startOperation:
PT.requireAllPendingTransfersCleared();
```

All pending supply and borrow amounts must be settled to zero before `startOperation` completes. This prevents:

- Leaving unresolved token obligations
- Exploiting partially-settled states

---

## Recommendations Summary

### Critical (implement before deployment)

1. **Token Whitelist Documentation:** Explicitly document that fee-on-transfer, deflationary, and rebasing tokens are NOT supported. Enforce at admin level.
2. **Controller Fee Validation:** Add bounds checking on dynamic fee values returned by controllers (e.g., max 10% of swap amount).

### High

3. **Deadline Parameter:** Add `deadline` to all swap, deposit, and withdraw parameters.
4. **Pool Price Manipulation Protection:** Consider using TWAP or a price oracle as a reference for D3/D4 amount calculations, especially during liquidation.

### Medium

5. **Stored Token Claim Mechanism:** Add a dedicated function for users to claim `_userStoredTokenAmount` directly.
6. **Controller Upgrade Mechanism:** Implement timelock or multisig requirements for controller changes.
7. **Tick Boundary Fuzz Testing:** Extensive fuzzing of tick crossing logic with BigNumber rounding edge cases.

### Low

8. **Documenting `balanceOf()` usage:** Clearly comment the security implications of using `balanceOf` in settle.
9. **Rebalance frequency guidelines:** Document recommended rebalance cadence for maintainers.

---

## Risk Summary

| Severity  | Count | Key Issues                                                                       |
| --------- | ----- | -------------------------------------------------------------------------------- |
| 🔴 High   | 1     | Pool price manipulation / `balanceOf()` in settle                                |
| ⚠️ Medium | 5     | No deadline; Tick rounding; Fee-on-transfer; Rebasing; Controller centralization |
| ⚠️ Low    | 2     | Stored token UX; Documentation gaps                                              |
| ✅ Clean  | 6     | Reentrancy, overflow, access control, SafeERC20, compiler, slippage              |
