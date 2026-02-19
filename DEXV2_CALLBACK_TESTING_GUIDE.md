# DexV2 Callback Testing Guide - Practical Exploit Paths

## Quick Reference: Attack Paths Worth Testing

### Path 1: Pending Borrow Not Cleared (HIGH PRIORITY)

**What to test**: Can we leave pending borrow unresolved after operation?

```solidity
Test Case:
  1. D3 Deposit 1000 USDC
  2. D4 Borrow 500 USDC  
  3. D3 Withdraw 1000 USDC
  4. Settle only supply (not borrow)
  5. Check if PT.requireAllPendingTransfersCleared() catches it
  
Expected: REVERT with PendingBorrowNotCleared
Actual: See exploit POC
```

**Why it matters**: If pending borrow isn't tracked properly, we can leave debt unaccounted in Liquidity protocol

**Test Code**:
```solidity
function testUnclaredBorrow() public {
    dexV2.startOperation(
        abi.encodeWithSelector(
            attacker.test_DepositWithdrawBorrowChain.selector,
            d3Key, d4Key, 1000e6
        )
    );
    // Should revert if protected
    // Should succeed if vulnerable
}
```

---

### Path 2: Supply Pending Count Manipulation (HIGH PRIORITY)

**What to test**: Can we manipulate the pending supply counter?

```solidity
Test Case:
  1. Add pending supply via deposit (count++)
  2. Somehow bypass the decrement mechanism
  3. Call settle with wrong amount
  4. Check if count is still > 0
  
Expected: PT.requireAllPendingTransfersCleared() catches count != 0
Actual: ?
```

**Why it matters**: Pending count is THE guard rail for uncleared transfers

**Key Code to Review**:
```solidity
// In pendingTransfers.sol
function addPendingSupply(address user_, address token_, int256 amount_) internal {
    int256 previousAmount_;
    assembly { previousAmount_ := tload(key_) }
    int256 newAmount_ = previousAmount_ + amount_;
    assembly { tstore(key_, newAmount_) }
    
    // Critical: Does this increment count?
    if (previousAmount_ == 0 && newAmount_ != 0) {
        incrementPendingSupplyCount();  // ← Must be here
    }
}

function requireAllPendingTransfersCleared() internal view {
    if (getPendingSupplyCount() != 0) revert();  // ← Checks count
    if (getPendingBorrowCount() != 0) revert();
}
```

---

### Path 3: Multiple Token Pending Tracking (HIGH PRIORITY)

**What to test**: Can we track pending transfers for multiple tokens?

```solidity
Test Case:
  1. Deposit 1000 USDC (PendingSupply[USDC] += 1000)
  2. Deposit 10 ETH   (PendingSupply[ETH] += 10)
  3. Settle only USDC
  4. ETH still pending - does count reflect this?
  
Expected: getPendingSupplyCount() == 1 (ETH)
          PT.requireAllPendingTransfersCleared() reverts
Actual: ?
```

**Why it matters**: Multi-token operations must track each token independently

**Test Code**:
```solidity
function testMultiTokenPending() public {
    bytes memory callbackData = abi.encodeWithSelector(
        this.callback_MultiToken.selector,
        dexKey
    );
    
    try dexV2.startOperation(callbackData) {
        fail("Should have reverted with pending ETH");
    } catch (bytes memory reason) {
        assertTrue(
            bytes(reason).length > 0 && 
            (bytes32(reason) == keccak256("PendingSupplyNotCleared()") ||
             bytes32(reason) == keccak256("PendingBorrowNotCleared()"))
        );
    }
}

function callback_MultiToken(DexKey calldata dexKey_) 
    external returns (bytes memory) 
{
    // Deposit USDC
    dexV2.operate(3, 2, encodeDeposit(USDC, 1000e6));
    
    // Deposit ETH
    dexV2.operate(3, 2, encodeDeposit(ETH, 10e18));
    
    // Settle only USDC
    dexV2.settle(USDC, int(1000e6), 0, 0, msg.sender, false);
    
    // ETH still pending! Will it catch this?
    return abi.encode(true);
}
```

---

### Path 4: Fee Collection Double-Spend (MEDIUM PRIORITY)

**What to test**: Can fees be collected multiple times from one position?

```solidity
Test Case:
  1. Create D3 position with 1000 USDC
  2. Perform swaps to accumulate fees
  3. Collect 100 USDC in fees
  4. Collect 100 USDC in fees AGAIN (from same position?)
  5. Position only accrued 100 USDC, but we collected 200
  
Expected: Position shows 0 fees after first collect
Actual: ?
```

