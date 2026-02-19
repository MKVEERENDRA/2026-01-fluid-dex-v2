# Fluid DEXv2 Complete Call Traces - ALL Conditional Paths

## Overview
This document shows ALL possible execution paths and conditional flows for every core function in Fluid DEXv2, including different NFT conditions, error paths, and parameter combinations.

---

## 1. OPERATE ENTRY POINT - ALL PATHS

### Path 1: nftId = 0 (Create New NFT + First Position)
```
User
└─ FluidMoneyMarket.operate(nftId=0, positionIndex=0, actionData)
    └─ delegatecall → OperateModule.operate()
        ├─ if (nftId_ == 0): // TRUE PATH
        │   ├─ IExternalCallForMint.mint() → Create new NFT
        │   │   ├─ Generate nftId = totalNFTs + 1
        │   │   ├─ if (nftId >= X32): revert MaxNftsReached
        │   │   ├─ Update totalNFTs in moneyMarketVariables
        │   │   ├─ Set nftConfig[nftId] = msg.sender + NO_EMODE
        │   │   └─ return nftId
        │   ├─ _createPosition(nftId, nftConfig, NO_EMODE, actionData)
        │   │   ├─ Decode actionData → positionType, params
        │   │   ├─ if (positionType == NORMAL_SUPPLY_POSITION_TYPE):
        │   │   │   └─ Create normal supply position
        │   │   ├─ if (positionType == NORMAL_BORROW_POSITION_TYPE):
        │   │   │   └─ Create normal borrow position
        │   │   ├─ if (positionType == D3_POSITION_TYPE):
        │   │   │   └─ Create D3 position → DEX_V2.startOperation()
        │   │   └─ if (positionType == D4_POSITION_TYPE):
        │   │       └─ Create D4 position → DEX_V2.startOperation()
        │   └─ return (newNftId, newPositionIndex)
        └─ emit LogOperate(nftId, positionIndex, msg.sender, actionData)
```

### Path 2: nftId > 0, positionIndex = 0 (Add Position to Existing NFT)
```
User
└─ FluidMoneyMarket.operate(nftId>0, positionIndex=0, actionData)
    └─ delegatecall → OperateModule.operate()
        ├─ if (nftId_ == 0): // FALSE PATH
        ├─ else:
        │   ├─ nftConfig = _nftConfigs[nftId]
        │   ├─ if (address(uint160(nftConfig)) != msg.sender): revert() // Not owner
        │   ├─ emode = (nftConfig >> BITS_NFT_CONFIGS_EMODE) & X12
        │   ├─ if (positionIndex_ == 0): // TRUE PATH
        │   │   └─ _createPosition(nftId, nftConfig, emode, actionData)
        │   │       ├─ Same logic as Path 1 for position creation
        │   │       └─ return newPositionIndex
        │   └─ return (nftId, newPositionIndex)
        └─ emit LogOperate()
```

### Path 3: nftId > 0, positionIndex > 0 (Modify Existing Position)
```
User
└─ FluidMoneyMarket.operate(nftId>0, positionIndex>0, actionData)
    └─ delegatecall → OperateModule.operate()
        ├─ if (nftId_ == 0): // FALSE
        ├─ else:
        │   ├─ nftConfig = _nftConfigs[nftId]
        │   ├─ if (address(uint160(nftConfig)) != msg.sender): revert() // Not owner
        │   ├─ emode = (nftConfig >> BITS_NFT_CONFIGS_EMODE) & X12
        │   ├─ if (positionIndex_ == 0): // FALSE
        │   ├─ else:
        │   │   ├─ if (positionIndex > numberOfPositions): revert() // Invalid position
        │   │   ├─ positionData = _positionData[nftId][positionIndex]
        │   │   ├─ positionType = (positionData >> BITS_POSITION_DATA_POSITION_TYPE) & X5
        │   │   ├─ if (positionType == NORMAL_SUPPLY_POSITION_TYPE):
        │   │   │   └─ _processNormalSupplyAction()
        │   │   ├─ if (positionType == NORMAL_BORROW_POSITION_TYPE):
        │   │   │   └─ _processNormalBorrowAction()
        │   │   ├─ if (positionType == D3_POSITION_TYPE):
        │   │   │   └─ DEX_V2.startOperation() → D3 flow
        │   │   ├─ if (positionType == D4_POSITION_TYPE):
        │   │   │   └─ DEX_V2.startOperation() → D4 flow
        │   │   └─ else: revert() // Invalid position type
        │   └─ return (nftId, positionIndex)
        └─ emit LogOperate()
```

