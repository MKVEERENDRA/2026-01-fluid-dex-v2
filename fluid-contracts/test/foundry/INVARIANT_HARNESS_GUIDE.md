# Invariant Harness Guide (D3, D4, MoneyMarket)

> This guide explains the invariant testing framework for FluidDexV2 D3, D4, and MoneyMarket. It covers the callback/settle patterns, how to add new actions, and how to write invariants.

---

## Table of Contents
- [Overview](#overview)
- [D3 Invariant System](#d3-invariant-system)
- [D4 Invariant System](#d4-invariant-system)
- [MoneyMarket Invariant System](#moneymarket-invariant-system)
- [Callback/Settle Walkthrough](#callbacksettle-walkthrough)
- [Adding New Actions](#adding-new-actions)
- [Writing New Invariants](#writing-new-invariants)
- [File Reference](#file-reference)

---

## Overview

FluidDexV2 enforces a strict execution model via callbacks and delegatecalls. Invariant testing therefore requires **contract actors** that implement callbacks, not EOAs with `vm.prank`.

Key concepts:
- `startOperation` → `startOperationCallback` → `operate` → `settle`
- Multi-actor fuzzing via handler contracts
- Ghost variables for tracking state
- Bounded fuzz inputs to keep reverts low

---

## D3 Invariant System

### Files
- `test/foundry/dexV2/d3/DexV2D3FuzzingActor.sol` – Contract actor with callbacks
- `test/foundry/dexV2/d3/D3InvariantHandler.sol` – Multi-actor handler with ghost vars
- `test/foundry/dexV2/d3/D3InvariantTest.t.sol` – Invariant test wiring

### Actor Pattern
```solidity
contract DexV2D3FuzzingActor is IDexV2Callbacks {
    function deposit(DepositParams memory p_) external payable {
        dexV2.startOperation(abi.encodeWithSelector(this._depositCallback.selector, p_));
    }

    function startOperationCallback(bytes calldata data_) external returns (bytes memory) {
        (address target, bytes memory callData) = abi.decode(data_, (address, bytes));
        (bool success, bytes memory result) = address(this).call(callData);
        require(success, "callback failed");
        _clearPendingSupply();
        return result;
    }

    function _depositCallback(DepositParams memory p_) internal {
        dexV2.operate(DEX_TYPE_D3, D3_USER_MODULE_ID, abi.encodeWithSelector(
            DEX_V2_DEPOSIT_SELECTOR, p_));
    }

    function dexCallback(address token_, address to_, uint256 amount_) external {
        // Called by dexV2 during settlement
        IERC20(token_).transferFrom(address(this), to_, amount_);
    }

    function _clearPendingSupply() internal {
        // Read PENDING_SUPPLY_SLOT via transient storage
        // Call dexV2.settle for each pending token
    }
}
```

### Handler Pattern
```solidity
contract D3InvariantHandler is Test {
    DexV2D3FuzzingActor[] internal _actors;
    mapping(address => uint256) internal _nftId;
    mapping(address => uint256) internal _positionIndex;

    uint256 public ghost_totalDeposits;
    uint256 public ghost_totalWithdraws;
    uint256 public ghost_operationCount;
    uint256 public ghost_zeroOps;

    function deposit(uint256 amount0, uint256 amount1, uint256 actorSeed) external {
        amount0 = bound(amount0, 1, MAX_AMOUNT);
        amount1 = bound(amount1, 1, MAX_AMOUNT);
        DexV2D3FuzzingActor actor_ = _pickActor(actorSeed);

        DepositParams memory p_ = DepositParams({
            dexKey: dexKey,
            tickLower: TICK_LOWER,
            tickUpper: TICK_UPPER,
            positionSalt: bytes32("0x1"),
            amount0: amount0,
            amount1: amount1,
            amount0Min: 0,
            amount1Min: 0
        });

        try actor_.deposit{value: amount0}(p_) returns (uint256 a0, uint256 a1, uint256 f0, uint256 f1, uint256 liquidity) {
            ghost_totalDeposits += a0 + a1;
            ghost_operationCount++;
        } catch {
            ghost_zeroOps++;
        }
    }

    function _pickActor(uint256 seed_) internal view returns (DexV2D3FuzzingActor) {
        return _actors[bound(seed_, 0, _actors.length - 1)];
    }
}
```

### Test Wiring
```solidity
contract D3InvariantTest is DexV2BaseSetup {
    D3InvariantHandler public handler;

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
        // Check pool state
    }

    function invariant_operationCountNonNegative() public view {
        assertTrue(handler.ghost_operationCount() >= 0);
    }
}
```

---

## D4 Invariant System

### Files
- `test/foundry/dexV2/d4/DexV2D4FuzzingActor.sol` – Contract actor with callbacks
- `test/foundry/dexV2/d4/D4InvariantHandler.sol` – Multi-actor handler
- `test/foundry/dexV2/d4/D4InvariantTest.t.sol` – Invariant test wiring

### Key Differences from D3
- Must settle **both** `pendingSupply` and `pendingBorrow`
- Uses `PENDING_SUPPLY_SLOT` and `PENDING_BORROW_SLOT`
- Tracks net borrows per actor for safe payback bounds

### Actor Example (borrow)
```solidity
function borrow(BorrowParams memory p_) external {
    dexV2.startOperation(abi.encodeWithSelector(this._borrowCallback.selector, p_));
}

function _borrowCallback(BorrowParams memory p_) internal {
    dexV2.operate(DEX_TYPE_D4, D4_USER_MODULE_ID, abi.encodeWithSelector(
        DEX_V2_BORROW_SELECTOR, p_));
}

function _clearPendingTransfers() internal {
    // Clear both pendingSupply and pendingBorrow
    // Read from transient storage slots
    // Call dexV2.settle for each token
}
```

### Handler Example (borrow/payback)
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
    DexV2D4FuzzingActor actor_ = _pickActor(actorSeed_);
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

---

## MoneyMarket Invariant System

### Files
- `test/foundry/moneyMarket/MoneyMarketFuzzingActor.sol` – Minimal actor wrapper
- `test/foundry/moneyMarket/MoneyMarketInvariantHandler.sol` – Multi-actor handler
- `test/foundry/moneyMarket/MoneyMarketInvariantTest.t.sol` – Invariant test wiring

### Key Differences
- MoneyMarket implements callbacks internally; actor only needs to call `operate`
- Must `vm.etch` module bytecode to hardcoded addresses for delegatecall to work
- Uses `actionData` encoding patterns from unit tests

### Actor Pattern
```solidity
contract MoneyMarketFuzzingActor {
    FluidMoneyMarket public immutable moneyMarket;

    constructor(FluidMoneyMarket moneyMarket_, IERC20 usdc_, IERC20 usdt_, IERC20 dai_) {
        moneyMarket = moneyMarket_;
        usdc_.approve(address(moneyMarket_), type(uint256).max);
        usdt_.approve(address(moneyMarket_), type(uint256).max);
        dai_.approve(address(moneyMarket_), type(uint256).max);
    }

    function operate(uint256 nftId_, uint256 positionIndex_, bytes calldata actionData_)
        external payable returns (uint256, uint256)
    {
        return moneyMarket.operate{value: msg.value}(nftId_, positionIndex_, actionData_);
    }
}
```

### Handler Pattern (supply/borrow)
```solidity
function createOrSupplyEth(uint256 amount_, uint256 actorSeed_) external {
    amount_ = bound(amount_, 1e12, MAX_ETH_SUPPLY);
    MoneyMarketFuzzingActor actor_ = _pickActor(actorSeed_);

    uint256 nftId_ = _nftId[address(actor_)];
    uint256 pos_ = _supplyPos[address(actor_)][TOKEN_INDEX_ETH];

    if (nftId_ == 0) {
        // Create new NFT + position
        bytes memory actionData_ = abi.encode(
            uint256(1), // NORMAL_SUPPLY_POSITION_TYPE
            uint256(TOKEN_INDEX_ETH),
            uint256(amount_)
        );
        try actor_.operate{value: amount_}(0, 0, actionData_) returns (uint256 newNftId_, uint256 newPos_) {
            _nftId[address(actor_)] = newNftId_;
            _supplyPos[address(actor_)][TOKEN_INDEX_ETH] = newPos_;
            ghost_supplyEth += amount_;
            ghost_operationCount++;
        } catch {
            ghost_zeroOps++;
        }
    } else {
        // Add to existing position
        if (pos_ == 0) {
            ghost_zeroOps++;
            return;
        }
        bytes memory actionData_ = abi.encode(
            int256(uint256(amount_)), // positive = supply
            address(actor_)
        );
        try actor_.operate{value: amount_}(nftId_, pos_, actionData_) returns (uint256, uint256) {
            ghost_supplyEth += amount_;
            ghost_operationCount++;
        } catch {
            ghost_zeroOps++;
        }
    }
}

function createOrBorrowUsdc(uint256 amount_, uint256 actorSeed_) external {
    amount_ = bound(amount_, 1, MAX_USDC_BORROW);
    MoneyMarketFuzzingActor actor_ = _pickActor(actorSeed_);

    uint256 nftId_ = _nftId[address(actor_)];
    if (nftId_ == 0) {
        ghost_zeroOps++;
        return;
    }

    uint256 borrowPos_ = _borrowPos[address(actor_)][TOKEN_INDEX_USDC];
    if (borrowPos_ == 0) {
        // Create new borrow position
        bytes memory actionData_ = abi.encode(
            uint256(2), // NORMAL_BORROW_POSITION_TYPE
            uint256(TOKEN_INDEX_USDC),
            uint256(amount_),
            address(actor_)
        );
        try actor_.operate(nftId_, 0, actionData_) returns (uint256, uint256 newBorrowPos_) {
            _borrowPos[address(actor_)][TOKEN_INDEX_USDC] = newBorrowPos_;
            ghost_borrowUsdc += amount_;
            ghost_operationCount++;
        } catch {
            ghost_zeroOps++;
        }
    } else {
        // Add to existing borrow position
        bytes memory actionData_ = abi.encode(
            int256(uint256(amount_)), // positive = borrow
            address(actor_)
        );
        try actor_.operate(nftId_, borrowPos_, actionData_) returns (uint256, uint256) {
            ghost_borrowUsdc += amount_;
            ghost_operationCount++;
        } catch {
            ghost_zeroOps++;
        }
    }
}
```

### Test Wiring (vm.etch)
```solidity
function setUp() public virtual override {
    super.setUp();

    // Deploy modules
    moneyMarketAdminModule = new FluidMoneyMarketAdminModuleImplementation(address(liquidity), address(dexV2));
    moneyMarketOperateModule = new FluidMoneyMarketOperateModule(address(liquidity), address(dexV2));
    moneyMarketLiquidateModule = new FluidMoneyMarketLiquidateModule(address(liquidity), address(dexV2));
    moneyMarketCallbackModule = new FluidMoneyMarketCallbackImplementation(address(liquidity), address(dexV2));

    // Etch bytecode to hardcoded addresses (from variables.sol)
    vm.etch(ADMIN_MODULE_IMPLEMENTATION, address(moneyMarketAdminModule).code);
    vm.etch(OPERATE_MODULE_IMPLEMENTATION, address(moneyMarketOperateModule).code);
    vm.etch(LIQUIDATE_MODULE_IMPLEMENTATION, address(moneyMarketLiquidateModule).code);
    vm.etch(CALLBACK_MODULE_IMPLEMENTATION, address(moneyMarketCallbackModule).code);

    // Deploy proxy
    FluidMoneyMarket implementation = new FluidMoneyMarket(address(liquidity), address(dexV2));
    FluidMoneyMarketProxy proxy = new FluidMoneyMarketProxy(address(implementation), "");
    moneyMarket = FluidMoneyMarket(address(proxy));

    // Initialize via admin module through fallback
    vm.prank(admin);
    (bool success,) = address(moneyMarket).call(
        abi.encodeWithSelector(moneyMarketAdminModule.updateOracle.selector, address(oracle))
    );
    require(success, "oracle");

    // List tokens, set caps, seed liquidity, etc.
}
```

---

## Callback/Settle Walkthrough

### D3/D4 Full Flow
1. **Handler calls actor**: `actor.swapOut(params)`
2. **Actor starts operation**: `dexV2.startOperation(abi.encodeWithSelector(this._swapOutCallback.selector, params))`
3. **DexV2 activates context** and calls back: `actor.startOperationCallback(data)`
4. **startOperationCallback routes** to encoded method: `_swapOutCallback(params)`
5. **_swapOutCallback calls DexV2**: `dexV2.operate(DEX_TYPE, MODULE_ID, abi.encodeWithSelector(Module.swapOut.selector, params))`
6. **DexV2 updates state** and sets pending transfers
7. **Actor settles pending transfers**:
   - Read `PENDING_SUPPLY_SLOT` (and `PENDING_BORROW_SLOT` for D4)
   - Call `dexV2.settle(token, supplyAmount, borrowAmount, storeAmount, from, isCallback)`
8. **DexV2 finalizes**: `requireAllPendingTransfersCleared()`

### MoneyMarket Flow
1. **Handler calls actor**: `actor.operate(nftId, positionIndex, actionData)`
2. **Actor calls MoneyMarket**: `moneyMarket.operate{value: eth}(nftId, positionIndex, actionData)`
3. **MoneyMarket routes** via `_spell(OPERATE_MODULE_IMPLEMENTATION, msg.data)`
4. **Operate module processes** actionData and may call Liquidity/DexV2
5. **MoneyMarket handles callbacks internally** (liquidityCallback, dexCallback, startOperationCallback)

---

## Adding New Actions

### D3/D4
1. **Add to Actor**:
   ```solidity
   function newAction(NewParams memory p_) external {
       dexV2.startOperation(abi.encodeWithSelector(this._newActionCallback.selector, p_));
   }

   function _newActionCallback(NewParams memory p_) internal {
       dexV2.operate(DEX_TYPE, MODULE_ID, abi.encodeWithSelector(Module.newAction.selector, p_));
       _clearPendingTransfers(); // or specific settle logic
   }
   ```

2. **Add to Handler**:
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

3. **Add to Test**:
   ```solidity
   targetSelector(FuzzSelector({
       addr: address(handler),
       selectors: [
           // ... existing selectors
           D4InvariantHandler.newAction.selector
       ]
   }));
   ```

### MoneyMarket
1. **Find encoding in unit tests** (`test/foundry/moneyMarket/main.sol`)
2. **Add to Handler**:
   ```solidity
   function newAction(uint256 amount, uint256 actorSeed) external {
       amount = bound(amount, MIN, MAX);
       MoneyMarketFuzzingActor actor_ = _pickActor(actorSeed);

       bytes memory actionData_ = abi.encode(
           POSITION_TYPE, // from unit test
           TOKEN_INDEX,    // from unit test
           amount,         // from unit test
           address(actor_) // from unit test
       );

       try actor_.operate(nftId, positionIndex, actionData_) returns (uint256, uint256) {
           ghost_newActions++;
           ghost_operationCount++;
       } catch {
           ghost_zeroOps++;
       }
   }
   ```

---

## Writing New Invariants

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

### D3/D4 Examples
```solidity
function invariant_reservesWithinUint128() public view {
    (uint256 reserve0, uint256 reserve1) = _getReserves(dexKey);
    assertTrue(reserve0 < type(uint128).max, "reserve0 overflow");
    assertTrue(reserve1 < type(uint128).max, "reserve1 overflow");
}

function invariant_priceBounds() public view {
    uint160 sqrtPriceX96 = _getSqrtPriceX96(dexKey);
    uint160 minPrice = TickMath.getSqrtRatioAtTick(MIN_TICK);
    uint160 maxPrice = TickMath.getSqrtRatioAtTick(MAX_TICK);
    assertTrue(sqrtPriceX96 >= minPrice && sqrtPriceX96 <= maxPrice, "price out of bounds");
}
```

### MoneyMarket Examples
```solidity
function invariant_healthFactorPositive() public view {
    address[] memory actors = handler.getActors();
    for (uint i = 0; i < actors.length; i++) {
        uint256 nftId = handler._nftId(actors[i]);
        if (nftId != 0) {
            (uint256 hf,,,,) = moneyMarket.getHfInfo(nftId, false);
            assertTrue(hf >= 1e18, "HF < 1");
        }
    }
}

function invariant_positionCountWithinLimit() public view {
    // Check max positions per NFT
}
```

---

## File Reference

### D3
- **Actor**: `test/foundry/dexV2/d3/DexV2D3FuzzingActor.sol`
- **Handler**: `test/foundry/dexV2/d3/D3InvariantHandler.sol`
- **Test**: `test/foundry/dexV2/d3/D3InvariantTest.t.sol`
- **Reference Unit Test**: `test/foundry/dexV2/d3/d3Test.t.sol`

### D4
- **Actor**: `test/foundry/dexV2/d4/DexV2D4FuzzingActor.sol`
- **Handler**: `test/foundry/dexV2/d4/D4InvariantHandler.sol`
- **Test**: `test/foundry/dexV2/d4/D4InvariantTest.t.sol`
- **Reference Unit Test**: `test/foundry/dexV2/d4/d4Test.t.sol`

### MoneyMarket
- **Actor**: `test/foundry/moneyMarket/MoneyMarketFuzzingActor.sol`
- **Handler**: `test/foundry/moneyMarket/MoneyMarketInvariantHandler.sol`
- **Test**: `test/foundry/moneyMarket/MoneyMarketInvariantTest.t.sol`
- **Reference Unit Test**: `test/foundry/moneyMarket/main.sol`

### Shared
- **Base Setup**: `test/foundry/dexV2/baseSetup.t.sol`
- **Constants**: `contracts/protocols/moneyMarket/core/other/variables.sol`

---

## Running Tests

```bash
# D3 invariants
forge test --match-contract D3InvariantTest -vv

# D4 invariants
forge test --match-contract D4InvariantTest -vv

# MoneyMarket invariants
forge test --match-contract MoneyMarketInvariantTest -vv
```

---

## Tips & Best Practices

1. **Always use `bound()`** on fuzz inputs to keep reverts low
2. **Track ghost variables** for accounting invariants
3. **Use `try/catch`** to count failed operations vs real bugs
4. **Mirror unit test encodings exactly** (copy from reference tests)
5. **For D3/D4, always settle pending transfers** after `operate`
6. **For MoneyMarket, use `vm.etch`** to wire module bytecode
7. **Keep invariants fast** (avoid loops in invariants)
8. **Emit diagnostic events** for debugging failed runs

---

## Next Steps

- Add more sophisticated invariants (HF checks, accounting consistency)
- Extend MoneyMarket with liquidation actions
- Add cross-protocol invariants (D3/D4 ↔ MoneyMarket)
- Integrate with CI/CD for continuous fuzzing
