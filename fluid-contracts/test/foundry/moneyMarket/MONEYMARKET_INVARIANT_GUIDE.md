# MoneyMarket Invariant System Guide

> This section covers the MoneyMarket invariant testing framework.

## Files
- `MoneyMarketFuzzingActor.sol` – Minimal actor wrapper
- `MoneyMarketInvariantHandler.sol` – Multi-actor handler
- `MoneyMarketInvariantTest.t.sol` – Invariant test wiring
- Reference: `moneyMarket/main.sol` – Unit tests showing correct patterns

## Key Differences from D3/D4
- MoneyMarket implements callbacks internally; actor only needs to call `operate`
- Must `vm.etch` module bytecode to hardcoded addresses for delegatecall to work
- Uses `actionData` encoding patterns from unit tests
- No need to implement `dexCallback` or `startOperationCallback`

## Flow (MoneyMarket)

### Step-by-Step
1. **Handler calls actor**: `actor.operate(nftId, positionIndex, actionData)`
2. **Actor calls MoneyMarket**: `moneyMarket.operate{value: eth}(nftId, positionIndex, actionData)`
3. **MoneyMarket routes** via `_spell(OPERATE_MODULE_IMPLEMENTATION, msg.data)`
4. **Operate module processes** actionData and may call Liquidity/DexV2
5. **MoneyMarket handles callbacks internally** (liquidityCallback, dexCallback, startOperationCallback)

### Critical Setup Detail
MoneyMarket uses hardcoded module addresses (from `variables.sol`). In tests, we must etch bytecode:
```solidity
vm.etch(ADMIN_MODULE_IMPLEMENTATION, address(moneyMarketAdminModule).code);
vm.etch(OPERATE_MODULE_IMPLEMENTATION, address(moneyMarketOperateModule).code);
vm.etch(LIQUIDATE_MODULE_IMPLEMENTATION, address(moneyMarketLiquidateModule).code);
vm.etch(CALLBACK_MODULE_IMPLEMENTATION, address(moneyMarketCallbackModule).code);
```

### Key Code Patterns

#### Actor (MoneyMarketFuzzingActor.sol)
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

    receive() external payable {}
}
```

#### Handler (MoneyMarketInvariantHandler.sol)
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

function withdrawEth(uint256 amount_, bool withdrawAll_, uint256 actorSeed_) external {
    MoneyMarketFuzzingActor actor_ = _pickActor(actorSeed_);
    uint256 nftId_ = _nftId[address(actor_)];
    uint256 pos_ = _supplyPos[address(actor_)][TOKEN_INDEX_ETH];

    if (nftId_ == 0 || pos_ == 0) {
        ghost_zeroOps++;
        return;
    }

    int256 supplyAmount_;
    if (withdrawAll_) {
        supplyAmount_ = type(int256).min; // Special value for withdraw all
    } else {
        amount_ = bound(amount_, 1e12, MAX_ETH_SUPPLY);
        supplyAmount_ = -int256(uint256(amount_)); // Negative = withdraw
    }

    bytes memory actionData_ = abi.encode(supplyAmount_, address(actor_));
    try actor_.operate(nftId_, pos_, actionData_) returns (uint256, uint256) {
        if (!withdrawAll_) ghost_withdrawEth += amount_;
        ghost_operationCount++;
    } catch {
        ghost_zeroOps++;
    }
}
```

#### Test (MoneyMarketInvariantTest.t.sol)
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
    _listNativeToken();
    _listUSDC();
    
    handler = new MoneyMarketInvariantHandler(moneyMarket, USDC, USDT, DAI);
    targetContract(address(handler));
    
    bytes4[] memory selectors = new bytes4[](6);
    selectors[0] = MoneyMarketInvariantHandler.createOrSupplyEth.selector;
    selectors[1] = MoneyMarketInvariantHandler.withdrawEth.selector;
    selectors[2] = MoneyMarketInvariantHandler.createOrSupplyUsdc.selector;
    selectors[3] = MoneyMarketInvariantHandler.withdrawUsdc.selector;
    selectors[4] = MoneyMarketInvariantHandler.createOrBorrowUsdc.selector;
    selectors[5] = MoneyMarketInvariantHandler.paybackUsdc.selector;

    targetSelector(FuzzSelector({ addr: address(handler), selectors: selectors }));
}