---

## 2. DEPOSIT (D3) - ALL CONDITIONAL PATHS

### Path A: Successful Deposit (Normal Flow)
```
D3_USER_MODULE_IMPLEMENTATION.deposit(params)
├─ PL.lock(dexId) → if (alreadyLocked): revert AlreadyLocked
├─ _getDexVariables(dexType, dexId)
├─ if (dexVariables.sqrtPriceX96 == 0): revert DexNotInitialized
├─ if (params.amount0 > 0): _verifyAmountLimits(params.amount0)
├─ if (params.amount1 > 0): _verifyAmountLimits(params.amount1)
├─ _calculateVars() → Get exchange prices
├─ Convert amounts to raw adjusted
├─ if ((amount0RawAdjusted == 0 && amount0 > 0) || ...): revert AmountRoundsToZero
├─ if (amount0RawAdjusted > 0): _verifyAdjustedAmountLimits(amount0RawAdjusted)
├─ if (amount1RawAdjusted > 0): _verifyAdjustedAmountLimits(amount1RawAdjusted)
├─ _addLiquidity()
│   ├─ Calculate liquidity from amounts
│   ├─ Round down liquidity for protocol advantage
│   ├─ Get actual amounts for liquidity
│   ├─ Update tick data
│   │   ├─ if (tickLiquidityGross == 0): Initialize tick
│   │   ├─ Verify liquidity change limits
│   │   ├─ if (tickLiquidityGross > maxLiquidityPerTick): revert MaxLiquidityPerTickExceeded
│   │   └─ Update liquidityNet
│   └─ Update position data
├─ Convert raw amounts back to normal with rounding up
├─ Convert fees with rounding down
├─ if (amount0 < params.amount0Min || amount1 < params.amount1Min): revert AmountsLessThanMinimum
├─ PT.addPendingSupply(msg.sender, token0, int256(amount0) - int256(fee0))
├─ PT.addPendingSupply(msg.sender, token1, int256(amount1) - int256(fee1))
├─ emit LogDeposit()
└─ PL.unlock(dexId)
```

### Path B: Deposit Fails - Pool Not Initialized
```
D3_USER_MODULE_IMPLEMENTATION.deposit(params)
├─ PL.lock(dexId)
├─ _getDexVariables(dexType, dexId)
├─ if (dexVariables.sqrtPriceX96 == 0): // TRUE
│   └─ revert DexNotInitialized
└─ PL.unlock(dexId) // Cleanup
```

### Path C: Deposit Fails - Amount Rounds to Zero
```
D3_USER_MODULE_IMPLEMENTATION.deposit(params)
├─ PL.lock(dexId)
├─ _getDexVariables() // Success
├─ _calculateVars() // Success
├─ Convert amounts to raw adjusted
├─ if ((amount0RawAdjusted == 0 && amount0 > 0) || ...): // TRUE
│   └─ revert AmountRoundsToZero
└─ PL.unlock(dexId) // Cleanup
```

### Path D: Deposit Fails - Max Liquidity Per Tick Exceeded
```
D3_USER_MODULE_IMPLEMENTATION.deposit(params)
├─ ... (success in _addLiquidity)
├─ _addLiquidity()
│   ├─ Update tickLiquidityGross
│   ├─ if (tickLiquidityGross > maxLiquidityPerTick): // TRUE
│   │   └─ revert MaxLiquidityPerTickExceeded
└─ PL.unlock(dexId) // Cleanup
```

---

## 3. WITHDRAW (D3) - ALL CONDITIONAL PATHS

### Path A: Successful Withdraw (Normal Flow)
```
D3_USER_MODULE_IMPLEMENTATION.withdraw(params)
├─ PL.lock(dexId)
├─ if (dexVariables.sqrtPriceX96 == 0): revert DexNotInitialized
├─ _calculateVars() // Get exchange prices
├─ Convert amounts to raw adjusted
├─ _removeLiquidity()
│   ├─ Calculate liquidity from amounts
│   ├─ Update tick data
│   │   ├─ Update tickLiquidityGross
│   │   ├─ Update liquidityNet
│   │   ├─ if (tickLiquidityGross == 0): De-initialize tick
│   │   └─ Clear tick bitmap
│   └─ Update position data
├─ Convert raw amounts to normal with rounding down
├─ Convert fees with rounding down
├─ if (amount0 < params.amount0Min || amount1 < params.amount1Min): revert AmountsLessThanMinimum
├─ PT.addPendingSupply(msg.sender, token0, -int256(amount0 + fee0))
├─ PT.addPendingSupply(msg.sender, token1, -int256(amount1 + fee1))
├─ emit LogWithdraw()
└─ PL.unlock(dexId)
```

