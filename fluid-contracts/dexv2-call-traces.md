# Fluid DEXv2 Core Function Call Traces

## Overview
This document provides detailed call traces for all core functions in Fluid DEXv2, including conditional logic and error handling paths. The DEXv2 supports two main types:
- **D3 (Smart Collateral)**: Users supply tokens to provide liquidity
- **D4 (Smart Debt)**: Users borrow tokens to provide liquidity

## Entry Point Pattern
All user operations follow this pattern:
```
User → FluidMoneyMarket.operate() → delegatecall → OperateModule.operate() → 
DEX_V2.startOperation() → callback → DEX_V2.operate() → delegatecall → Module Implementation
```

---

## 1. DEPOSIT (D3 Smart Collateral)

### Call Trace
```
User
└─ FluidMoneyMarket.operate(nftId=0, positionIndex=0, actionData)
    └─ delegatecall → OperateModule.operate()
        ├─ mint() → Create NFT
        ├─ _createPosition() → Store D3 position data
        │   ├─ Validate tokens, amounts, tick ranges
        │   └─ DEX_V2.startOperation(abi.encode(dexKey, s_))
        │       ├─ OC.activateOperation()
        │       ├─ MoneyMarket.startOperationCallback(data)
        │       │   ├─ Decode parameters
        │       │   └─ DEX_V2.operate(3, 2, depositParams) [D3_USER_MODULE]
        │       │       └─ delegatecall → D3_USER_MODULE_IMPLEMENTATION.deposit()
        │       │           ├─ PL.lock(dexId)
        │       │           ├─ _getDexVariables() → Pool state
        │       │           ├─ _verifyAmountLimits() → Check amount bounds
        │       │           ├─ _calculateVars() → Exchange prices
        │       │           ├─ Convert amounts to raw adjusted amounts
        │       │           │   └─ amount0RawAdjusted = (amount0 * EXCHANGE_PRICES_PRECISION * token0NumeratorPrecision) / (token0SupplyExchangePrice * token0DenominatorPrecision)
        │       │           ├─ _addLiquidity() → Core liquidity addition
        │       │           │   ├─ Calculate liquidity from amounts using LiquidityAmounts.getLiquidityForAmounts()
        │       │           │   ├─ Round down liquidity for protocol advantage
        │       │           │   ├─ Get actual token amounts for liquidity using LiquidityAmounts.getAmountsForLiquidity()
        │       │           │   ├─ Update tick data and liquidity nets
        │       │           │   ├─ Initialize new ticks if needed
        │       │           │   ├─ Update position liquidity
        │       │           │   └─ Collect fees from position
        │       │           ├─ Convert raw amounts back to normal amounts with rounding up
        │       │           ├─ Convert adjusted fees to normal fees with rounding down
        │       │           ├─ Verify minimum amounts
        │       │           ├─ PT.addPendingSupply() → Track owed tokens (amount - fees)
        │       │           └─ PL.unlock(dexId)
        │       ├─ _depositSettle() → Transfer tokens
        │       │   └─ LIQUIDITY.operate() → SafeTransferFrom
        │       └─ _updateFeeStoredWithNewFeeAccrued()
        ├─ PT.requireAllPendingTransfersCleared()
        └─ OC.deactivateOperation()
```

### Conditional Logic
```solidity
// Amount validation
if (params_.amount0 > 0) _verifyAmountLimits(params_.amount0);
if (params_.amount1 > 0) _verifyAmountLimits(params_.amount1);

// Zero amount checks
if ((v_.amount0RawAdjusted == 0 && params_.amount0 > 0) ||
    (v_.amount1RawAdjusted == 0 && params_.amount1 > 0) ||
    (v_.amount0RawAdjusted == 0 && v_.amount1RawAdjusted == 0)) {
    revert FluidDexV2D3D4Error(ErrorTypes.UserModule__AmountRoundsToZero);
}

// Minimum amount verification
if (v_.amount0 < params_.amount0Min || v_.amount1 < params_.amount1Min) {
    revert FluidDexV2D3D4Error(ErrorTypes.UserModule__AmountsLessThanMinimum);
}

// Pool initialization check
if (dexVariables_.sqrtPriceX96 == 0) {
    revert FluidDexV2D3D4Error(ErrorTypes.UserModule__DexNotInitialized);
}
```