**Why it matters**: Fee double-spend = direct loss to protocol

**Key Code to Review**:
```solidity
// In D3UserModule or wherever fees are tracked
// Look for:
struct UserPosition {
    uint256 liquidity;
    uint256 feeAccrued0;  // ← Is this decremented after collect?
    uint256 feeAccrued1;
}

// When collecting fees:
function collectFees(...) {
    fee0 = position.feeAccrued0;      // Read fee
    position.feeAccrued0 = 0;          // ← Must zero out
    // If this reset is missing, bug exists!
}
```

**Test Code**:
```solidity
function testDoubleFeeCollect() public {
    // Create position and accrue fees
    createPositionAndGenerateFees();
    
    uint256 balanceBefore = token0.balanceOf(address(this));
    
    // First fee collection
    dexV2.operate(3, 2, collectFees(positionId));
    uint256 fees1 = token0.balanceOf(address(this)) - balanceBefore;
    
    // Second fee collection (same position)
    dexV2.operate(3, 2, collectFees(positionId));
    uint256 fees2 = token0.balanceOf(address(this)) - (balanceBefore + fees1);
    
    assertTrue(fees2 == 0, "Collected fees twice!");
}
```

---

### Path 5: SKIP_TRANSFERS Bypass (MEDIUM PRIORITY)

**What to test**: Does SKIP_TRANSFERS actually skip liquidity layer?

```solidity
Test Case:
  1. Create supply + borrow that equal (both 1000)
  2. Settle with equal amounts
  3. Code path: if (supplyAmount_ == borrowAmount_) { SKIP_TRANSFERS }
  4. Did tokens actually move? Did Liquidity layer record it?
  
Expected: SKIP_TRANSFERS only works for legitimate equal supply/borrow
Actual: ?
```

**Why it matters**: Skipping Liquidity layer could bypass accounting

**Key Code Location**:
```solidity
// In base/core/helpers.sol - settle() method
function settle(...) {
    if (supplyAmount_ == borrowAmount_) {
        // Supply and Borrow are cancelling each other out
        // hence we can skip transfers
        try LIQUIDITY.operate(..., abi.encode(..., SKIP_TRANSFERS, ...)) 
        { success_ = true; }
    }
}
```

**Questions**:
- When would supply == borrow legitimately?
- Can attacker create positions where this always triggers?
- Does Liquidity protocol respect SKIP_TRANSFERS?
- What if LIQUIDITY.operate() call fails?

---

### Path 6: Unwhitelisted Pool Initialization (MEDIUM PRIORITY)

**What to test**: Can we initialize a D3/D4 pool without whitelisting?

```solidity
Test Case:
  1. Call dexV2.operate(3, 1, initializePool(newDexKey))
  2. Was whitelisting check enforced?
  3. If pool initialized, can anyone now deposit?
  
Expected: Initialize requires whitelisting
Actual: ?
```

**Why it matters**: Unwhitelisted pool = uncontrolled risk

**Test Code**:
```solidity
function testUnwhitelistedInit() public {
    dexV2.startOperation(
        abi.encodeWithSelector(this.callback_Init.selector, newDexKey)
    );
    // Should revert if whitelisting required
}

function callback_Init(DexKey calldata key_) external returns (bytes memory) {
    // Try to initialize without being whitelisted
    dexV2.operate(3, 1, encodeInitialize(key_));
    dexV2.settle(key_.token0, 0, 0, 0, msg.sender, false);
    return abi.encode(true);
}
```

---

### Path 7: DexCallback Token Redirect (MEDIUM PRIORITY)

**What to test**: Can dexCallback redirect tokens to attacker?

```solidity
Test Case:
  1. Settle with isCallback=true for 1000 USDC withdrawal
  2. System calls: IDexV2Callbacks(msg.sender).dexCallback(USDC, address(dex), 1000e6)
  3. Our dexCallback receives this call
  4. We transfer tokens to attacker instead
  
Expected: Tokens go to DexV2 only, not attacker
Actual: Attacker could code:
        IERC20(token_).transfer(attacker, amount_)
```

**Why it matters**: Callback could be vector for token theft

**Test Code**:
```solidity
contract MaliciousDexCallback is IDexV2Callbacks {
    address attacker = 0x...;
    
    function dexCallback(address token_, address to_, uint256 amount_) 
        external override 
    {
        // Redirect to attacker!
        IERC20(token_).transfer(attacker, amount_);
    }
}

function testCallbackRedirect() public {
    MaliciousDexCallback malicious = new MaliciousDexCallback();
    
    // Execute operation through malicious contract
    dexV2.startOperation(
        abi.encodeWithSelector(
            malicious.callback_Withdraw.selector, dexKey
        )
    );
    
    // Check if attacker received tokens
    assertGreater(
        USDC.balanceOf(attacker), 0,
        "Callback redirected tokens to attacker!"
    );
}
```