### Path B: Withdraw - Position Becomes Empty (Auto-Delete)
```
D3_USER_MODULE_IMPLEMENTATION.withdraw(params)
├─ ... (successful withdraw)
├─ MoneyMarket.startOperationCallback()
│   ├─ Decode return data
│   ├─ if (_isD3D4PositionEmpty(nftId, D3_POSITION_TYPE, dexKey, tickLower, tickUpper, positionSalt)): // TRUE
│   │   ├─ _handleD3PositionDeletion()
│   │   │   ├─ Delete position data
│   │   │   ├─ Update NFT position count
│   │   │   └─ Update collateral caps
│   │   └─ returnData = abi.encode(POSITION_DELETED, amount0, amount1)
│   └─ else: returnData = abi.encode(amount0, amount1)
└─ Continue normal flow
```

### Path C: Withdraw - No Amount Limits (Liquidation Safe Mode)
```
D3_USER_MODULE_IMPLEMENTATION.withdraw(params)
├─ PL.lock(dexId)
├─ // NOTE: No amount limit checks to prevent liquidation failures
├─ // if (params.amount0 > 0) _verifyAmountLimits(params.amount0); // COMMENTED OUT
├─ // if (params.amount1 > 0) _verifyAmountLimits(params.amount1); // COMMENTED OUT
├─ ... (continue with withdraw logic)
└─ PL.unlock(dexId)
```

---

## 4. BORROW (D4) - ALL CONDITIONAL PATHS

### Path A: Successful Borrow (Normal Flow)
```
D4_USER_MODULE_IMPLEMENTATION.borrow(params)
├─ _onlyWhitelistedUsers()
│   └─ if (_whitelistedUsers[dexType][msg.sender] == 0): revert UserNotWhitelisted
├─ PL.lock(dexId)
├─ if (dexVariables.sqrtPriceX96 == 0): revert DexNotInitialized
├─ if (params.amount0 > 0): _verifyAmountLimits(params.amount0)
├─ if (params.amount1 > 0): _verifyAmountLimits(params.amount1)
├─ _calculateVars() // Get borrow exchange prices
├─ Convert amounts to raw adjusted debt amounts
├─ if ((token0DebtRaw == 0 && amount0 > 0) || ...): revert AmountRoundsToZero
├─ Calculate geometric mean and price bounds
├─ _getReservesFromDebtAmounts() // Convert debt to reserves
├─ _verifyReserveAndDebtLimits() // Check bounds
├─ _addLiquidity() // Add liquidity using reserves (isSmartCollateral = false)
│   ├─ Round up liquidity for protocol advantage
│   └─ Same tick/position logic as D3
├─ _getDebtAmountsFromReserves() // Convert back to debt amounts
├─ Convert raw debt to normal with rounding down
├─ if (amount0 < params.amount0Min || amount1 < params.amount1Min): revert AmountsLessThanMinimum
├─ PT.addPendingBorrow(msg.sender, token0, int256(amount0)) // Track borrowed
├─ PT.addPendingSupply(msg.sender, token0, -int256(fee0)) // Track fee payment
├─ PT.addPendingBorrow(msg.sender, token1, int256(amount1)) // Track borrowed
├─ PT.addPendingSupply(msg.sender, token1, -int256(fee1)) // Track fee payment
├─ emit LogBorrow()
└─ PL.unlock(dexId)
```

### Path B: Borrow Fails - User Not Whitelisted
```
D4_USER_MODULE_IMPLEMENTATION.borrow(params)
├─ _onlyWhitelistedUsers()
│   └─ if (_whitelistedUsers[dexType][msg.sender] == 0): // TRUE
│       └─ revert UserNotWhitelisted
└─ Function ends here
```

---

## 5. PAYBACK (D4) - ALL CONDITIONAL PATHS