---

## 2. WITHDRAW (D3 Smart Collateral)

### Call Trace
```
User
└─ FluidMoneyMarket.operate(nftId, positionIndex, actionData)
    └─ delegatecall → OperateModule.operate()
        └─ DEX_V2.startOperation(abi.encode(dexKey, s_))
            ├─ OC.activateOperation()
            ├─ MoneyMarket.startOperationCallback(data)
            │   └─ DEX_V2.operate(3, 2, withdrawParams) [D3_USER_MODULE]
            │       └─ delegatecall → D3_USER_MODULE_IMPLEMENTATION.withdraw()
            │           ├─ PL.lock(dexId)
            │           ├─ _getDexVariables() → Pool state
            │           ├─ _calculateVars() → Exchange prices
            │           ├─ Convert amounts to raw adjusted amounts
            │           ├─ _removeLiquidity() → Core liquidity removal
            │           │   ├─ Calculate liquidity from amounts
            │           │   ├─ Update tick data and liquidity nets
            │           │   ├─ Update position liquidity
            │           │   ├─ Collect fees from position
            │           │   └─ Handle tick initialization/de-initialization
            │           ├─ Convert raw amounts to normal amounts with rounding down
            │           ├─ Convert adjusted fees to normal fees with rounding down
            │           ├─ Verify minimum amounts
            │           ├─ PT.addPendingSupply() → Track negative supply (amount + fees)
            │           └─ PL.unlock(dexId)
            ├─ _withdrawSettle() → Transfer tokens to user
            └─ OC.deactivateOperation()
```

### Conditional Logic
```solidity
// Note: No amount limit checks in withdraw to prevent liquidation failures
// if (params_.amount0 > 0) _verifyAmountLimits(params_.amount0); // COMMENTED OUT

// Minimum amount verification still applies
if (v_.amount0 < params_.amount0Min || v_.amount1 < params_.amount1Min) {
    revert FluidDexV2D3D4Error(ErrorTypes.UserModule__AmountsLessThanMinimum);
}

// Pool initialization check
if (dexVariables_.sqrtPriceX96 == 0) {
    revert FluidDexV2D3D4Error(ErrorTypes.UserModule__DexNotInitialized);
}
```

---

## 3. BORROW (D4 Smart Debt)

### Call Trace
```
User
└─ FluidMoneyMarket.operate(nftId=0, positionIndex=0, actionData)
    └─ delegatecall → OperateModule.operate()
        ├─ mint() → Create NFT
        ├─ _createPosition() → Store D4 position data
        │   └─ DEX_V2.startOperation(abi.encode(dexKey, s_))
        │       ├─ OC.activateOperation()
        │       ├─ MoneyMarket.startOperationCallback(data)
        │       │   └─ DEX_V2.operate(4, 2, borrowParams) [D4_USER_MODULE]
        │       │       └─ delegatecall → D4_USER_MODULE_IMPLEMENTATION.borrow()
        │       │           ├─ PL.lock(dexId)
        │       │           ├─ _getDexVariables() → Pool state
        │       │           ├─ _verifyAmountLimits() → Check amount bounds
        │       │           ├─ _calculateVars() → Exchange prices
        │       │           ├─ Convert amounts to raw adjusted debt amounts
        │       │           │   └─ token0DebtAmountRawAdjusted = (amount0 * EXCHANGE_PRICES_PRECISION * token0NumeratorPrecision) / (token0BorrowExchangePrice * token0DenominatorPrecision)
        │       │           ├─ Calculate geometric mean and price bounds
        │       │           ├─ _getReservesFromDebtAmounts() → Convert debt to reserves
        │       │           ├─ _verifyReserveAndDebtLimits() → Check bounds
        │       │           ├─ _addLiquidity() → Add liquidity using reserve amounts
        │       │           │   └─ Same flow as D3 but with isSmartCollateral = false
        │       │           ├─ _getDebtAmountsFromReserves() → Convert back to debt amounts
        │       │           ├─ Convert raw debt amounts to normal amounts with rounding down
        │       │           ├─ Convert adjusted fees to normal fees with rounding down
        │       │           ├─ Verify minimum amounts
        │       │           ├─ PT.addPendingBorrow() → Track borrowed amounts
        │       │           ├─ PT.addPendingSupply() → Track fee payments (negative)
        │       │           └─ PL.unlock(dexId)
        │       ├─ _borrowSettle() → Transfer borrowed tokens to user
        │       └─ _updateFeeStoredWithNewFeeAccrued()
        ├─ PT.requireAllPendingTransfersCleared()
        └─ OC.deactivateOperation()
```