function invariant_operationCountNonNegative() public {
    uint256 ops = handler.ghost_operationCount();
    assertTrue(ops >= 0, "ops");
    emit InvariantResult("Operation Count", true, "ok");
    emit GhostVariable("ops", ops);
}
```

## ActionData Encoding Patterns

### Create Normal Supply Position
```solidity
bytes memory actionData = abi.encode(
    uint256(1), // NORMAL_SUPPLY_POSITION_TYPE
    tokenIndex, // 1 = ETH, 2 = USDC, etc.
    supplyAmount
);
```

### Create Normal Borrow Position
```solidity
bytes memory actionData = abi.encode(
    uint256(2), // NORMAL_BORROW_POSITION_TYPE
    tokenIndex, // 1 = ETH, 2 = USDC, etc.
    borrowAmount,
    to // address to receive borrowed funds
);
```

### Modify Supply (Supply More)
```solidity
bytes memory actionData = abi.encode(
    int256(uint256(supplyAmount)), // Positive = supply
    to
);
```

### Modify Supply (Withdraw)
```solidity
bytes memory actionData = abi.encode(
    -int256(uint256(withdrawAmount)), // Negative = withdraw
    to
);
```

### Modify Supply (Withdraw All)
```solidity
bytes memory actionData = abi.encode(
    type(int256).min, // Special value for withdraw all
    to
);
```

### Modify Borrow (Borrow More)
```solidity
bytes memory actionData = abi.encode(
    int256(uint256(borrowAmount)), // Positive = borrow
    to
);
```

### Modify Borrow (Payback)
```solidity
bytes memory actionData = abi.encode(
    -int256(uint256(paybackAmount)), // Negative = payback
    to
);
```

### Modify Borrow (Payback All)
```solidity
bytes memory actionData = abi.encode(
    type(int256).min, // Special value for payback all
    to
);
```

## Adding New Actions (MoneyMarket)

### 1. Find Encoding in Unit Tests
Look in `test/foundry/moneyMarket/main.sol` for the exact `abi.encode` pattern.

### 2. Add to Handler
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

### 3. Add to Test
```solidity
bytes4[] memory selectors = new bytes4[](7);
// ... existing selectors
selectors[6] = MoneyMarketInvariantHandler.newAction.selector;
targetSelector(FuzzSelector({ addr: address(handler), selectors: selectors }));
```

## Writing New Invariants (MoneyMarket)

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
    address[] memory actors = handler.getActors();
    for (uint i = 0; i < actors.length; i++) {
        uint256 nftId = handler._nftId(actors[i]);
        if (nftId != 0) {
            uint256 positionsCount = _getNumberOfPositions(nftId);
            assertTrue(positionsCount <= 10, "Too many positions");
        }
    }
}

function invariant_accountingConsistency() public view {
    // Compare ghost totals vs actual protocol state
    // This would require reading MoneyMarket storage or using resolver
}
```

## Key Constants (from variables.sol)
- `ADMIN_MODULE_IMPLEMENTATION = 0xe8dc788818033232EF9772CB2e6622F1Ec8bc840`
- `CALLBACK_MODULE_IMPLEMENTATION = 0x796f2974e3C1af763252512dd6d521E9E984726C`
- `OPERATE_MODULE_IMPLEMENTATION = 0x3Cff5E7eBecb676c3Cb602D0ef2d46710b88854E`
- `LIQUIDATE_MODULE_IMPLEMENTATION = 0x27cc01A4676C73fe8b6d0933Ac991BfF1D77C4da`
- `NORMAL_SUPPLY_POSITION_TYPE = 1`
- `NORMAL_BORROW_POSITION_TYPE = 2`
- `D3_POSITION_TYPE = 3`
- `D4_POSITION_TYPE = 4`

## Running MoneyMarket Tests
```bash
forge test --match-contract MoneyMarketInvariantTest -vv
```

## Next Steps for MoneyMarket
- Add health factor invariants
- Add position count bounds
- Add liquidation actions
- Add accounting consistency checks
- Add cross-protocol invariants with D3/D4