### Path A: Successful Payback (Normal Flow)
```
D4_USER_MODULE_IMPLEMENTATION.payback(params)
├─ _onlyWhitelistedUsers()
├─ PL.lock(dexId)
├─ if (dexVariables.sqrtPriceX96 == 0): revert DexNotInitialized
├─ // NOTE: No amount limit checks for liquidation safety
├─ _calculateVars() // Get borrow exchange prices
├─ Convert amounts to raw adjusted debt amounts
├─ Calculate geometric mean and price bounds
├─ _getReservesFromDebtAmounts() // Convert debt to reserves
├─ _removeLiquidity() // Remove liquidity using reserves
├─ _getDebtAmountsFromReserves() // Convert back to debt amounts
├─ Convert raw debt to normal with rounding UP (user pays more)
│   ├─ amount0 = (token0DebtRaw * token0DenominatorPrecision * token0BorrowExchangePrice * ROUNDING_FACTOR_PLUS_ONE) / (token0NumeratorPrecision * EXCHANGE_PRICES_PRECISION * ROUNDING_FACTOR)
│   └─ if (amount0 > 0): amount0 += 1
├─ if (amount0 < params.amount0Min || amount1 < params.amount1Min): revert AmountsLessThanMinimum
├─ PT.addPendingBorrow(msg.sender, token0, -int256(amount0)) // Track payback
├─ PT.addPendingSupply(msg.sender, token0, -int256(fee0)) // Track fee payment
├─ PT.addPendingBorrow(msg.sender, token1, -int256(amount1)) // Track payback
├─ PT.addPendingSupply(msg.sender, token1, -int256(fee1)) // Track fee payment
├─ emit LogPayback()
└─ PL.unlock(dexId)
```

### Path B: Payback - Position Becomes Empty (Auto-Delete)
```
D4_USER_MODULE_IMPLEMENTATION.payback(params)
├─ ... (successful payback)
├─ MoneyMarket.startOperationCallback()
│   ├─ Decode return data
│   ├─ if (_isD3D4PositionEmpty(nftId, D4_POSITION_TYPE, dexKey, tickLower, tickUpper, positionSalt)): // TRUE
│   │   ├─ _deletePosition(nftId, nftConfig, positionIndex)
│   │   │   ├─ Delete position data
│   │   │   ├─ Update NFT position count
│   │   │   └─ Update debt caps
│   │   └─ returnData = abi.encode(POSITION_DELETED, amount0, amount1)
│   └─ else: returnData = abi.encode(amount0, amount1)
└─ Continue normal flow
```

---

## 6. SWAP IN (D3) - ALL CONDITIONAL PATHS

### Path A: Successful Swap with Constant Fee
```
D3_SWAP_MODULE_IMPLEMENTATION.swapIn(params)
├─ PL.lock(dexId)
├─ if (dexVariables == 0): revert DexNotInitialized
├─ _verifyAmountLimits(params.amountIn)
├─ _calculateVars() // Get supply exchange prices
├─ Convert amountIn to raw adjusted using supply prices
├─ Round down amountInRaw for protocol advantage
├─ _swapIn()
│   ├─ Extract pool state from packed variables
│   ├─ feeVersion = (dexVariables2 >> BITS_FEE_VERSION) & X4
│   ├─ if (feeVersion == 0): // TRUE - Constant fee
│   │   ├─ constantLpFee = (dexVariables2 >> BITS_LP_FEE) & X16
│   │   └─ isConstantLpFee = true
│   ├─ if (fetchDynamicFeeFlag && controller != msg.sender):
│   │   ├─ controller.call{gas: 200000}(fetchDynamicFeeForSwapIn)
│   │   ├─ if (success && returnData.length == 64):
│   │   │   ├─ (fetchedDynamicFee, overrideDynamic) = abi.decode()
│   │   │   └─ if (fetchedDynamicFee > X16): overrideDynamic = false
│   │   └─ else: use default values
│   ├─ while (amountInRemainingRaw > 0):
│   │   ├─ Calculate target price for next tick
│   │   ├─ Compute input/output amounts for current tick
│   │   ├─ Update global fee growth
│   │   ├─ Update current price and tick if crossed
│   │   └─ Decrease amountInRemainingRaw
│   └─ Update final pool state
├─ Round down amountOutRaw for protocol advantage
├─ Convert raw amounts to normal using supply prices
├─ if (params.swap0To1):
│   ├─ PT.addPendingSupply(msg.sender, token0, int256(params.amountIn))
│   └─ PT.addPendingSupply(msg.sender, token1, -int256(amountOut))
├─ else:
│   ├─ PT.addPendingSupply(msg.sender, token1, int256(params.amountIn))
│   └─ PT.addPendingSupply(msg.sender, token0, -int256(amountOut))
├─ if (amountOut < params.amountOutMin): revert AmountOutLessThanMin
├─ emit LogSwapIn()
└─ PL.unlock(dexId)
```