### Conditional Logic
```solidity
// Whitelist check for D4 operations
modifier _onlyWhitelistedUsers() {
    if (_whitelistedUsers[DEX_TYPE_WITH_VERSION / DEX_TYPE_DIVISOR][msg.sender] == 0) {
        revert FluidDexV2D3D4Error(ErrorTypes.UserModule__UserNotWhitelisted);
    }
}

// Amount validation
if (params_.amount0 > 0) _verifyAmountLimits(params_.amount0);
if (params_.amount1 > 0) _verifyAmountLimits(params_.amount1);

// Zero amount checks
if ((v_.token0DebtAmountRawAdjusted == 0 && params_.amount0 > 0) ||
    (v_.token1DebtAmountRawAdjusted == 0 && params_.amount1 > 0) ||
    (v_.token0DebtAmountRawAdjusted == 0 && v_.token1DebtAmountRawAdjusted == 0)) {
    revert FluidDexV2D3D4Error(ErrorTypes.UserModule__AmountRoundsToZero);
}

// Reserve and debt limit verification
_verifyReserveAndDebtLimits(v_.token0ReserveAmountRawAdjusted, v_.token0DebtAmountRawAdjusted);
_verifyReserveAndDebtLimits(v_.token1ReserveAmountRawAdjusted, v_.token1DebtAmountRawAdjusted);
```

---

## 4. PAYBACK (D4 Smart Debt)

### Call Trace
```
User
└─ FluidMoneyMarket.operate(nftId, positionIndex, actionData)
    └─ delegatecall → OperateModule.operate()
        └─ DEX_V2.startOperation(abi.encode(dexKey, s_))
            ├─ OC.activateOperation()
            ├─ MoneyMarket.startOperationCallback(data)
            │   └─ DEX_V2.operate(4, 2, paybackParams) [D4_USER_MODULE]
            │       └─ delegatecall → D4_USER_MODULE_IMPLEMENTATION.payback()
            │           ├─ PL.lock(dexId)
            │           ├─ _getDexVariables() → Pool state
            │           ├─ _calculateVars() → Exchange prices
            │           ├─ Convert amounts to raw adjusted debt amounts
            │           ├─ Calculate geometric mean and price bounds
            │           ├─ _getReservesFromDebtAmounts() → Convert debt to reserves
            │           ├─ _removeLiquidity() → Remove liquidity using reserve amounts
            │           │   └─ Same flow as D3 withdraw
            │           ├─ _getDebtAmountsFromReserves() → Convert back to debt amounts
            │           ├─ Convert raw debt amounts to normal amounts with rounding up
            │           ├─ Convert adjusted fees to normal fees with rounding down
            │           ├─ Verify minimum amounts
            │           ├─ PT.addPendingBorrow() → Track negative borrowed amounts
            │           ├─ PT.addPendingSupply() → Track fee payments (negative)
            │           └─ PL.unlock(dexId)
            ├─ _paybackSettle() → Transfer payback tokens from user
            └─ OC.deactivateOperation()
```

### Conditional Logic
```solidity
// Note: No amount limit checks in payback to prevent liquidation failures
// Note: No reserve/debt limit checks in payback to prevent liquidation failures

// Rounding up for payback amounts (user pays more)
v_.amount0 = (v_.token0DebtAmountRawAdjusted * c_.token0DenominatorPrecision * c_.token0BorrowExchangePrice * ROUNDING_FACTOR_PLUS_ONE) / 
    (c_.token0NumeratorPrecision * LC.EXCHANGE_PRICES_PRECISION * ROUNDING_FACTOR);
if (v_.amount0 > 0) {
    v_.amount0 += 1; // Protocol advantage
}

// Minimum amount verification still applies
if (v_.amount0 < params_.amount0Min || v_.amount1 < params_.amount1Min) {
    revert FluidDexV2D3D4Error(ErrorTypes.UserModule__AmountsLessThanMinimum);
}
```

---

## 5. SWAP IN (Exact Input)

