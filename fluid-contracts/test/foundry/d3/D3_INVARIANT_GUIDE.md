# D3 Invariant System Guide

> This section covers the D3 (smart collateral) invariant testing framework.

## Files
- `DexV2D3FuzzingActor.sol` – Contract actor with callbacks
- `D3InvariantHandler.sol` – Multi-actor handler with ghost variables
- `D3InvariantTest.t.sol` – Invariant test wiring
- Reference: `d3Test.t.sol` – Unit tests showing correct patterns

## Callback/Settle Flow (D3)

### Step-by-Step
1. **Handler calls actor**: `actor.swapOut(params)`
2. **Actor starts operation**: `dexV2.startOperation(abi.encodeWithSelector(this._swapOutCallback.selector, params))`
3. **DexV2 activates context** and calls back: `actor.startOperationCallback(data)`
4. **startOperationCallback routes** to encoded method: `_swapOutCallback(params)`
5. **_swapOutCallback calls DexV2**: `dexV2.operate(DEX_TYPE_D3, D3_USER_MODULE_ID, abi.encodeWithSelector(DEX_V2_SWAP_OUT_SELECTOR, params))`
6. **DexV2 updates state** and sets pending transfers
7. **Actor settles pending supply**:
   - Read `PENDING_SUPPLY_SLOT` via transient storage
   - Call `dexV2.settle(token, -amount, 0, feeAmount, to, IS_CALLBACK)`
8. **DexV2 finalizes**: `requireAllPendingTransfersCleared()`

### Key Code Patterns

#### Actor (DexV2D3FuzzingActor.sol)
```solidity
function swapOut(SwapOutParams memory p_) external {
    dexV2.startOperation(abi.encodeWithSelector(this._swapOutCallback.selector, p_));
}

function startOperationCallback(bytes calldata data_) external returns (bytes memory) {
    (address target, bytes memory callData) = abi.decode(data_, (address, bytes));
    (bool success, bytes memory result) = address(this).call(callData);
    require(success, "callback failed");
    _clearPendingSupply();
    return result;
}

function _swapOutCallback(SwapOutParams memory p_) internal {
    dexV2.operate(DEX_TYPE_D3, D3_USER_MODULE_ID, abi.encodeWithSelector(
        DEX_V2_SWAP_OUT_SELECTOR, p_));
}

function dexCallback(address token_, address to_, uint256 amount_) external {
    // Called by dexV2 during settlement
    IERC20(token_).transferFrom(address(this), to_, amount_);
}

function _clearPendingSupply() internal {
    // Read PENDING_SUPPLY_SLOT via transient storage
    bytes32 slot = keccak256(abi.encode(PENDING_SUPPLY_SLOT, address(this), token));
    uint256 pending = uint256(vm.load(address(dexV2), slot));
    if (pending > 0) {
        dexV2.settle(token, -int256(pending), 0, 0, address(this), IS_CALLBACK);
    }
}
```

#### Handler (D3InvariantHandler.sol)
```solidity
function swapOut(uint256 amount0, uint256 amount1, uint256 actorSeed) external {
    amount0 = bound(amount0, 1, MAX_AMOUNT);
    amount1 = bound(amount1, 1, MAX_AMOUNT);
    DexV2D3FuzzingActor actor_ = _pickActor(actorSeed);

    SwapOutParams memory p_ = SwapOutParams({
        dexKey: dexKey,
        tickLower: _actorTickLower[address(actor_)],
        tickUpper: _actorTickUpper[address(actor_)],
        positionSalt: bytes32("0x1"),
        amount0: amount0,
        amount1: amount1,
        amount0Min: 0,
        amount1Min: 0
    });

    try actor_.swapOut(p_) returns (uint256 a0, uint256 a1, uint256 f0, uint256 f1, uint256 liquidity) {
        ghost_totalSwapsOut += a0 + a1;
        ghost_totalFees += f0 + f1;
        ghost_operationCount++;
    } catch {
        ghost_zeroOps++;
    }
}
```

#### Test (D3InvariantTest.t.sol)
```solidity
function setUp() public override {
    super.setUp();
    handler = new D3InvariantHandler(dexV2, USDC, USDT, DAI);
    targetContract(address(handler));
    targetSelector(FuzzSelector({
        addr: address(handler),
        selectors: [
            D3InvariantHandler.deposit.selector,
            D3InvariantHandler.withdraw.selector,
            D3InvariantHandler.swapIn.selector,
            D3InvariantHandler.swapOut.selector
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
    assertTrue(reserve1 < type(uint128).max, "reserve1 overflow);
}
```

## Adding New Actions (D3)

### 1. Add to Actor
```solidity
function newAction(NewParams memory p_) external {
    dexV2.startOperation(abi.encodeWithSelector(this._newActionCallback.selector, p_));
}

function _newActionCallback(NewParams memory p_) internal {
    dexV2.operate(DEX_TYPE_D3, D3_USER_MODULE_ID, abi.encodeWithSelector(Module.newAction.selector, p_));
    _clearPendingSupply(); // or specific settle logic
}
```

### 2. Add to Handler
```solidity
function newAction(uint256 param1, uint256 param2, uint256 actorSeed) external {
    param1 = bound(param1, MIN, MAX);
    param2 = bound(param2, MIN, MAX);
    DexV2D3FuzzingActor actor_ = _pickActor(actorSeed);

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
        D3InvariantHandler.newAction.selector
    ]
}));
```

## Writing New Invariants (D3)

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

function invariant_accountingConsistency() public view {
    // Compare ghost totals vs actual pool state
    (uint256 reserve0, uint256 reserve1) = _getReserves(dexKey);
    // Add checks against ghost_totalDeposits, ghost_totalWithdraws, etc.
}
```

## Key Constants (from baseSetup.t.sol)
- `PENDING_SUPPLY_SLOT = 0x1f9fe0a780efbf168c8fd810da059a7db6663cde8eba217dd821a7835cf20a90`
- `DEX_TYPE_D3 = 3`
- `D3_USER_MODULE_ID = 2`
- `DEX_V2_DEPOSIT_SELECTOR`
- `DEX_V2_WITHDRAW_SELECTOR`
- `DEX_V2_SWAP_IN_SELECTOR`
- `DEX_V2_SWAP_OUT_SELECTOR`

## Running D3 Tests
```bash
forge test --match-contract D3InvariantTest -vv
```