**Note**: This attack is mitigated by the operation lock (no `startOperation` nesting), but still worth verifying the system is using `settle` safely.

---

### Path 8: Extreme Tick Range Liquidity Control (LOW PRIORITY)

**What to test**: Can we deposit across all ticks to control all prices?

```solidity
Test Case:
  1. Deposit 10000 USDC with ticks [-887272, +887272]
  2. This covers ALL possible price points
  3. Now we control all liquidity
  4. Can we block swaps or extract all swap fees?
  
Expected: Probably should have limits per position
Actual: ?
```

**Why it matters**: Monopoly control of all liquidity

**Test Code**:
```solidity
function testExtremeTickRange() public {
    dexV2.startOperation(
        abi.encodeWithSelector(
            this.callback_ExtremeRange.selector,
            dexKey,
            1000000e6  // Huge deposit
        )
    );
}

function callback_ExtremeRange(
    DexKey calldata key_, 
    uint256 amount_
) external returns (bytes memory) {
    dexV2.operate(3, 2, abi.encodeWithSignature(
        "deposit((address,address,uint24,uint24,address),int24,int24,bytes32,uint256,uint256,uint256,uint256)",
        key_,
        type(int24).min,     // -887272
        type(int24).max,     // +887272
        bytes32("extreme"),
        amount_,
        amount_,
        0, 0
    ));
    
    dexV2.settle(key_.token0, int(amount_), 0, 0, msg.sender, false);
    return abi.encode(true);
}
```

---

## Verification Checklist

### For Each Exploit Path:

- [ ] Understand the attack flow
- [ ] Identify which library/contract contains the guard
- [ ] Write test that SHOULD fail if vulnerable
- [ ] Run test against actual deployed code
- [ ] If test passes (no revert), file bug report
- [ ] Document finding with:
  - Impact assessment
  - Proof of Concept code
  - Recommended fix
  - Severity rating

### Code Review Checklist:

- [ ] PendingTransfers.incrementPendingSupplyCount() properly called on new pending
- [ ] PendingTransfers.decrementPendingSupplyCount() properly called when pending → 0
- [ ] Multiple tokens tracked independently
- [ ] Fee collection resets `feeAccrued` to zero
- [ ] D3/D4 initialize() checks whitelisting
- [ ] settle() with equal supply/borrow is intentional behavior
- [ ] dexCallback() cannot loop back into startOperation()
- [ ] Tick ranges have reasonable minimums/maximums

---

## Running Tests

```bash
# Test specific path
forge test --match "test_DepositWithdrawBorrowChain" -vvv

# Test all paths
forge test --match "ExploitPOC" -vvv --ffi

# With gas usage
forge test --match "Exploit" --gas-report

# Test against fork
forge test --match "Exploit" --fork-url <RPC_URL> -vvv
```

---

## Bug Bounty Scoring

| Finding | Severity | Score |
|---------|----------|-------|
| Uncleared pending transfers | CRITICAL | 100 |
| Multiple token tracking failure | CRITICAL | 100 |
| Fee double-spend | HIGH | 50 |
| Whitelisting bypass | HIGH | 50 |
| DexCallback token redirect | MEDIUM | 25 |
| SKIP_TRANSFERS bypass | MEDIUM | 25 |
| Extreme tick DoS | LOW | 10 |

---

## References for Reviewing

1. **PendingTransfers Library**:
   - Location: `contracts/libraries/pendingTransfers.sol`
   - Focus on: incrementPendingSupplyCount(), getPendingSupplyCount()

2. **OperationControl Library**:
   - Location: `contracts/libraries/operationControl.sol`
   - Focus on: activateOperation(), isOperationActive()

3. **DexV2 Main**:
   - Location: `contracts/protocols/dexV2/base/core/main.sol`
   - Focus on: startOperation(), settle(), requireAllPendingTransfersCleared()

4. **D3/D4 User Modules**:
   - Location: `contracts/protocols/dexV2/dexTypes/d3/core/userModule.sol`
   - Location: `contracts/protocols/dexV2/dexTypes/d4/core/userModule.sol`
   - Focus on: deposit(), withdraw(), borrow(), payback(), whitelisting checks

5. **Liquidity Integration**:
   - Check how SKIP_TRANSFERS is handled
   - Verify exchange price calculations
