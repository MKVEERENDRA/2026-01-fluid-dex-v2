# D4 Invariant System Guide

> This section covers the D4 (smart debt) invariant testing framework.

## Files
- `DexV2D4FuzzingActor.sol` – Contract actor with callbacks
- `D4InvariantHandler.sol` – Multi-actor handler with ghost variables
- `D4InvariantTest.t.sol` – Invariant test wiring
- Reference: `d4Test.t.sol` – Unit tests showing correct patterns

## Callback/Settle Flow (D4)

### Step-by-Step
1. **Handler calls actor**: `actor.borrow(params)`
2. **Actor starts operation**: `dexV2.startOperation(abi.encodeWithSelector(this._borrowCallback.selector, params))`
3. **DexV2 activates context** and calls back: `actor.startOperationCallback(data)`
4. **startOperationCallback routes** to encoded method: `_borrowCallback(params)`
5. **_borrowCallback calls DexV2**: `dexV2.operate(DEX_TYPE_D4, D4_USER_MODULE_ID, abi.encodeWithSelector(DEX_V2_BORROW_SELECTOR, params))`
6. **DexV2 updates state** and sets pending transfers
7. **Actor settles pending transfers**:
   - Read `PENDING_SUPPLY_SLOT` and `PENDING_BORROW_SLOT` via transient storage
   - Call `dexV2.settle(token, supplyAmount, borrowAmount, storeAmount, to, IS_CALLBACK)`
8. **DexV2 finalizes**: `requireAllPendingTransfersCleared()`

### Key Difference from D3
- D4 must settle **both** `pendingSupply` and `pendingBorrow`
- Track net borrows per actor for safe payback bounds

### Key Code Patterns

#### Actor (DexV2D4FuzzingActor.sol)
```solidity
function borrow(BorrowParams memory p_) external {
    dexV2.startOperation(abi.encodeWithSelector(this._borrowCallback.selector, p_));
}

function startOperationCallback(bytes calldata data_) external returns (bytes memory) {
    (address target, bytes memory callData) = abi.decode(data_, (address, bytes));
    (bool success, bytes memory result) = address(this).call(callData);
    require(success, "callback failed");
    _clearPendingTransfers();
    return result;
}

function _borrowCallback(BorrowParams memory p_) internal {
    dexV2.operate(DEX_TYPE_D4, D4_USER_MODULE_ID, abi.encodeWithSelector(
        DEX_V2_BORROW_SELECTOR, p_));
}

function _clearPendingTransfers() internal {
    // Clear both pendingSupply and pendingBorrow
    _clearPendingSupply();
    _clearPendingBorrow();
}

function _clearPendingSupply() internal {
    bytes32 slot = keccak256(abi.encode(PENDING_SUPPLY_SLOT, address(this), token));
    uint256 pending = uint256(vm.load(address(dexV2), slot));
    if (pending > 0) {
        dexV2.settle(token, -int256(pending), 0, 0, address(this), IS_CALLBACK);
    }
}

function _clearPendingBorrow() internal {
    bytes32 slot = keccak256(abi.encode(PENDING_BORROW_SLOT, address(this), token));
    uint256 pending = uint256(vm.load(address(dexV2), slot));
    if (pending > 0) {
        dexV2.settle(token, 0, int256(pending), 0, address(this), IS_CALLBACK);
    }
}
```

#### Handler (D4InvariantHandler.sol)
```solidity
function borrow(uint256 amount0, uint256 amount1, uint256 actorSeed) external {
    amount0 = bound(amount0, 1, MAX_BORROW);
    amount1 = bound(amount1, 1, MAX_BORROW);
    DexV2D4FuzzingActor actor_ = _pickActor(actorSeed);

    BorrowParams memory p_ = BorrowParams({
        dexKey: dexKey,
        tickLower: _actorTickLower[address(actor_)],
        tickUpper: _actorTickUpper[address(actor_)],
        positionSalt: bytes32("0x1"),
        amount0: amount0,
        amount1: amount1,
        amount0Min: 0,
        amount1Min: 0
    });

    try actor_.borrow(p_) returns (uint256 a0, uint256 a1, uint256 f0, uint256 f1, uint256) {
        ghost_totalBorrows += a0 + a1;
        ghost_totalFees += f0 + f1;
        _actorNetBorrows[address(actor_)][0] += a0;
        _actorNetBorrows[address(actor_)][1] += a1;
        ghost_operationCount++;
    } catch {
        ghost_zeroOps++;
    }
}

function payback(uint256 amount0, uint256 amount1, uint256 actorSeed) external {
    DexV2D4FuzzingActor actor_ = _pickActor(actorSeed);
    uint256 net0 = _actorNetBorrows[address(actor_)][0];
    uint256 net1 = _actorNetBorrows[address(actor_)][1];

    if (net0 == 0 && net1 == 0) {
        ghost_zeroOps++;
        return;
    }

    amount0 = net0 == 0 ? 0 : bound(amount0, 1, net0);
    amount1 = net1 == 0 ? 0 : bound(amount1, 1, net1);

    PaybackParams memory p_ = PaybackParams({
        dexKey: dexKey,
        tickLower: _actorTickLower[address(actor_)],
        tickUpper: _actorTickUpper[address(actor_)],
        positionSalt: bytes32("0x1"),
        amount0: amount0,
        amount1: amount1,
        amount0Min: 0,
        amount1Min: 0
    });

    try actor_.payback(p_) returns (uint256 a0, uint256 a1, uint256 f0, uint256 f1, uint256) {
        ghost_totalPaybacks += a0 + a1;
        ghost_totalFees += f0 + f1;
        _actorNetBorrows[address(actor_)][0] -= a0;
        _actorNetBorrows[address(actor_)][1] -= a1;
        ghost_operationCount++;
    } catch {
        ghost_zeroOps++;
    }
}
```

