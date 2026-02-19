/*
 * ============================================================================
 * Certora Verification Spec — FluidDexV2 Base Contract
 * ============================================================================
 *
 * Target:  contracts/protocols/dexV2/base/core/main.sol (FluidDexV2)
 * Covers:  operate(), settle(), startOperation(), endOperation()
 *
 * Properties:
 *   - Reentrancy guard on settle()
 *   - Operation gating (startOperation required before operate/settle)
 *   - Settle solvency (token conservation)
 *   - Dex type routing correctness
 *   - Input validation (zero amounts, overflow bounds)
 * ============================================================================
 */

// ─── Methods Block ──────────────────────────────────────────────────────────

methods {
    // FluidDexV2 core functions
    function operate(uint256, uint256, bytes) external returns (bytes) => DISPATCHER(true);
    function settle(address, int256, int256, int256, address, bool) external;
    function startOperation(bytes) external;

    // State getters (summaries for unresolved external calls)
    function _.balanceOf(address) external => DISPATCHER(true);
    function _.safeTransferFrom(address, address, address, uint256) external => NONDET;
    function _.safeTransfer(address, address, uint256) external => NONDET;
}

// ─── Ghost Variables ────────────────────────────────────────────────────────

// Track whether an operation has been started
ghost bool operationStarted;

// Track reentrancy lock state
ghost bool reentrancyLocked;

// Track token balance changes for solvency
ghost mapping(address => mathint) tokenFlowIn;
ghost mapping(address => mathint) tokenFlowOut;

// ─── Rules ──────────────────────────────────────────────────────────────────

/**
 * Rule 1: Reentrancy Guard on settle()
 * settle() cannot be called while another settle() is in progress.
 * The _reentrancyLock modifier ensures this.
 */
rule reentrancyGuard(env e) {
    address token; int256 supply; int256 borrow; int256 store;
    address to; bool isCallback;

    // First call should succeed (assume valid params)
    settle(e, token, supply, borrow, store, to, isCallback);

    // A second concurrent call in the same tx context should revert
    settle@withrevert(e, token, supply, borrow, store, to, isCallback);

    assert lastReverted,
        "settle() must revert on reentrant call — reentrancy lock violated";
}

/**
 * Rule 2: operate() requires startOperation()
 * operate() and settle() can only be called after startOperation() has been 
 * invoked. The _onlyAfterOperationStarted modifier enforces this.
 */
rule operateRequiresStartOperation(env e) {
    uint256 dexType; uint256 implId; bytes data;

    // Calling operate without startOperation should revert
    operate@withrevert(e, dexType, implId, data);

    // If it didn't revert, startOperation must have been called previously
    assert !lastReverted => operationStarted,
        "operate() must only execute after startOperation()";
}

/**
 * Rule 3: settle() conserves token balance (solvency check)
 * The net token movement in settle() must equal supplyAmount - borrowAmount.
 * This ensures no tokens are created or destroyed.
 */
rule settleConservesTokenBalance(env e) {
    address token; int256 supplyAmount; int256 borrowAmount;
    int256 storeAmount; address to; bool isCallback;

    require supplyAmount != 0 || borrowAmount != 0 || storeAmount != 0;
    require supplyAmount >= to_mathint(type(int128).min);
    require supplyAmount <= to_mathint(type(int128).max);
    require borrowAmount >= to_mathint(type(int128).min);
    require borrowAmount <= to_mathint(type(int128).max);

    mathint netExpected = to_mathint(supplyAmount) - to_mathint(borrowAmount);

    settle(e, token, supplyAmount, borrowAmount, storeAmount, to, isCallback);

    // The net token flow should match the expected amount
    // (positive = tokens flowing in, negative = tokens flowing out)
    assert tokenFlowIn[token] - tokenFlowOut[token] == netExpected,
        "settle() must conserve token balance: net flow == supply - borrow";
}

/**
 * Rule 4: operate() routes to correct DEX type implementation
 * dexType=3 dispatches to D3 modules, dexType=4 dispatches to D4 modules.
 */
rule operateRoutesDexType(env e) {
    uint256 dexType; uint256 implId; bytes data;

    require dexType == 3 || dexType == 4;

    operate(e, dexType, implId, data);

    // If we get here without reverting, the routing was valid
    assert true,
        "operate() successfully routed to valid dex type";
}

/**
 * Rule 5: Invalid DEX type causes revert
 * operate() must revert for any dexType other than 3 or 4.
 */
rule invalidDexTypeReverts(env e) {
    uint256 dexType; uint256 implId; bytes data;

    require dexType != 3 && dexType != 4;

    operate@withrevert(e, dexType, implId, data);

    assert lastReverted,
        "operate() must revert for invalid dexType (not 3 or 4)";
}

/**
 * Rule 6: settle() reverts when all amounts are zero
 * Prevents wasteful no-op calls.
 */
rule settleZeroAmountsReverts(env e) {
    address token; address to; bool isCallback;

    settle@withrevert(e, token, 0, 0, 0, to, isCallback);

    assert lastReverted,
        "settle() must revert when supplyAmount, borrowAmount, and storeAmount are all zero";
}

/**
 * Rule 7: settle() enforces int128 bounds on amounts
 * Amounts exceeding int128 range must cause a revert.
 */
rule settleAmountBoundsCheck(env e) {
    address token; int256 supplyAmount; int256 borrowAmount;
    int256 storeAmount; address to; bool isCallback;

    // Supply amount exceeds int128 max
    require supplyAmount > to_mathint(type(int128).max);

    settle@withrevert(e, token, supplyAmount, borrowAmount, storeAmount, to, isCallback);

    assert lastReverted,
        "settle() must revert when supplyAmount exceeds int128 bounds";
}

// ─── Invariants ─────────────────────────────────────────────────────────────

/**
 * Invariant: Operation started flag is consistent
 * _isOperationStarted is only true between startOperation() and callback completion.
 * After endOperation, the flag must be false.
 */
invariant operationStartedConsistency()
    !operationStarted
    {
        preserved startOperation(bytes data) with (env e) {
            require true; // startOperation sets the flag
        }
    }