### Path B: Successful Swap with Dynamic Fee
```
D3_SWAP_MODULE_IMPLEMENTATION.swapIn(params)
├─ ... (same as Path A until fee calculation)
├─ _swapIn()
│   ├─ feeVersion = 1 // TRUE
│   ├─ _calculateDynamicFeeVariables()
│   │   ├─ Calculate price impact
│   │   ├─ Determine dynamic fee based on utilization
│   │   └─ Return DynamicFeeVariables
│   ├─ if (priceImpactToFeeDivisionFactor == 0):
│   │   ├─ isConstantLpFee = true
│   │   └─ constantLpFee = minFee
│   └─ else: Use calculated dynamic fee
├─ ... (continue with swap logic)
└─ PL.unlock(dexId)
```

---

## 7. SWAP IN (D4) - ALL CONDITIONAL PATHS

### Path A: Successful Swap with Borrow Prices
```
D4_SWAP_MODULE_IMPLEMENTATION.swapIn(params)
├─ PL.lock(dexId)
├─ if (dexVariables == 0): revert DexNotInitialized
├─ _verifyAmountLimits(params.amountIn)
├─ _calculateVars() // Get BORROW exchange prices (key difference)
├─ Convert amountIn to raw adjusted using BORROW prices
├─ _swapIn() // Same core swap logic as D3
├─ Convert raw amounts to normal using BORROW prices
├─ if (params.swap0To1):
│   ├─ PT.addPendingBorrow(msg.sender, token0, -int256(params.amountIn)) // Payback
│   ├─ PT.addPendingBorrow(msg.sender, token1, int256(amountOut + fees)) // Borrow
│   └─ PT.addPendingSupply(msg.sender, token1, int256(fees)) // Fees to liquidity
├─ else:
│   ├─ PT.addPendingBorrow(msg.sender, token1, -int256(params.amountIn)) // Payback
│   ├─ PT.addPendingBorrow(msg.sender, token0, int256(amountOut + fees)) // Borrow
│   └─ PT.addPendingSupply(msg.sender, token0, int256(fees)) // Fees to liquidity
├─ if (amountOut < params.amountOutMin): revert AmountOutLessThanMin
├─ emit LogSwapIn()
└─ PL.unlock(dexId)
```

---

## 8. SWAP OUT (D3) - ALL CONDITIONAL PATHS

### Path A: Successful Swap Out - Binary Search
```
D3_SWAP_MODULE_IMPLEMENTATION.swapOut(params)
├─ PL.lock(dexId)
├─ if (dexVariables == 0): revert DexNotInitialized
├─ _verifyAmountLimits(params.amountOut)
├─ _calculateVars() // Get supply exchange prices
├─ Convert amountOut to raw adjusted using supply prices
├─ Round UP amountOutRaw for protocol advantage
├─ _swapOut()
│   ├─ Use binary search to find exact input amount
│   ├─ Calculate required input for exact output
│   ├─ Handle price impact and fees
│   └─ Return amountInRaw, fees
├─ Round UP amountInRaw for protocol advantage
├─ Convert raw amounts to normal using supply prices
├─ if (params.swap0To1):
│   ├─ PT.addPendingSupply(msg.sender, token0, int256(amountIn))
│   └─ PT.addPendingSupply(msg.sender, token1, -int256(params.amountOut))
├─ else:
│   ├─ PT.addPendingSupply(msg.sender, token1, int256(amountIn))
│   └─ PT.addPendingSupply(msg.sender, token0, -int256(params.amountOut))
├─ if (amountIn > params.amountInMax): revert AmountInMoreThanMax
├─ emit LogSwapOut()
└─ PL.unlock(dexId)
```

---

## 9. SWAP OUT (D4) - ALL CONDITIONAL PATHS