#### Test (D4InvariantTest.t.sol)
```solidity
function setUp() public override {
    super.setUp();
    handler = new D4InvariantHandler(dexV2, USDC, USDT, DAI);
    targetContract(address(handler));
    targetSelector(FuzzSelector({
        addr: address(handler),
        selectors: [
            D4InvariantHandler.borrow.selector,
            D4InvariantHandler.payback.selector,
            D4InvariantHandler.swapIn.selector,
            D4InvariantHandler.swapOut.selector
        ]
    }));
}

function invariant_poolInitialized() public view {
    uint160 sqrtPriceX96 = _getSqrtPriceX96(dexKey);
    assertTrue(sqrtPriceX96 > 0, "pool not initialized");
}

function invariant_reservesWithinUint128() public view {
    (uint256 reserve0, uint256 reserve1) = _getReserves(dexKey);
    assertTrue(reserve0 < type(uint128).max, "reserve0 overflow");
    assertTrue(reserve1 < type(uint128).max, "reserve1 overflow");
}
```

## Adding New Actions (D4)

### 1. Add to Actor
```solidity
function newAction(NewParams memory p_) external {
    dexV2.startOperation(abi.encodeWithSelector(this._newActionCallback.selector, p_));
}

function _newActionCallback(NewParams memory p_) internal {
    dexV2.operate(DEX_TYPE_D4, D4_USER_MODULE_ID, abi.encodeWithSelector(Module.newAction.selector, p_));
    _clearPendingTransfers(); // Always clear both supply and borrow
}
```

### 2. Add to Handler
```solidity
function newAction(uint256 param1, uint256 param2, uint256 actorSeed) external {
    param1 = bound(param1, MIN, MAX);
    param2 = bound(param2, MIN, MAX);
    DexV2D4FuzzingActor actor_ = _pickActor(actorSeed);

    NewParams memory p_ = NewParams({...});
    try actor_.newAction(p_) returns (...) {
        ghost_newActions++;
        ghost_operationCount++;
    } catch {
        ghost_zeroOps++;
    }
}
```

### 3. Add to Test
```solidity
targetSelector(FuzzSelector({
    addr: address(handler),
    selectors: [
        // ... existing selectors
        D4InvariantHandler.newAction.selector
    ]
}));
```

## Writing New Invariants (D4)

### General Pattern
```solidity
function invariant_name() public view {
    // 1. Read real state
    // 2. Compare against ghost variables or expected bounds
    // 3. Emit diagnostic events
    assertTrue(condition, "description");
    emit InvariantResult("name", true, "ok");
    emit GhostVariable("metric", value);
}
```

### Examples
```solidity
function invariant_priceBounds() public view {
    uint160 sqrtPriceX96 = _getSqrtPriceX96(dexKey);
    uint160 minPrice = TickMath.getSqrtRatioAtTick(MIN_TICK);
    uint160 maxPrice = TickMath.getSqrtRatioAtTick(MAX_TICK);
    assertTrue(sqrtPriceX96 >= minPrice && sqrtPriceX96 <= maxPrice, "price out of bounds");
}

function invariant_netBorrowConsistency() public view {
    // Check that ghost net borrows match actual position state
    // This would require reading position data from storage
}
```

## Key Constants (from baseSetup.t.sol)
- `PENDING_SUPPLY_SLOT = 0x1f9fe0a780efbf168c8fd810da059a7db6663cde8eba217dd821a7835cf20a90`
- `PENDING_BORROW_SLOT = 0xc635a7f3d9cd0b7d4d1f19812847a3c1f84d9f5e2122dad3be5b18f057c49939`
- `DEX_TYPE_D4 = 4`
- `D4_USER_MODULE_ID = 2`
- `DEX_V2_BORROW_SELECTOR`
- `DEX_V2_PAYBACK_SELECTOR`
- `DEX_V2_SWAP_IN_SELECTOR`
- `DEX_V2_SWAP_OUT_SELECTOR`

## Running D4 Tests
```bash
forge test --match-contract D4InvariantTest -vv
```