### D3 Smart Collateral Swap In
```
User
└─ DEX_V2.startOperation(abi.encode(dexKey, s_))
    ├─ OC.activateOperation()
    ├─ DEX_V2.operate(3, 1, swapInParams) [D3_SWAP_MODULE]
    │   └─ delegatecall → D3_SWAP_MODULE_IMPLEMENTATION.swapIn()
    │       ├─ PL.lock(dexId)
    │       ├─ _getDexVariables() → Pool state
    │       ├─ _verifyAmountLimits() → Check amountIn bounds
    │       ├─ _calculateVars() → Supply exchange prices
    │       ├─ Convert amountIn to raw adjusted using supply prices
    │       ├─ Round down amountInRawAdjusted for protocol advantage
    │       ├─ _swapIn() → Core swap logic
    │       │   ├─ Extract current price, liquidity, fees from packed variables
    │       │   ├─ Calculate dynamic fees if feeVersion == 1
    │       │   ├─ Fetch dynamic fee from controller if enabled
    │       │   ├─ Determine LP fee (constant or dynamic)
    │       │   ├─ while (amountInRemainingRaw_ > 0):
    │       │   │   ├─ Calculate target price and liquidity for next tick
    │       │   │   ├─ Compute input/output amounts for current tick
    │       │   │   ├─ Update global fee growth
    │       │   │   ├─ Update current price and tick if crossed
    │       │   │   └─ Decrease amountInRemainingRaw_
    │       │   ├─ Update final pool state
    │       │   └─ Return amountOutRaw, protocolFeeRaw, lpFeeRaw
    │       ├─ Round down amountOutRawAdjusted for protocol advantage
    │       ├─ Convert raw amounts to normal amounts with rounding down
    │       ├─ Verify amountOutMin
    │       ├─ PT.addPendingSupply() → Track tokenIn (+amountIn)
    │       ├─ PT.addPendingSupply() → Track tokenOut (-amountOut)
    │       └─ PL.unlock(dexId)
    ├─ settle() → Transfer tokens
    └─ OC.deactivateOperation()
```

### D4 Smart Debt Swap In
```
User
└─ DEX_V2.startOperation(abi.encode(dexKey, s_))
    ├─ OC.activateOperation()
    ├─ DEX_V2.operate(4, 1, swapInParams) [D4_SWAP_MODULE]
    │   └─ delegatecall → D4_SWAP_MODULE_IMPLEMENTATION.swapIn()
    │       ├─ Same core swap logic as D3 but using borrow exchange prices
    │       ├─ Convert amountIn to raw adjusted using borrow prices
    │       ├─ _swapIn() → Same core swap logic
    │       ├─ Convert raw amounts to normal amounts using borrow prices
    │       ├─ PT.addPendingBorrow() → Track tokenIn (-amountIn) [payback]
    │       ├─ PT.addPendingBorrow() → Track tokenOut (+amountOut + fees) [borrow]
    │       ├─ PT.addPendingSupply() → Track fees supplied to liquidity
    │       └─ PL.unlock(dexId)
    ├─ settle() → Transfer tokens
    └─ OC.deactivateOperation()
```

### Conditional Logic
```solidity
// Pool initialization check
if (dexVariables_ == 0) {
    revert FluidDexV2D3D4Error(ErrorTypes.SwapModule__DexNotInitialized);
}

// Amount verification
if (amountOut_ < params_.amountOutMin) {
    revert FluidDexV2D3D4Error(ErrorTypes.SwapModule__AmountOutLessThanMin);
}

// Dynamic fee fetching with gas limit and safety checks
if (fetchDynamicFeeFlag && controller != msg.sender) {
    (bool success_, bytes memory returnData_) = controller.call{gas: 200000}(
        abi.encodeWithSelector(IController.fetchDynamicFeeForSwapIn.selector, params_)
    );
    if (success_ && returnData_.length == 64) {
        (fetchedDynamicFee_, overrideDynamicFee_) = abi.decode(returnData_, (uint256, bool));
        if (fetchedDynamicFee_ > X16) {
            overrideDynamicFee_ = false; // Safety check
        }
    }
}
```

---

## 6. SWAP OUT (Exact Output)