### Path A: Successful Swap Out with Borrow Prices
```
D4_SWAP_MODULE_IMPLEMENTATION.swapOut(params)
├─ PL.lock(dexId)
├─ _calculateVars() // Get BORROW exchange prices
├─ Convert amountOut to raw adjusted using BORROW prices
├─ _swapOut() // Same core logic as D3
├─ Convert raw amounts to normal using BORROW prices
├─ if (params.swap0To1):
│   ├─ PT.addPendingBorrow(msg.sender, token0, -int256(amountIn - fees)) // Net payback
│   ├─ PT.addPendingSupply(msg.sender, token0, int256(fees)) // Fees to liquidity
│   └─ PT.addPendingBorrow(msg.sender, token1, int256(params.amountOut)) // Borrow
├─ else:
│   ├─ PT.addPendingBorrow(msg.sender, token1, -int256(amountIn - fees)) // Net payback
│   ├─ PT.addPendingSupply(msg.sender, token1, int256(fees)) // Fees to liquidity
│   └─ PT.addPendingBorrow(msg.sender, token0, int256(params.amountOut)) // Borrow
├─ if (amountIn > params.amountInMax): revert AmountInMoreThanMax
├─ emit LogSwapOut()
└─ PL.unlock(dexId)
```

---

## 10. SETTLE - ALL CONDITIONAL PATHS

### Path A: Settle with Contract Balance Sufficient (Optimization)
```
DEX_V2.settle(token, supplyAmount, borrowAmount, storeAmount, to, isCallback)
├─ if (all amounts == 0): revert OperateAmountsZero
├─ Validate int128 bounds
├─ Handle special values:
│   ├─ if (supplyAmount == type(int128).max/min): supplyAmount = PT.getPendingSupply()
│   ├─ if (borrowAmount == type(int128).max/min): borrowAmount = PT.getPendingBorrow()
│   └─ if (storeAmount == type(int128).max/min): storeAmount = borrowAmount - supplyAmount
├─ if (to == address(0)): to = msg.sender
├─ if (token != NATIVE_TOKEN && msg.value > 0): revert MsgValueForNonNativeToken
├─ Calculate net amounts:
│   ├─ netSupplyAmount = supplyAmount + storeAmount
│   └─ netAmount = netSupplyAmount - borrowAmount
├─ tokenBalance = contract token balance
├─ if (netAmount > 0 && uint256(netAmount) < tokenBalance): // TRUE - Optimization path
│   ├─ if (netAmount <= 0): _updateSettledAmountsOnStorage() // Before transfer
│   ├─ if (token == NATIVE_TOKEN):
│   │   ├─ if (msg.value > uint256(netAmount)): refund excess
│   │   └─ if (msg.value < uint256(netAmount)): revert MsgValueMismatch
│   ├─ else if (isCallback):
│   │   ├─ IDexV2Callbacks(msg.sender).dexCallback()
│   │   └─ Verify balance increase
│   └─ else: SafeTransferFrom(msg.sender, address(this), uint256(netAmount))
│   ├─ if (borrowAmount != 0): _unaccountedBorrowAmount += borrowAmount
│   └─ if (netAmount > 0): _updateSettledAmountsOnStorage() // After transfer
├─ emit LogSettle()
└─ Return success
```

### Path B: Settle with Liquidity Layer Required
```
DEX_V2.settle(token, supplyAmount, borrowAmount, storeAmount, to, isCallback)
├─ ... (same initial validation)
├─ Calculate net amounts
├─ tokenBalance = contract token balance
├─ if (netAmount > 0 && uint256(netAmount) < tokenBalance): // FALSE
├─ else if (netAmount < 0 && uint256(-netAmount) < tokenBalance): // FALSE
├─ else: // Need liquidity layer
│   ├─ if (netAmount <= 0): _updateSettledAmountsOnStorage() // Before
│   ├─ success = _callLiquidityLayer(token, netSupplyAmount, borrowAmount, to, isCallback)
│   │   ├─ if (supplyAmount == borrowAmount): // TRUE - Skip transfers
│   │   │   └─ return true (success)
│   │   └─ else:
│   │       ├─ LIQUIDITY.operate()
│   │       │   ├─ if (isCallback): dexCallback()
│   │       │   └─ else: SafeTransferFrom()
│   │       └─ return success
│   ├─ if (!success): // Liquidity layer failed
│   │   ├─ if (netAmount > 0): Direct transfer from user
│   │   ├─ else if (netAmount < 0):
│   │   │   ├─ Store amount in contract for later withdrawal
│   │   │   ├─ _userStoredTokenAmount[to][token] += uint256(-netAmount)
│   │   │   └─ emit LogSettle(address(0), ...) // Special case
│   │   └─ else: // netAmount == 0: Just update accounting
│   └─ if (netAmount > 0): _updateSettledAmountsOnStorage() // After
├─ emit LogSettle()
└─ Return
```