### D3 Smart Collateral Swap Out
```
User
└─ DEX_V2.startOperation(abi.encode(dexKey, s_))
    ├─ OC.activateOperation()
    ├─ DEX_V2.operate(3, 1, swapOutParams) [D3_SWAP_MODULE]
    │   └─ delegatecall → D3_SWAP_MODULE_IMPLEMENTATION.swapOut()
    │       ├─ PL.lock(dexId)
    │       ├─ _getDexVariables() → Pool state
    │       ├─ _verifyAmountLimits() → Check amountOut bounds
    │       ├─ _calculateVars() → Supply exchange prices
    │       ├─ Convert amountOut to raw adjusted using supply prices
    │       ├─ Round up amountOutRawAdjusted for protocol advantage
    │       ├─ _swapOut() → Core swap logic
    │       │   ├─ Similar to _swapIn but calculates required input for exact output
    │       │   ├─ Uses binary search to find exact input amount
    │       │   └─ Handles price impact and fees
    │       ├─ Round up amountInRawAdjusted for protocol advantage
    │       ├─ Convert raw amounts to normal amounts with rounding up
    │       ├─ Verify amountInMax
    │       ├─ PT.addPendingSupply() → Track tokenIn (+amountIn)
    │       ├─ PT.addPendingSupply() → Track tokenOut (-amountOut)
    │       └─ PL.unlock(dexId)
    ├─ settle() → Transfer tokens
    └─ OC.deactivateOperation()
```

### D4 Smart Debt Swap Out
```
User
└─ DEX_V2.startOperation(abi.encode(dexKey, s_))
    ├─ OC.activateOperation()
    ├─ DEX_V2.operate(4, 1, swapOutParams) [D4_SWAP_MODULE]
    │   └─ delegatecall → D4_SWAP_MODULE_IMPLEMENTATION.swapOut()
    │       ├─ Same core swap logic as D3 but using borrow exchange prices
    │       ├─ Convert amountOut to raw adjusted using borrow prices
    │       ├─ _swapOut() → Same core swap logic
    │       ├─ Convert raw amounts to normal amounts using borrow prices
    │       ├─ PT.addPendingBorrow() → Track tokenIn (-amountIn + fees) [net payback]
    │       ├─ PT.addPendingSupply() → Track fees supplied to liquidity
    │       ├─ PT.addPendingBorrow() → Track tokenOut (+amountOut) [borrow]
    │       └─ PL.unlock(dexId)
    ├─ settle() → Transfer tokens
    └─ OC.deactivateOperation()
```

### Conditional Logic
```solidity
// Amount verification
if (amountIn_ > params_.amountInMax) {
    revert FluidDexV2D3D4Error(ErrorTypes.SwapModule__AmountInMoreThanMax);
}

// Rounding strategy differences
// D3: Round up input amounts (user pays more)
// D4: Round up input amounts but handle fees differently
```

---

## 7. SETTLE

### Call Trace
```
User
└─ DEX_V2.startOperation(abi.encode(dexKey, s_))
    ├─ OC.activateOperation()
    ├─ settle(token, supplyAmount, borrowAmount, storeAmount, to, isCallback)
    │   ├─ Validate amounts are not all zero
    │   ├─ Validate int128 bounds
    │   ├─ Handle special values (type(int128).max/min)
    │   │   ├─ if supplyAmount == type(int128).max/min → get pending supply
    │   │   ├─ if borrowAmount == type(int128).max/min → get pending borrow
    │   │   └─ if storeAmount == type(int128).max/min → use borrowAmount - supplyAmount
    │   ├─ Set default recipient (msg.sender if to_ == address(0))
    │   ├─ Validate native token handling
    │   ├─ Calculate net amounts
    │   │   ├─ netSupplyAmount = supplyAmount + storeAmount
    │   │   └─ netAmount = netSupplyAmount - borrowAmount
    │   ├─ Conditional flow based on netAmount and contract balance
    │   │   ├─ if netAmount > 0 && uint256(netAmount) < tokenBalance:
    │   │   │   ├─ Skip liquidity layer (optimization)
    │   │   │   ├─ Handle native token msg.value
    │   │   │   ├─ Transfer from user (callback or transferFrom)
    │   │   │   └─ Update borrow accounting
    │   │   ├─ if netAmount < 0 && uint256(-netAmount) < tokenBalance:
    │   │   │   ├─ Skip liquidity layer (optimization)
    │   │   │   ├─ Update borrow accounting first
    │   │   │   └─ Transfer to user
    │   │   └─ else:
    │   │       ├─ _callLiquidityLayer() → Full liquidity interaction
    │   │       │   ├─ if supplyAmount == borrowAmount → skip transfers
    │   │       │   ├─ LIQUIDITY.operate() → Transfer tokens
    │   │       │   └─ Handle callback vs transferFrom
    │   │       └─ Fallback handling if liquidity layer fails
    │   ├─ Update settled amounts on storage
    │   └─ Emit LogSettle
    ├─ PT.requireAllPendingTransfersCleared()
    └─ OC.deactivateOperation()
```

### Conditional Logic
```solidity
// Zero amount check
if ((supplyAmount_) == 0 && (borrowAmount_ == 0) && (storeAmount_ == 0)) {
    revert FluidDexV2Error(ErrorTypes.DexV2Main__OperateAmountsZero);
}

// Bounds checking
if (supplyAmount_ < type(int128).min || supplyAmount_ > type(int128).max ||
    borrowAmount_ < type(int128).min || borrowAmount_ > type(int128).max ||
    storeAmount_ < type(int128).min || storeAmount_ > type(int128).max) {
    revert FluidDexV2Error(ErrorTypes.DexV2Main__OperateAmountOutOfBounds);
}

// Native token validation
if (token_ != NATIVE_TOKEN && msg.value > 0) {
    revert FluidDexV2Error(ErrorTypes.DexV2Main__MsgValueForNonNativeToken);
}

// Reentrancy protection: Update accounting before/after transfers based on flow
if (netAmount_ <= 0) _updateSettledAmountsOnStorage(token_, supplyAmount_, borrowAmount_, storeAmount_);
// ... transfer logic ...
if (netAmount_ > 0) _updateSettledAmountsOnStorage(token_, supplyAmount_, borrowAmount_, storeAmount_);
```

---

## 8. LIQUIDITY CALLBACK

### Call Trace
```
LIQUIDITY Contract
└─ DEX_V2.liquidityCallback(token, amount, data)
    ├─ Verify caller is LIQUIDITY contract
    ├─ Decode data (dexIdentifier, actionIdentifier, ...)
    ├─ Validate dexIdentifier == DEXV2_IDENTIFIER
    ├─ if actionIdentifier == SETTLE_ACTION_IDENTIFIER:
    │   ├─ Extract amountToSend, isCallback, from
    │   ├─ Validate amountToSend >= amount
    │   ├─ if isCallback: IDexV2Callbacks(from).dexCallback()
    │   └─ else: SafeTransferFrom(from, LIQUIDITY, amountToSend)
    ├─ if actionIdentifier == REBALANCE_ACTION_IDENTIFIER:
    │   ├─ Reject native tokens (impossible case)
    │   └─ SafeTransfer(address(LIQUIDITY), amount)
    └─ else: revert InvalidActionIdentifier
```

---

## Key Design Patterns

### 1. **Operation Wrapping**
All operations must be wrapped in `startOperation()` which:
- Activates operation context
- Ensures atomic execution
- Clears pending transfers
- Deactivates operation context

### 2. **Delegatecall Architecture**
- Main contract routes to implementation modules via delegatecall
- Preserves storage context while enabling upgradability
- Module IDs: 1=swap, 2=user, 3=controller

### 3. **Price Adjustments**
- **D3**: Uses supply exchange prices (tokenSupplyExchangePrice)
- **D4**: Uses borrow exchange prices (tokenBorrowExchangePrice)
- Raw adjusted amounts ensure protocol advantage through rounding

### 4. **Pending Transfers System**
- Tracks supply/borrow amounts per user/token
- Settled atomically at operation end
- Supports partial clearing via special values

### 5. **Liquidity Layer Optimization**
- Skips LIQUIDITY contract when contract has sufficient balance
- Falls back to LIQUIDITY layer for large operations
- Handles both callback and transferFrom patterns

### 6. **Fee Handling**
- Protocol fees and LP fees calculated separately
- Fees always favor protocol through rounding
- Different treatment for D3 (supply) vs D4 (borrow) operations

### 7. **Safety Mechanisms**
- Amount limit checks (except in withdraw/payback for liquidations)
- Tick range validation
- Liquidity per tick limits
- Gas-limited controller calls
- Reentrancy protection via operation context