### Path C: Settle Fails - Invalid Amounts
```
DEX_V2.settle(token, supplyAmount, borrowAmount, storeAmount, to, isCallback)
├─ if (all amounts == 0): // TRUE
│   └─ revert OperateAmountsZero
└─ Function ends
```

---

## 11. LIQUIDITY CALLBACK - ALL PATHS

### Path A: SETTLE Action with Callback
```
LIQUIDITY.liquidityCallback(token, amount, data)
├─ if (msg.sender != address(LIQUIDITY)): revert UnauthorizedLiquidityCallback
├─ Decode data: (dexIdentifier, actionIdentifier, ...)
├─ if (dexIdentifier != DEXV2_IDENTIFIER): revert InvalidDexIdentifier
├─ if (actionIdentifier == SETTLE_ACTION_IDENTIFIER): // TRUE
│   ├─ Decode: (..., amountToSend, isCallback, from)
│   ├─ if (amountToSend < amount): revert AmountToSendInsufficient
│   ├─ if (isCallback): IDexV2Callbacks(from).dexCallback(token, LIQUIDITY, amountToSend)
│   └─ else: SafeTransferFrom(from, LIQUIDITY, amountToSend)
├─ emit LogSettle()
└─ Return
```

### Path B: REBALANCE Action
```
LIQUIDITY.liquidityCallback(token, amount, data)
├─ ... (same validation)
├─ if (actionIdentifier == REBALANCE_ACTION_IDENTIFIER): // TRUE
│   ├─ if (token == NATIVE_TOKEN): revert NativeTokenRequiresMsgValue
│   └─ SafeTransfer(LIQUIDITY, amount)
├─ emit LogRebalance()
└─ Return
```

### Path C: Invalid Action Identifier
```
LIQUIDITY.liquidityCallback(token, amount, data)
├─ ... (same validation)
├─ if (actionIdentifier == SETTLE_ACTION_IDENTIFIER): // FALSE
├─ if (actionIdentifier == REBALANCE_ACTION_IDENTIFIER): // FALSE
├─ else: revert InvalidActionIdentifier
└─ Function ends
```

---

## Summary of Key Conditional Patterns

### 1. **NFT-Based Routing**
- `nftId=0`: Create new NFT + position
- `nftId>0, positionIndex=0`: Add position to existing NFT  
- `nftId>0, positionIndex>0`: Modify existing position

### 2. **Position Type Routing**
- `NORMAL_SUPPLY_POSITION_TYPE (1)`: Standard lending
- `NORMAL_BORROW_POSITION_TYPE (2)`: Standard borrowing
- `D3_POSITION_TYPE (3)`: Smart collateral liquidity
- `D4_POSITION_TYPE (4)`: Smart debt liquidity

### 3. **Error Handling Patterns**
- **Pool not initialized**: `sqrtPriceX96 == 0` → revert
- **Amount validation**: Zero amounts, limits, bounds checking
- **Liquidity limits**: Per-tick and total limits
- **Permission checks**: Whitelist for D4, ownership for NFTs

### 4. **Fee Calculation Variants**
- **Constant fee**: `feeVersion == 0`
- **Dynamic fee**: `feeVersion == 1` with price impact
- **Controller override**: Gas-limited external calls

### 5. **Settlement Optimization**
- **Contract balance sufficient**: Skip liquidity layer
- **Liquidity layer required**: Full LIQUIDITY.operate() call
- **Failure fallback**: Store amounts for later withdrawal

### 6. **Price Exchange Differences**
- **D3**: Uses `tokenSupplyExchangePrice`
- **D4**: Uses `tokenBorrowExchangePrice`
- **Rounding**: Always favors protocol

### 7. **Position Lifecycle**
- **Creation**: Initialize ticks, set liquidity
- **Modification**: Update liquidity nets, fees
- **Empty detection**: Auto-delete position and update caps