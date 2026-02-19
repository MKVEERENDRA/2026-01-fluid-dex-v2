# Fluid Protocol - Complete Detailed User Flow Sequence Diagrams

## Overview

This document provides comprehensive sequence diagrams showing exactly how users interact with the Fluid Protocol, including all internal functions, delegate calls, and the complete call chain from user action to final state changes.

---

## 1. LIQUIDITY PROVIDER FLOW - D3 Position Creation (Smart Collateral)

```mermaid
sequenceDiagram
    participant User
    participant MoneyMarket as FluidMoneyMarket
    participant OperateModule as OperateModule (delegatecall)
    participant DexV2 as FluidDexV2
    participant D3UserModule as D3UserModule (delegatecall)
    participant Liquidity as FluidLiquidity
    participant Token0 as Token0 Contract
    participant Token1 as Token1 Contract
    participant OC as OperationControl Library
    participant PT as PendingTransfers Library

    User->>MoneyMarket: operate(nftId=0, positionIndex=0, actionData)
    Note over User,MoneyMarket: actionData: {positionType: 3, token0Index: X, token1Index: Y, tickLower: -887220, tickUpper: 887220, amount0: 1000e18, amount1: 2000e6}
    
    MoneyMarket->>MoneyMarket: _handleMsgDetails()
    Note over MoneyMarket: Sets _msgSender = msg.sender, _msgValue = msg.value
    
    MoneyMarket->>OperateModule: delegatecall operate(nftId, positionIndex, actionData)
    
    OperateModule->>OperateModule: _validateOperateParams()
    OperateModule->>OperateModule: mint() 
    Note over OperateModule: Creates new NFT for user, returns nftId
    
    OperateModule->>OperateModule: _createPosition(nftId, actionData)
    Note over OperateModule: Adds D3 position to NFT config
    
    OperateModule->>DexV2: startOperation(callbackData)
    Note over OperateModule,DexV2: callbackData contains DexKey and StartOperationParams
    
    DexV2->>OC: activateOperation()
    Note over DexV2,OC: Sets operation active flag, reverts if already active
    
    DexV2->>MoneyMarket: startOperationCallback(data)
    
    MoneyMarket->>MoneyMarket: delegatecall CALLBACK_MODULE_IMPLEMENTATION
    Note over MoneyMarket: Routes to CallbackModule via delegatecall
    
    MoneyMarket->>DexV2: operate(3, 2, userData)
    Note over MoneyMarket,DexV2: dexType=3 (D3), implementationId=2 (UserModule)
    
    DexV2->>D3UserModule: delegatecall operate(userData)
    
    D3UserModule->>D3UserModule: _deposit(token0Index, token1Index, amount0, amount1, tickLower, tickUpper)
    Note over D3UserModule: Adds liquidity to tick range
    
    D3UserModule->>PT: addPendingSupply(user, token0, amount0)
    D3UserModule->>PT: addPendingSupply(user, token1, amount1)
    Note over D3UserModule,PT: Records pending token transfers
    
    MoneyMarket->>DexV2: settle(token0, amount0, 0, 0, address(0), false)
    
    DexV2->>DexV2: _callLiquidityLayer(token0, amount0, 0)
    
    DexV2->>Liquidity: operate(token0, amount0, 0, address(0), address(0), callbackData)
    
    Liquidity->>MoneyMarket: liquidityCallback(token0, amount0, data)
    Note over Liquidity,MoneyMarket: Callback to transfer tokens from user
    
    MoneyMarket->>Token0: safeTransferFrom(user, LIQUIDITY, amount0)
    Token0-->>Liquidity: Transfer tokens
    
    MoneyMarket->>DexV2: settle(token1, amount1, 0, 0, address(0), false)
    
    DexV2->>DexV2: _callLiquidityLayer(token1, amount1, 0)
    
    DexV2->>Liquidity: operate(token1, amount1, 0, address(0), address(0), callbackData)
    
    Liquidity->>MoneyMarket: liquidityCallback(token1, amount1, data)
    
    MoneyMarket->>Token1: safeTransferFrom(user, LIQUIDITY, amount1)
    Token1-->>Liquidity: Transfer tokens
    
    DexV2->>PT: setPendingSupply(user, token0, 0)
    DexV2->>PT: setPendingSupply(user, token1, 0)
    Note over DexV2,PT: Clear pending transfers
    
    DexV2->>PT: requireAllPendingTransfersCleared()
    Note over DexV2,PT: Validates all pending transfers are cleared
    
    DexV2->>OC: deactivateOperation()
    Note over DexV2,OC: Clears operation active flag
    
    OperateModule->>OperateModule: _checkHf(nftId, IS_OPERATE)
    Note over OperateModule: Validates health factor > 1.0
    
    OperateModule-->>MoneyMarket: return (nftId, positionIndex)
    MoneyMarket-->>User: return (nftId, positionIndex)
    
    Note over User,PT: User now has D3 position with both tokens as collateral in concentrated liquidity range
```

---

## 2. TRADER/SWAPPER FLOW - Token Exchange via D3/D4 Pools

```mermaid
sequenceDiagram
    participant User as Trader
    participant DexV2 as FluidDexV2
    participant D3SwapModule as D3SwapModule (delegatecall)
    participant Liquidity as FluidLiquidity
    participant TokenIn as Input Token
    participant TokenOut as Output Token
    participant OC as OperationControl Library
    participant PT as PendingTransfers Library

    User->>DexV2: startOperation(swapCallbackData)
    Note over User,DexV2: swapCallbackData: {dexId: poolId, zeroForOne: true, amountSpecified: 1000e18, sqrtPriceLimitX96: 0, to: userAddress}
    
    DexV2->>OC: activateOperation()
    Note over DexV2,OC: Sets operation active flag
    
    DexV2->>User: startOperationCallback(data)
    Note over DexV2,User: User must implement this callback
    
    User->>DexV2: operate(3, 1, swapData)
    Note over User,DexV2: dexType=3 (D3), implementationId=1 (SwapModule)
    
    DexV2->>D3SwapModule: delegatecall operate(swapData)
    
    D3SwapModule->>D3SwapModule: _swap(dexId, zeroForOne, amountSpecified, sqrtPriceLimitX96)
    Note over D3SwapModule: Executes concentrated liquidity swap
    
    D3SwapModule->>D3SwapModule: _updateTicks(tickLower, tickUpper, liquidityDelta)
    Note over D3SwapModule: Updates tick liquidity after swap
    
    D3SwapModule->>D3SwapModule: _collectFees(feeAmount0, feeAmount1)
    Note over D3SwapModule: Distributes swap fees to liquidity providers
    
    D3SwapModule->>PT: addPendingSupply(user, tokenIn, -amountIn)
    D3SwapModule->>PT: addPendingBorrow(user, tokenOut, amountOut)
    Note over D3SwapModule,PT: Records pending token transfers
    
    User->>DexV2: settle(tokenIn, -amountIn, 0, 0, address(0), true)
    Note over User,DexV2: isCallback=true uses dexCallback for transfers
    
    DexV2->>User: dexCallback(tokenIn, LIQUIDITY, amountIn)
    Note over DexV2,User: Callback to transfer input tokens
    
    User->>TokenIn: safeTransferFrom(user, LIQUIDITY, amountIn)
    TokenIn-->>Liquidity: Transfer input tokens
    
    User->>DexV2: settle(tokenOut, 0, amountOut, 0, userAddress, false)
    
    DexV2->>DexV2: _callLiquidityLayer(tokenOut, 0, amountOut)
    
    DexV2->>Liquidity: operate(tokenOut, 0, amountOut, userAddress, userAddress, callbackData)
    
    Liquidity->>TokenOut: safeTransfer(userAddress, amountOut)
    TokenOut-->>User: Transfer output tokens
    
    DexV2->>PT: setPendingSupply(user, tokenIn, 0)
    DexV2->>PT: setPendingBorrow(user, tokenOut, 0)
    Note over DexV2,PT: Clear pending transfers
    
    DexV2->>PT: requireAllPendingTransfersCleared()
    
    DexV2->>OC: deactivateOperation()
    
    DexV2-->>User: return swapResult
    
    Note over User,PT: Swap completed: TokenIn → TokenOut with fees paid to LPs
```

---

## 3. SUPPLIER FLOW - Normal Supply Position Creation

```mermaid
sequenceDiagram
    participant User as Supplier
    participant MoneyMarket as FluidMoneyMarket
    participant OperateModule as OperateModule (delegatecall)
    participant Liquidity as FluidLiquidity
    participant Token as Supply Token
    participant Oracle as Price Oracle

    User->>MoneyMarket: operate(nftId=0, positionIndex=0, actionData)
    Note over User,MoneyMarket: actionData: {positionType: 1, tokenIndex: X, amount: 1000e18, controller: 0x0}
    
    MoneyMarket->>MoneyMarket: _handleMsgDetails()
    
    MoneyMarket->>OperateModule: delegatecall operate(nftId, positionIndex, actionData)
    
    OperateModule->>OperateModule: _validateOperateParams()
    OperateModule->>OperateModule: mint()
    Note over OperateModule: Creates new NFT, returns nftId
    
    OperateModule->>OperateModule: _createPosition(nftId, actionData)
    Note over OperateModule: Adds supply position to NFT
    
    OperateModule->>OperateModule: _processSupply(tokenIndex, amount)
    
    OperateModule->>Liquidity: operate(token, amount, 0, address(0), address(0), callbackData)
    Note over OperateModule,Liquidity: Supply tokens to Liquidity layer
    
    Liquidity->>MoneyMarket: liquidityCallback(token, amount, data)
    
    MoneyMarket->>Token: safeTransferFrom(user, LIQUIDITY, amount)
    Token-->>Liquidity: Transfer supply tokens
    
    Liquidity->>Liquidity: _updateSupplyExchangePrice()
    Liquidity->>Liquidity: _updateUserSupplyData(user, token, amount)
    Note over Liquidity: Updates user's supply balance and exchange rates
    
    OperateModule->>OperateModule: _updatePositionData(nftId, positionIndex, newSupplyAmount)
    
    OperateModule->>Oracle: getPrice(token)
    Oracle-->>OperateModule: return tokenPrice
    
    OperateModule->>OperateModule: _checkHf(nftId, IS_OPERATE)
    Note over OperateModule: Health factor check (should be > 1.0)
    
    OperateModule-->>MoneyMarket: return (nftId, positionIndex)
    MoneyMarket-->>User: return (nftId, positionIndex)
    
    Note over User,Oracle: User now has supply position earning interest from borrowers
```

---

## 4. BORROWER FLOW - Normal Borrow Position Creation

```mermaid
sequenceDiagram
    participant User as Borrower
    participant MoneyMarket as FluidMoneyMarket
    participant OperateModule as OperateModule (delegatecall)
    participant Liquidity as FluidLiquidity
    participant CollateralToken as Collateral Token
    participant DebtToken as Debt Token
    participant Oracle as Price Oracle

    User->>MoneyMarket: operate(nftId=existingNftId, positionIndex=0, actionData)
    Note over User,MoneyMarket: actionData: {positionType: 2, tokenIndex: Y, amount: 500e6, controller: 0x0}
    Note over User,MoneyMarket: Requires existing NFT with collateral
    
    MoneyMarket->>MoneyMarket: _handleMsgDetails()
    
    MoneyMarket->>OperateModule: delegatecall operate(nftId, positionIndex, actionData)
    
    OperateModule->>OperateModule: _validateOperateParams()
    OperateModule->>OperateModule: _validateNftOwnership(nftId, user)
    
    OperateModule->>OperateModule: _createPosition(nftId, actionData)
    Note over OperateModule: Adds borrow position to existing NFT
    
    OperateModule->>OperateModule: _processBorrow(tokenIndex, amount)
    
    OperateModule->>Liquidity: operate(debtToken, 0, amount, user, user, callbackData)
    Note over OperateModule,Liquidity: Borrow tokens from Liquidity layer
    
    Liquidity->>Liquidity: _updateBorrowExchangePrice()
    Liquidity->>Liquidity: _updateUserBorrowData(user, debtToken, amount)
    Note over Liquidity: Updates user's borrow balance and exchange rates
    
    Liquidity->>DebtToken: safeTransfer(user, amount)
    DebtToken-->>User: Transfer borrowed tokens
    
    OperateModule->>OperateModule: _updatePositionData(nftId, positionIndex, newBorrowAmount)
    
    OperateModule->>Oracle: getPrice(collateralToken)
    Oracle-->>OperateModule: return collateralPrice
    
    OperateModule->>Oracle: getPrice(debtToken)
    Oracle-->>OperateModule: return debtPrice
    
    OperateModule->>OperateModule: _checkHf(nftId, IS_OPERATE)
    Note over OperateModule: Health Factor = (collateralValue * collateralFactor) / debtValue
    Note over OperateModule: Must be > 1.0 to allow borrow
    
    alt Health Factor > 1.0
        OperateModule-->>MoneyMarket: return (nftId, positionIndex)
        MoneyMarket-->>User: return (nftId, positionIndex)
        Note over User,Oracle: Borrow successful, user pays interest on debt
    else Health Factor <= 1.0
        OperateModule->>OperateModule: revert("Insufficient collateral")
        Note over OperateModule: Transaction reverts, no tokens transferred
    end
```

---

## 5. LIQUIDATOR FLOW - Position Liquidation

```mermaid
sequenceDiagram
    participant Liquidator
    participant MoneyMarket as FluidMoneyMarket
    participant LiquidateModule as LiquidateModule (delegatecall)
    participant Liquidity as FluidLiquidity
    participant CollateralToken as Collateral Token
    participant DebtToken as Debt Token
    participant Oracle as Price Oracle

    Liquidator->>MoneyMarket: liquidate(liquidateParams)
    Note over Liquidator,MoneyMarket: liquidateParams: {nftId: targetNftId, positionIndex: X, paybackAmount: 250e6, to: liquidator}
    
    MoneyMarket->>MoneyMarket: _handleMsgDetails()
    
    MoneyMarket->>LiquidateModule: delegatecall liquidate(liquidateParams)
    
    LiquidateModule->>LiquidateModule: _validateLiquidateParams()
    LiquidateModule->>LiquidateModule: _getPositionData(nftId, positionIndex)
    
    LiquidateModule->>Oracle: getPrice(collateralToken)
    Oracle-->>LiquidateModule: return collateralPrice
    
    LiquidateModule->>Oracle: getPrice(debtToken)
    Oracle-->>LiquidateModule: return debtPrice
    
    LiquidateModule->>LiquidateModule: _checkHf(nftId, IS_LIQUIDATE)
    Note over LiquidateModule: Health Factor must be < 1.0 to allow liquidation
    
    alt Health Factor < 1.0
        LiquidateModule->>LiquidateModule: _calculateLiquidationAmounts(paybackAmount, collateralPrice, debtPrice)
        Note over LiquidateModule: Calculate collateral to seize + liquidation penalty
        
        LiquidateModule->>Liquidity: operate(debtToken, paybackAmount, 0, address(0), address(0), callbackData)
        Note over LiquidateModule,Liquidity: Payback portion of debt
        
        Liquidity->>MoneyMarket: liquidityCallback(debtToken, paybackAmount, data)
        
        MoneyMarket->>DebtToken: safeTransferFrom(liquidator, LIQUIDITY, paybackAmount)
        DebtToken-->>Liquidity: Transfer payback tokens
        
        LiquidateModule->>Liquidity: operate(collateralToken, 0, seizeAmount, liquidator, liquidator, callbackData)
        Note over LiquidateModule,Liquidity: Seize collateral + penalty
        
        Liquidity->>CollateralToken: safeTransfer(liquidator, seizeAmount)
        CollateralToken-->>Liquidator: Transfer seized collateral
        
        LiquidateModule->>LiquidateModule: _updatePositionData(nftId, positionIndex, newDebtAmount, newCollateralAmount)
        
        LiquidateModule->>LiquidateModule: _checkHf(nftId, IS_LIQUIDATE)
        Note over LiquidateModule: Position health factor must improve after liquidation
        
        LiquidateModule-->>MoneyMarket: return liquidationResult
        MoneyMarket-->>Liquidator: return liquidationResult
        
        Note over Liquidator,Oracle: Liquidation successful, liquidator profits from penalty
    else Health Factor >= 1.0
        LiquidateModule->>LiquidateModule: revert("Position is healthy")
        Note over LiquidateModule: Cannot liquidate healthy positions
    end
```

---

## 6. EFFICIENCY MODE CHANGE FLOW

```mermaid
sequenceDiagram
    participant User
    participant MoneyMarket as FluidMoneyMarket
    participant Oracle as Price Oracle

    User->>MoneyMarket: changeEmode(nftId, newEmode)
    Note over User,MoneyMarket: Switch to different efficiency mode for higher leverage
    
    MoneyMarket->>MoneyMarket: _handleMsgDetails()
    
    MoneyMarket->>MoneyMarket: _validateNftOwnership(nftId, user)
    
    MoneyMarket->>MoneyMarket: _getCurrentEmode(nftId)
    
    MoneyMarket->>MoneyMarket: _validateEmodeChange(currentEmode, newEmode)
    Note over MoneyMarket: Check if new emode is valid and different
    
    MoneyMarket->>MoneyMarket: _getAllPositions(nftId)
    
    loop For each position
        MoneyMarket->>MoneyMarket: _validatePositionInEmode(position, newEmode)
        Note over MoneyMarket: Check if position tokens are allowed in new emode
    end
    
    MoneyMarket->>MoneyMarket: _updateNftEmode(nftId, newEmode)
    
    MoneyMarket->>Oracle: getPrice(collateralToken)
    Oracle-->>MoneyMarket: return collateralPrice
    
    MoneyMarket->>Oracle: getPrice(debtToken)
    Oracle-->>MoneyMarket: return debtPrice
    
    MoneyMarket->>MoneyMarket: _checkHf(nftId, IS_EMODE_CHANGE)
    Note over MoneyMarket: Health factor with new emode parameters
    Note over MoneyMarket: New emode may have different collateral factors
    
    alt Health Factor > 1.0
        MoneyMarket-->>User: return success
        Note over User,Oracle: Emode changed, potentially higher leverage available
    else Health Factor <= 1.0
        MoneyMarket->>MoneyMarket: revert("Health factor too low for new emode")
        Note over MoneyMarket: Revert emode change, keep original
    end
```

---

## 7. LENDING PROTOCOL (fToken) FLOW

```mermaid
sequenceDiagram
    participant User
    participant fToken as fToken Contract
    participant Liquidity as FluidLiquidity
    participant UnderlyingToken as Underlying Token
    participant RewardsContract as Rewards Contract

    User->>fToken: deposit(assets, receiver)
    Note over User,fToken: Deposit tokens to earn yield
    
    fToken->>fToken: _checkReentrancy()
    
    fToken->>fToken: _getLiquidityExchangePrice()
    Note over fToken: Get current exchange rate from Liquidity layer
    
    fToken->>fToken: convertToShares(assets)
    Note over fToken: Calculate fToken shares to mint
    
    fToken->>UnderlyingToken: safeTransferFrom(user, address(this), assets)
    UnderlyingToken-->>fToken: Transfer underlying tokens
    
    fToken->>Liquidity: operate(underlyingToken, assets, 0, address(0), address(0), callbackData)
    Note over fToken,Liquidity: Supply tokens to Liquidity layer
    
    Liquidity->>fToken: liquidityCallback(underlyingToken, assets, data)
    
    fToken->>UnderlyingToken: safeTransfer(LIQUIDITY, assets)
    UnderlyingToken-->>Liquidity: Transfer to Liquidity layer
    
    fToken->>fToken: _mint(receiver, shares)
    Note over fToken: Mint fToken shares to receiver
    
    fToken->>RewardsContract: updateRewards(receiver, shares)
    Note over fToken,RewardsContract: Update lending rewards for user
    
    fToken-->>User: return shares
    
    Note over User,RewardsContract: User earns yield from borrowers + potential rewards

    User->>fToken: withdraw(assets, receiver, owner)
    Note over User,fToken: Withdraw underlying tokens
    
    fToken->>fToken: _checkReentrancy()
    
    fToken->>fToken: convertToShares(assets)
    Note over fToken: Calculate shares to burn
    
    fToken->>fToken: _getLiquidityWithdrawable()
    Note over fToken: Check withdrawal limit at Liquidity layer
    
    alt assets <= withdrawalLimit
        fToken->>Liquidity: operate(underlyingToken, -assets, 0, receiver, receiver, callbackData)
        Note over fToken,Liquidity: Withdraw from Liquidity layer
        
        Liquidity->>UnderlyingToken: safeTransfer(receiver, assets)
        UnderlyingToken-->>User: Transfer withdrawn tokens
        
        fToken->>fToken: _burn(owner, shares)
        Note over fToken: Burn fToken shares
        
        fToken->>RewardsContract: updateRewards(owner, -shares)
        
        fToken-->>User: return assets
    else assets > withdrawalLimit
        fToken->>fToken: revert("Withdrawal limit exceeded")
        Note over fToken: Cannot withdraw more than available
    end
```

---

## 8. VAULT PROTOCOL (VaultT1) FLOW

```mermaid
sequenceDiagram
    participant User
    participant VaultT1 as FluidVaultT1
    participant Liquidity as FluidLiquidity
    participant CollateralToken as Collateral Token
    participant DebtToken as Debt Token
    participant Oracle as Price Oracle
    participant VaultFactory as Vault Factory

    User->>VaultT1: operate(nftId=0, newCol=1000e18, newDebt=500e6, to=user)
    Note over User,VaultT1: Supply collateral and borrow debt in single transaction
    
    VaultT1->>VaultT1: _checkReentrancy()
    
    VaultT1->>VaultT1: _validateOperateAmounts(newCol, newDebt)
    Note over VaultT1: Check amounts are not too small
    
    alt nftId == 0
        VaultT1->>VaultFactory: mint(user)
        VaultFactory-->>VaultT1: return newNftId
        Note over VaultT1,VaultFactory: Create new NFT position
    else nftId > 0
        VaultT1->>VaultT1: _validateNftOwnership(nftId, user)
    end
    
    alt newCol > 0 (Supply Collateral)
        VaultT1->>CollateralToken: safeTransferFrom(user, address(this), newCol)
        CollateralToken-->>VaultT1: Transfer collateral
        
        VaultT1->>Liquidity: operate(collateralToken, newCol, 0, address(0), address(0), callbackData)
        
        Liquidity->>VaultT1: liquidityCallback(collateralToken, newCol, data)
        
        VaultT1->>CollateralToken: safeTransfer(LIQUIDITY, newCol)
        CollateralToken-->>Liquidity: Transfer to Liquidity layer
    end
    
    alt newDebt > 0 (Borrow Debt)
        VaultT1->>Liquidity: operate(debtToken, 0, newDebt, user, user, callbackData)
        
        Liquidity->>DebtToken: safeTransfer(user, newDebt)
        DebtToken-->>User: Transfer borrowed tokens
    end
    
    VaultT1->>VaultT1: _updateVaultVariables(nftId, newCol, newDebt)
    
    VaultT1->>Oracle: getPrice(collateralToken)
    Oracle-->>VaultT1: return collateralPrice
    
    VaultT1->>Oracle: getPrice(debtToken)
    Oracle-->>VaultT1: return debtPrice
    
    VaultT1->>VaultT1: _checkHf(nftId)
    Note over VaultT1: Health Factor = (collateralValue * collateralFactor) / debtValue
    
    alt Health Factor > 1.0
        VaultT1-->>User: return (nftId, finalCol, finalDebt)
        Note over User,Oracle: Position created/updated successfully
    else Health Factor <= 1.0
        VaultT1->>VaultT1: revert("Insufficient collateral")
        Note over VaultT1: Transaction reverts, no state changes
    end
```

---

## Key Internal Functions and Libraries

### Operation Control Library (OC)
- `activateOperation()` - Sets transient storage flag, prevents reentrancy
- `deactivateOperation()` - Clears operation flag
- `isOperationActive()` - Checks if operation is currently active

### Pending Transfers Library (PT)
- `setPendingSupply/Borrow(user, token, amount)` - Records pending transfers
- `addPendingSupply/Borrow(user, token, amount)` - Adds to existing pending
- `getPendingSupply/Borrow(user, token)` - Retrieves pending amounts
- `requireAllPendingTransfersCleared()` - Validates all transfers completed

### BigMath Libraries
- `bigMathMinified.sol` - Compress/decompress numbers for storage efficiency
- `bigMathVault.sol` - Vault-specific mathematical operations
- `bigMathUnsafe.sol` - Optimized unsafe math operations

### Safety Libraries
- `safeTransfer.sol` - Safe ERC20 token transfers
- `reentrancyLock.sol` - Reentrancy protection mechanisms
- `liquidityCalcs.sol` - Liquidity layer calculations

---

## Summary

These sequence diagrams show the complete user interaction flows in the Fluid Protocol, including:

1. **Entry Points**: All user-facing functions and their parameters
2. **Internal Routing**: How calls are routed through proxy patterns and delegatecalls
3. **State Changes**: Exactly what storage is updated and when
4. **Token Transfers**: Complete flow of token movements between contracts
5. **Validation Logic**: Health factor checks, ownership validation, parameter validation
6. **Error Conditions**: When transactions revert and why
7. **Library Usage**: How internal libraries are used for calculations and safety

Each flow demonstrates the atomic nature of operations, the callback patterns used for complex multi-step transactions, and the comprehensive validation that ensures protocol safety and user fund security.

---

## 9. D4 POSITION CREATION FLOW (Smart Debt - Both Tokens as Debt)

```mermaid
sequenceDiagram
    participant User
    participant MoneyMarket as FluidMoneyMarket
    participant OperateModule as OperateModule (delegatecall)
    participant DexV2 as FluidDexV2
    participant D4UserModule as D4UserModule (delegatecall)
    participant Liquidity as FluidLiquidity
    participant Token0 as Token0 Contract
    participant Token1 as Token1 Contract
    participant OC as OperationControl Library
    participant PT as PendingTransfers Library

    User->>MoneyMarket: operate(nftId=existingNftId, positionIndex=0, actionData)
    Note over User,MoneyMarket: actionData: {positionType: 4, token0Index: X, token1Index: Y, tickLower: -60, tickUpper: 60, amount0: -500e18, amount1: -1000e6, controller: 0x123...}
    Note over User,MoneyMarket: Negative amounts = borrow both tokens
    
    MoneyMarket->>MoneyMarket: _handleMsgDetails()
    
    MoneyMarket->>OperateModule: delegatecall operate(nftId, positionIndex, actionData)
    
    OperateModule->>OperateModule: _validateOperateParams()
    OperateModule->>OperateModule: _validateNftOwnership(nftId, user)
    OperateModule->>OperateModule: _validateController(controller, user)
    Note over OperateModule: D4 positions may require controller authorization
    
    OperateModule->>OperateModule: _createPosition(nftId, actionData)
    Note over OperateModule: Adds D4 position to existing NFT
    
    OperateModule->>DexV2: startOperation(callbackData)
    
    DexV2->>OC: activateOperation()
    
    DexV2->>MoneyMarket: startOperationCallback(data)
    
    MoneyMarket->>MoneyMarket: delegatecall CALLBACK_MODULE_IMPLEMENTATION
    
    MoneyMarket->>DexV2: operate(4, 2, userData)
    Note over MoneyMarket,DexV2: dexType=4 (D4), implementationId=2 (UserModule)
    
    DexV2->>D4UserModule: delegatecall operate(userData)
    
    D4UserModule->>D4UserModule: _borrow(token0Index, token1Index, amount0, amount1, tickLower, tickUpper)
    Note over D4UserModule: Creates debt position in tick range
    
    D4UserModule->>PT: addPendingBorrow(user, token0, amount0)
    D4UserModule->>PT: addPendingBorrow(user, token1, amount1)
    Note over D4UserModule,PT: Records pending token borrows
    
    MoneyMarket->>DexV2: settle(token0, 0, amount0, 0, user, false)
    Note over MoneyMarket,DexV2: Borrow token0 to user
    
    DexV2->>DexV2: _callLiquidityLayer(token0, 0, amount0)
    
    DexV2->>Liquidity: operate(token0, 0, amount0, user, user, callbackData)
    
    Liquidity->>Token0: safeTransfer(user, amount0)
    Token0-->>User: Transfer borrowed token0
    
    MoneyMarket->>DexV2: settle(token1, 0, amount1, 0, user, false)
    
    DexV2->>DexV2: _callLiquidityLayer(token1, 0, amount1)
    
    DexV2->>Liquidity: operate(token1, 0, amount1, user, user, callbackData)
    
    Liquidity->>Token1: safeTransfer(user, amount1)
    Token1-->>User: Transfer borrowed token1
    
    DexV2->>PT: setPendingBorrow(user, token0, 0)
    DexV2->>PT: setPendingBorrow(user, token1, 0)
    
    DexV2->>PT: requireAllPendingTransfersCleared()
    
    DexV2->>OC: deactivateOperation()
    
    OperateModule->>OperateModule: _checkHf(nftId, IS_OPERATE)
    Note over OperateModule: Health factor must account for both token debts
    
    OperateModule-->>MoneyMarket: return (nftId, positionIndex)
    MoneyMarket-->>User: return (nftId, positionIndex)
    
    Note over User,PT: User now has D4 position with both tokens as debt, pays interest on both
```

---

## 10. MULTI-HOP SWAP FLOW (Complex Trading Route)

```mermaid
sequenceDiagram
    participant User as Trader
    participant DexV2 as FluidDexV2
    participant D3SwapModule as D3SwapModule (delegatecall)
    participant D4SwapModule as D4SwapModule (delegatecall)
    participant Liquidity as FluidLiquidity
    participant TokenA as Token A
    participant TokenB as Token B
    participant TokenC as Token C
    participant OC as OperationControl Library
    participant PT as PendingTransfers Library

    User->>DexV2: startOperation(multiHopSwapData)
    Note over User,DexV2: multiHopSwapData: Route TokenA → TokenB → TokenC
    
    DexV2->>OC: activateOperation()
    
    DexV2->>User: startOperationCallback(data)
    
    User->>DexV2: operate(3, 1, swap1Data)
    Note over User,DexV2: First hop: TokenA → TokenB via D3 pool
    
    DexV2->>D3SwapModule: delegatecall operate(swap1Data)
    
    D3SwapModule->>D3SwapModule: _swap(poolAB, zeroForOne=true, amountA, sqrtPriceLimit)
    Note over D3SwapModule: Execute swap in D3 pool A-B
    
    D3SwapModule->>PT: addPendingSupply(user, tokenA, -amountA)
    D3SwapModule->>PT: addPendingBorrow(user, tokenB, amountB)
    
    User->>DexV2: operate(4, 1, swap2Data)
    Note over User,DexV2: Second hop: TokenB → TokenC via D4 pool
    
    DexV2->>D4SwapModule: delegatecall operate(swap2Data)
    
    D4SwapModule->>D4SwapModule: _swap(poolBC, zeroForOne=false, amountB, sqrtPriceLimit)
    Note over D4SwapModule: Execute swap in D4 pool B-C
    
    D4SwapModule->>PT: addPendingSupply(user, tokenB, -amountB)
    D4SwapModule->>PT: addPendingBorrow(user, tokenC, amountC)
    
    Note over User,PT: Net pending: Supply -amountA, Borrow amountC
    
    User->>DexV2: settle(tokenA, -amountA, 0, 0, address(0), true)
    Note over User,DexV2: Transfer input TokenA
    
    DexV2->>User: dexCallback(tokenA, LIQUIDITY, amountA)
    
    User->>TokenA: safeTransferFrom(user, LIQUIDITY, amountA)
    TokenA-->>Liquidity: Transfer input tokens
    
    User->>DexV2: settle(tokenB, 0, 0, intermediateAmount, address(0), false)
    Note over User,DexV2: Handle intermediate TokenB (net zero)
    
    User->>DexV2: settle(tokenC, 0, amountC, 0, user, false)
    Note over User,DexV2: Transfer output TokenC to user
    
    DexV2->>DexV2: _callLiquidityLayer(tokenC, 0, amountC)
    
    DexV2->>Liquidity: operate(tokenC, 0, amountC, user, user, callbackData)
    
    Liquidity->>TokenC: safeTransfer(user, amountC)
    TokenC-->>User: Transfer final output tokens
    
    DexV2->>PT: requireAllPendingTransfersCleared()
    Note over DexV2,PT: Validates all intermediate transfers balanced
    
    DexV2->>OC: deactivateOperation()
    
    DexV2-->>User: return swapResult
    
    Note over User,PT: Multi-hop swap completed: TokenA → TokenB → TokenC with optimal routing
```

---

## 11. POSITION MODIFICATION FLOW (Add/Remove Liquidity)

```mermaid
sequenceDiagram
    participant User
    participant MoneyMarket as FluidMoneyMarket
    participant OperateModule as OperateModule (delegatecall)
    participant DexV2 as FluidDexV2
    participant D3UserModule as D3UserModule (delegatecall)
    participant Liquidity as FluidLiquidity
    participant Token0 as Token0 Contract
    participant Token1 as Token1 Contract

    User->>MoneyMarket: operate(nftId=existingNftId, positionIndex=existingIndex, actionData)
    Note over User,MoneyMarket: actionData: {action: "ADD_LIQUIDITY", amount0: 500e18, amount1: 1000e6}
    
    MoneyMarket->>MoneyMarket: _handleMsgDetails()
    
    MoneyMarket->>OperateModule: delegatecall operate(nftId, positionIndex, actionData)
    
    OperateModule->>OperateModule: _validateOperateParams()
    OperateModule->>OperateModule: _validateNftOwnership(nftId, user)
    OperateModule->>OperateModule: _validatePositionExists(nftId, positionIndex)
    
    OperateModule->>OperateModule: _processAction(nftId, positionIndex, actionData)
    Note over OperateModule: Modify existing D3 position
    
    OperateModule->>DexV2: startOperation(callbackData)
    
    DexV2->>MoneyMarket: startOperationCallback(data)
    
    MoneyMarket->>DexV2: operate(3, 2, modifyData)
    
    DexV2->>D3UserModule: delegatecall operate(modifyData)
    
    D3UserModule->>D3UserModule: _addLiquidity(positionId, amount0, amount1)
    Note over D3UserModule: Add liquidity to existing tick range
    
    D3UserModule->>D3UserModule: _updatePositionLiquidity(positionId, liquidityDelta)
    
    MoneyMarket->>DexV2: settle(token0, amount0, 0, 0, address(0), false)
    MoneyMarket->>DexV2: settle(token1, amount1, 0, 0, address(0), false)
    
    Note over User,Token1: Additional liquidity added to existing position

    User->>MoneyMarket: operate(nftId=existingNftId, positionIndex=existingIndex, actionData)
    Note over User,MoneyMarket: actionData: {action: "REMOVE_LIQUIDITY", liquidityAmount: 50000}
    
    MoneyMarket->>OperateModule: delegatecall operate(nftId, positionIndex, actionData)
    
    OperateModule->>DexV2: startOperation(callbackData)
    
    DexV2->>MoneyMarket: startOperationCallback(data)
    
    MoneyMarket->>DexV2: operate(3, 2, modifyData)
    
    DexV2->>D3UserModule: delegatecall operate(modifyData)
    
    D3UserModule->>D3UserModule: _removeLiquidity(positionId, liquidityAmount)
    Note over D3UserModule: Remove liquidity from tick range
    
    D3UserModule->>D3UserModule: _collectFees(positionId)
    Note over D3UserModule: Collect accumulated fees
    
    MoneyMarket->>DexV2: settle(token0, 0, withdrawAmount0, 0, user, false)
    MoneyMarket->>DexV2: settle(token1, 0, withdrawAmount1, 0, user, false)
    
    Note over User,Token1: Liquidity and fees withdrawn to user
```

---

## 12. LIQUIDATION OF D3/D4 POSITIONS

```mermaid
sequenceDiagram
    participant Liquidator
    participant MoneyMarket as FluidMoneyMarket
    participant LiquidateModule as LiquidateModule (delegatecall)
    participant DexV2 as FluidDexV2
    participant D3UserModule as D3UserModule (delegatecall)
    participant Liquidity as FluidLiquidity
    participant Oracle as Price Oracle

    Liquidator->>MoneyMarket: liquidate(liquidateParams)
    Note over Liquidator,MoneyMarket: liquidateParams: {nftId: targetNftId, positionIndex: D3Index, liquidationType: "D3_POSITION"}
    
    MoneyMarket->>LiquidateModule: delegatecall liquidate(liquidateParams)
    
    LiquidateModule->>LiquidateModule: _validateLiquidateParams()
    LiquidateModule->>LiquidateModule: _getD3PositionData(nftId, positionIndex)
    
    LiquidateModule->>Oracle: getPrice(token0)
    LiquidateModule->>Oracle: getPrice(token1)
    Oracle-->>LiquidateModule: return token prices
    
    LiquidateModule->>LiquidateModule: _checkHf(nftId, IS_LIQUIDATE)
    Note over LiquidateModule: Health factor < 1.0 required for liquidation
    
    alt Health Factor < 1.0
        LiquidateModule->>LiquidateModule: _calculateD3LiquidationAmounts()
        Note over LiquidateModule: Calculate portion of D3 position to liquidate
        
        LiquidateModule->>DexV2: startOperation(liquidationCallbackData)
        
        DexV2->>MoneyMarket: startOperationCallback(data)
        
        MoneyMarket->>DexV2: operate(3, 2, liquidateData)
        
        DexV2->>D3UserModule: delegatecall operate(liquidateData)
        
        D3UserModule->>D3UserModule: _removeLiquidity(positionId, liquidationAmount)
        Note over D3UserModule: Force remove liquidity from unhealthy position
        
        D3UserModule->>D3UserModule: _collectFees(positionId)
        
        MoneyMarket->>DexV2: settle(token0, 0, seizedAmount0, 0, liquidator, false)
        MoneyMarket->>DexV2: settle(token1, 0, seizedAmount1, 0, liquidator, false)
        
        Note over Liquidator,Oracle: Liquidator receives seized tokens + penalty
        
        LiquidateModule->>LiquidateModule: _updatePositionData(nftId, positionIndex, newLiquidityAmount)
        
        LiquidateModule->>LiquidateModule: _checkHf(nftId, IS_LIQUIDATE)
        Note over LiquidateModule: Position health must improve
        
        LiquidateModule-->>MoneyMarket: return liquidationResult
        MoneyMarket-->>Liquidator: return liquidationResult
    else Health Factor >= 1.0
        LiquidateModule->>LiquidateModule: revert("Position is healthy")
    end
```

---

## 13. ADMIN OPERATIONS FLOW

```mermaid
sequenceDiagram
    participant Admin
    participant MoneyMarket as FluidMoneyMarket
    participant AdminModule as AdminModule (delegatecall)
    participant Oracle as Price Oracle
    participant TokenContract as New Token

    Admin->>MoneyMarket: listToken(tokenAddress, collateralClass, debtClass, collateralFactor, liquidationThreshold, liquidationPenalty)
    Note over Admin,MoneyMarket: Add new token to Money Market
    
    MoneyMarket->>MoneyMarket: _validateAdmin(msg.sender)
    Note over MoneyMarket: Only authorized admins can list tokens
    
    MoneyMarket->>AdminModule: delegatecall listToken(params)
    
    AdminModule->>AdminModule: _validateTokenParams(params)
    AdminModule->>AdminModule: _checkTokenNotListed(tokenAddress)
    
    AdminModule->>TokenContract: decimals()
    TokenContract-->>AdminModule: return tokenDecimals
    
    AdminModule->>AdminModule: _addTokenToRegistry(tokenAddress, params)
    Note over AdminModule: Add token to internal registry
    
    AdminModule->>AdminModule: _updateTokenConfigs(tokenAddress, collateralClass, debtClass)
    
    AdminModule-->>MoneyMarket: return success
    MoneyMarket-->>Admin: return success
    
    Note over Admin,TokenContract: Token now available for positions

    Admin->>MoneyMarket: listEmode(tokenConfigs, debtTokens)
    Note over Admin,MoneyMarket: Create new efficiency mode
    
    MoneyMarket->>AdminModule: delegatecall listEmode(tokenConfigs, debtTokens)
    
    AdminModule->>AdminModule: _validateEmodeParams(tokenConfigs, debtTokens)
    
    loop For each token in emode
        AdminModule->>AdminModule: _validateTokenListed(tokenAddress)
        AdminModule->>AdminModule: _setEmodeTokenConfig(emodeId, tokenAddress, config)
    end
    
    AdminModule->>AdminModule: _incrementTotalEmodes()
    
    AdminModule-->>MoneyMarket: return emodeId
    MoneyMarket-->>Admin: return emodeId
    
    Note over Admin,TokenContract: New efficiency mode created with custom parameters

    Admin->>MoneyMarket: updateOracle(newOracleAddress)
    Note over Admin,MoneyMarket: Update price oracle
    
    MoneyMarket->>AdminModule: delegatecall updateOracle(newOracleAddress)
    
    AdminModule->>AdminModule: _validateOracleAddress(newOracleAddress)
    
    AdminModule->>Oracle: getPrice(testToken)
    Oracle-->>AdminModule: return testPrice
    Note over AdminModule,Oracle: Test oracle functionality
    
    AdminModule->>AdminModule: _updateOracleAddress(newOracleAddress)
    
    AdminModule-->>MoneyMarket: return success
    MoneyMarket-->>Admin: return success
    
    Note over Admin,Oracle: Oracle updated, new prices will be used
```

---

## 14. CALLBACK PATTERN DETAILS

```mermaid
sequenceDiagram
    participant User
    participant DexV2 as FluidDexV2
    participant UserContract as User's Contract
    participant D3SwapModule as D3SwapModule
    participant Liquidity as FluidLiquidity
    participant OC as OperationControl
    participant PT as PendingTransfers

    Note over User,PT: Atomic Operation Pattern - All or Nothing

    User->>DexV2: startOperation(callbackData)
    
    DexV2->>OC: activateOperation()
    Note over DexV2,OC: Sets global operation flag, prevents nested operations
    
    DexV2->>UserContract: startOperationCallback(callbackData)
    Note over DexV2,UserContract: User must implement this callback
    
    UserContract->>DexV2: operate(3, 1, swapData)
    Note over UserContract,DexV2: User calls back into DexV2
    
    DexV2->>D3SwapModule: delegatecall operate(swapData)
    
    D3SwapModule->>PT: addPendingSupply(user, tokenIn, -amountIn)
    D3SwapModule->>PT: addPendingBorrow(user, tokenOut, amountOut)
    Note over D3SwapModule,PT: Record what needs to be transferred
    
    UserContract->>DexV2: settle(tokenIn, -amountIn, 0, 0, address(0), true)
    
    DexV2->>UserContract: dexCallback(tokenIn, LIQUIDITY, amountIn)
    Note over DexV2,UserContract: Callback for token transfer
    
    UserContract->>DexV2: settle(tokenOut, 0, amountOut, 0, user, false)
    
    DexV2->>PT: setPendingSupply(user, tokenIn, 0)
    DexV2->>PT: setPendingBorrow(user, tokenOut, 0)
    Note over DexV2,PT: Clear pending transfers
    
    UserContract-->>DexV2: return callbackResult
    
    DexV2->>PT: requireAllPendingTransfersCleared()
    Note over DexV2,PT: CRITICAL: All pending transfers must be zero
    
    alt All transfers cleared
        DexV2->>OC: deactivateOperation()
        DexV2-->>User: return operationResult
        Note over User,PT: Operation successful, all state changes committed
    else Pending transfers remain
        DexV2->>DexV2: revert("Pending transfers not cleared")
        Note over DexV2: Entire operation reverts, no state changes
    end
```

---

## Key Architectural Patterns Summary

### 1. **Atomic Operations Pattern**
- All complex operations wrapped in `startOperation()` / callback pattern
- Either all steps succeed or entire operation reverts
- Prevents partial state changes that could leave protocol in inconsistent state

### 2. **Delegatecall Routing Pattern**
- Main contracts route to specialized implementation modules
- Enables upgradeability while maintaining single entry point
- Preserves `msg.sender` and storage context

### 3. **Pending Transfers Pattern**
- Operations record intended transfers in transient storage
- All transfers must be settled before operation completes
- Enables complex multi-step operations with validation

### 4. **Callback Pattern**
- User implements callback functions for complex operations
- Enables atomic multi-step transactions
- User controls the specific sequence of operations

### 5. **Health Factor Validation**
- Continuous monitoring of position health
- Prevents operations that would make positions unhealthy
- Enables safe liquidation of unhealthy positions

### 6. **NFT-Based Position Management**
- Positions represented as NFTs for easy transfer/management
- Multiple positions can exist within single NFT
- Enables complex position strategies

### 7. **Efficiency Mode Risk Isolation**
- Custom risk parameters for correlated asset groups
- Higher leverage for lower-risk asset combinations
- Isolated liquidation parameters per efficiency mode

These patterns work together to create a secure, flexible, and user-friendly DeFi protocol that supports complex financial operations while maintaining safety and atomicity.
---

## 15. FLASH LOAN FLOW (Atomic Arbitrage/Liquidation)

```mermaid
sequenceDiagram
    participant User as Flash Loan User
    participant DexV2 as FluidDexV2
    participant Liquidity as FluidLiquidity
    participant ArbitrageContract as User's Arbitrage Contract
    participant ExternalDEX as External DEX
    participant Token as Token Contract
    participant OC as OperationControl
    participant PT as PendingTransfers

    User->>DexV2: startOperation(flashLoanData)
    Note over User,DexV2: flashLoanData: {token: USDC, amount: 1000000e6, callbackData: arbitrageParams}
    
    DexV2->>OC: activateOperation()
    
    DexV2->>ArbitrageContract: startOperationCallback(flashLoanData)
    
    ArbitrageContract->>DexV2: settle(token, 0, flashLoanAmount, 0, address(this), false)
    Note over ArbitrageContract,DexV2: Borrow flash loan amount
    
    DexV2->>Liquidity: operate(token, 0, flashLoanAmount, address(ArbitrageContract), address(ArbitrageContract), callbackData)
    
    Liquidity->>Token: safeTransfer(ArbitrageContract, flashLoanAmount)
    Token-->>ArbitrageContract: Receive flash loan
    
    Note over ArbitrageContract: User has flash loan, must repay before operation ends
    
    ArbitrageContract->>ExternalDEX: swap(token, flashLoanAmount, otherToken)
    ExternalDEX-->>ArbitrageContract: Receive swapped tokens
    
    ArbitrageContract->>DexV2: operate(3, 1, swapBackData)
    Note over ArbitrageContract,DexV2: Swap back through Fluid DEX at better rate
    
    ArbitrageContract->>DexV2: settle(otherToken, -swapAmount, 0, 0, address(0), true)
    ArbitrageContract->>DexV2: settle(token, 0, repayAmount, 0, address(0), false)
    
    Note over ArbitrageContract: Must repay flash loan + any fees
    
    ArbitrageContract->>DexV2: settle(token, -(flashLoanAmount + fees), 0, 0, address(0), true)
    Note over ArbitrageContract,DexV2: Repay flash loan with fees
    
    DexV2->>ArbitrageContract: dexCallback(token, LIQUIDITY, flashLoanAmount + fees)
    
    ArbitrageContract->>Token: safeTransferFrom(ArbitrageContract, LIQUIDITY, flashLoanAmount + fees)
    Token-->>Liquidity: Repay flash loan
    
    ArbitrageContract-->>DexV2: return arbitrageResult
    
    DexV2->>PT: requireAllPendingTransfersCleared()
    
    alt Flash loan repaid successfully
        DexV2->>OC: deactivateOperation()
        DexV2-->>User: return success
        Note over User,PT: Arbitrage profit kept by user
    else Flash loan not repaid
        DexV2->>DexV2: revert("Flash loan not repaid")
        Note over DexV2: Entire operation reverts, no arbitrage
    end
```

---

## 16. BATCH OPERATIONS FLOW (Multiple Positions in Single Transaction)

```mermaid
sequenceDiagram
    participant User
    participant MoneyMarket as FluidMoneyMarket
    participant OperateModule as OperateModule (delegatecall)
    participant DexV2 as FluidDexV2
    participant Liquidity as FluidLiquidity
    participant MultipleTokens as Various Tokens

    User->>MoneyMarket: batchOperate(batchParams)
    Note over User,MoneyMarket: batchParams: [{nftId: 0, positionIndex: 0, actionData: supply1}, {nftId: 0, positionIndex: 1, actionData: borrow1}, {nftId: 0, positionIndex: 2, actionData: d3Position}]
    
    MoneyMarket->>MoneyMarket: _handleMsgDetails()
    
    MoneyMarket->>OperateModule: delegatecall batchOperate(batchParams)
    
    OperateModule->>OperateModule: _validateBatchParams(batchParams)
    OperateModule->>OperateModule: mint()
    Note over OperateModule: Create single NFT for all positions
    
    loop For each operation in batch
        OperateModule->>OperateModule: _validateOperateParams(operation)
        
        alt Normal Supply/Borrow Position
            OperateModule->>OperateModule: _createPosition(nftId, operation.actionData)
            OperateModule->>OperateModule: _processSupplyOrBorrow(operation)
            OperateModule->>Liquidity: operate(token, amount, 0, to, to, callbackData)
        else D3/D4 Position
            OperateModule->>DexV2: startOperation(operation.callbackData)
            Note over OperateModule,DexV2: Handle DEX position creation
        end
    end
    
    OperateModule->>OperateModule: _checkHf(nftId, IS_OPERATE)
    Note over OperateModule: Single health factor check for all positions
    
    alt Health Factor > 1.0
        OperateModule-->>MoneyMarket: return (nftId, positionIndices[])
        MoneyMarket-->>User: return batchResult
        Note over User,MultipleTokens: All positions created successfully
    else Health Factor <= 1.0
        OperateModule->>OperateModule: revert("Batch operation would create unhealthy position")
        Note over OperateModule: All operations revert together
    end
```

---

## 17. CROSS-CHAIN POSITION MANAGEMENT (L2 Integration)

```mermaid
sequenceDiagram
    participant User
    participant L1MoneyMarket as L1 FluidMoneyMarket
    participant L2MoneyMarket as L2 FluidMoneyMarket
    participant Bridge as Cross-Chain Bridge
    participant L1Liquidity as L1 FluidLiquidity
    participant L2Liquidity as L2 FluidLiquidity
    participant OracleL1 as L1 Oracle
    participant OracleL2 as L2 Oracle

    User->>L1MoneyMarket: initiateCrossChainPosition(l2ChainId, positionData)
    Note over User,L1MoneyMarket: Start position on L1, continue on L2
    
    L1MoneyMarket->>L1MoneyMarket: _validateCrossChainParams(l2ChainId, positionData)
    L1MoneyMarket->>L1MoneyMarket: mint()
    Note over L1MoneyMarket: Create NFT on L1
    
    L1MoneyMarket->>L1MoneyMarket: _createPosition(nftId, positionData)
    Note over L1MoneyMarket: Create initial position on L1
    
    L1MoneyMarket->>Bridge: sendCrossChainMessage(l2ChainId, nftId, positionData)
    Note over L1MoneyMarket,Bridge: Send message to L2
    
    Bridge->>L2MoneyMarket: receiveCrossChainMessage(l1ChainId, nftId, positionData)
    
    L2MoneyMarket->>L2MoneyMarket: _validateCrossChainMessage(l1ChainId, nftId)
    L2MoneyMarket->>L2MoneyMarket: _createMirrorPosition(nftId, positionData)
    Note over L2MoneyMarket: Create mirror position on L2
    
    L2MoneyMarket->>OracleL2: getPrice(token)
    OracleL2-->>L2MoneyMarket: return tokenPrice
    
    L2MoneyMarket->>L2MoneyMarket: _checkHf(nftId, IS_CROSS_CHAIN)
    Note over L2MoneyMarket: Validate health factor on L2
    
    L2MoneyMarket->>Bridge: sendCrossChainConfirmation(l1ChainId, nftId, success)
    
    Bridge->>L1MoneyMarket: receiveCrossChainConfirmation(nftId, success)
    
    alt L2 Position Created Successfully
        L1MoneyMarket->>L1MoneyMarket: _finalizeCrossChainPosition(nftId)
        L1MoneyMarket-->>User: return (nftId, l2PositionId)
        Note over User,OracleL2: Cross-chain position active on both chains
    else L2 Position Failed
        L1MoneyMarket->>L1MoneyMarket: _revertCrossChainPosition(nftId)
        L1MoneyMarket->>L1MoneyMarket: revert("Cross-chain position failed")
    end
```

---

## 18. EMERGENCY PAUSE/UNPAUSE FLOW

```mermaid
sequenceDiagram
    participant Guardian
    participant MoneyMarket as FluidMoneyMarket
    participant AdminModule as AdminModule (delegatecall)
    participant DexV2 as FluidDexV2
    participant Liquidity as FluidLiquidity
    participant Users as All Users

    Note over Guardian,Users: Emergency Situation Detected

    Guardian->>MoneyMarket: emergencyPause()
    Note over Guardian,MoneyMarket: Guardian can pause in emergency
    
    MoneyMarket->>MoneyMarket: _validateGuardian(msg.sender)
    
    MoneyMarket->>AdminModule: delegatecall emergencyPause()
    
    AdminModule->>AdminModule: _setPauseState(PAUSED)
    Note over AdminModule: Set global pause flag
    
    AdminModule->>AdminModule: _pauseAllOperations()
    Note over AdminModule: Disable operate, liquidate, etc.
    
    AdminModule->>DexV2: setPauseState(PAUSED)
    AdminModule->>Liquidity: setPauseState(PAUSED)
    Note over AdminModule,Liquidity: Pause all protocol components
    
    AdminModule-->>MoneyMarket: return success
    MoneyMarket-->>Guardian: return success
    
    Note over Guardian,Users: All user operations now blocked

    Users->>MoneyMarket: operate(...)
    MoneyMarket->>MoneyMarket: _checkPauseState()
    MoneyMarket->>MoneyMarket: revert("Protocol is paused")
    Note over MoneyMarket,Users: All operations revert during pause

    Note over Guardian,Users: Emergency Resolved

    Guardian->>MoneyMarket: emergencyUnpause()
    
    MoneyMarket->>AdminModule: delegatecall emergencyUnpause()
    
    AdminModule->>AdminModule: _setPauseState(ACTIVE)
    AdminModule->>AdminModule: _unpauseAllOperations()
    
    AdminModule->>DexV2: setPauseState(ACTIVE)
    AdminModule->>Liquidity: setPauseState(ACTIVE)
    
    AdminModule-->>MoneyMarket: return success
    MoneyMarket-->>Guardian: return success
    
    Note over Guardian,Users: Protocol operations resumed

    Users->>MoneyMarket: operate(...)
    MoneyMarket->>MoneyMarket: _checkPauseState()
    Note over MoneyMarket,Users: Operations now allowed again
```

---

## 19. ORACLE PRICE UPDATE AND VALIDATION FLOW

```mermaid
sequenceDiagram
    participant PriceFeeder
    participant Oracle as FluidOracle
    participant MoneyMarket as FluidMoneyMarket
    participant ChainlinkOracle as Chainlink Price Feed
    participant UniswapV3Oracle as Uniswap V3 TWAP
    participant ValidationModule as Price Validation

    PriceFeeder->>Oracle: updatePrice(token, newPrice, priceData)
    Note over PriceFeeder,Oracle: Price update from authorized feeder
    
    Oracle->>Oracle: _validatePriceFeeder(msg.sender)
    
    Oracle->>ChainlinkOracle: latestRoundData()
    ChainlinkOracle-->>Oracle: return (price1, timestamp1)
    
    Oracle->>UniswapV3Oracle: getTWAP(token, period)
    UniswapV3Oracle-->>Oracle: return (price2, timestamp2)
    
    Oracle->>ValidationModule: validatePriceConsistency(newPrice, price1, price2)
    
    ValidationModule->>ValidationModule: _checkPriceDeviation(prices)
    Note over ValidationModule: Ensure prices are within acceptable range
    
    ValidationModule->>ValidationModule: _checkTimestampFreshness(timestamps)
    Note over ValidationModule: Ensure price data is recent
    
    alt Prices are consistent and fresh
        Oracle->>Oracle: _updateStoredPrice(token, newPrice, block.timestamp)
        Oracle->>Oracle: emit PriceUpdated(token, newPrice, block.timestamp)
        Oracle-->>PriceFeeder: return success
        
        Note over PriceFeeder,ValidationModule: Price update successful
        
        MoneyMarket->>Oracle: getPrice(token)
        Oracle-->>MoneyMarket: return newPrice
        Note over MoneyMarket,Oracle: New price used for health factor calculations
        
    else Price validation failed
        Oracle->>Oracle: revert("Price validation failed")
        Note over Oracle: Price update rejected, old price remains
    end
```

---

## 20. POSITION TRANSFER FLOW (NFT Transfer with Position Migration)

```mermaid
sequenceDiagram
    participant CurrentOwner
    participant NewOwner
    participant MoneyMarket as FluidMoneyMarket
    participant ERC721Module as ERC721 Module
    participant TransferModule as Transfer Module
    participant Liquidity as FluidLiquidity
    participant Oracle as Price Oracle

    CurrentOwner->>MoneyMarket: safeTransferFrom(currentOwner, newOwner, nftId)
    Note over CurrentOwner,MoneyMarket: Transfer NFT with all positions
    
    MoneyMarket->>ERC721Module: _beforeTokenTransfer(currentOwner, newOwner, nftId)
    
    ERC721Module->>ERC721Module: _validateTransferEligibility(nftId)
    Note over ERC721Module: Check if positions allow transfer
    
    ERC721Module->>ERC721Module: _getPositionData(nftId)
    
    loop For each position in NFT
        ERC721Module->>ERC721Module: _validatePositionTransfer(position)
        Note over ERC721Module: Some positions may restrict transfers
        
        alt Position allows transfer
            ERC721Module->>ERC721Module: _preparePositionTransfer(position)
        else Position restricts transfer
            ERC721Module->>ERC721Module: revert("Position transfer not allowed")
        end
    end
    
    ERC721Module->>Oracle: getPrice(collateralToken)
    ERC721Module->>Oracle: getPrice(debtToken)
    Oracle-->>ERC721Module: return prices
    
    ERC721Module->>ERC721Module: _checkHf(nftId, IS_TRANSFER)
    Note over ERC721Module: Ensure position remains healthy after transfer
    
    alt Health Factor > 1.0 and all positions transferable
        ERC721Module->>TransferModule: _executePositionTransfer(nftId, currentOwner, newOwner)
        
        TransferModule->>TransferModule: _updatePositionOwnership(nftId, newOwner)
        
        loop For each D3/D4 position
            TransferModule->>TransferModule: _updateDexPositionOwner(positionId, newOwner)
        end
        
        TransferModule->>Liquidity: updatePositionOwner(nftId, newOwner)
        Note over TransferModule,Liquidity: Update ownership in Liquidity layer
        
        ERC721Module->>ERC721Module: _transfer(currentOwner, newOwner, nftId)
        
        ERC721Module->>ERC721Module: emit Transfer(currentOwner, newOwner, nftId)
        
        ERC721Module-->>CurrentOwner: return success
        
        Note over CurrentOwner,Oracle: NFT and all positions transferred to new owner
        
    else Transfer validation failed
        ERC721Module->>ERC721Module: revert("Position transfer validation failed")
        Note over ERC721Module: Transfer blocked, NFT remains with current owner
    end
```

---

## 21. REWARD DISTRIBUTION FLOW (Liquidity Mining/Staking Rewards)

```mermaid
sequenceDiagram
    participant User
    participant MoneyMarket as FluidMoneyMarket
    participant RewardsModule as Rewards Module
    participant RewardsContract as Rewards Contract
    participant RewardToken as Reward Token (FLUID)
    participant StakingContract as Staking Contract

    User->>MoneyMarket: claimRewards(nftId)
    Note over User,MoneyMarket: Claim accumulated rewards for positions
    
    MoneyMarket->>MoneyMarket: _validateNftOwnership(nftId, user)
    
    MoneyMarket->>RewardsModule: delegatecall claimRewards(nftId)
    
    RewardsModule->>RewardsModule: _getPositionData(nftId)
    
    RewardsModule->>RewardsModule: _calculateAccumulatedRewards(nftId)
    Note over RewardsModule: Calculate rewards for all positions in NFT
    
    loop For each position type
        alt Supply Position
            RewardsModule->>RewardsModule: _calculateSupplyRewards(position)
            Note over RewardsModule: Rewards based on supply amount and duration
        else Borrow Position
            RewardsModule->>RewardsModule: _calculateBorrowRewards(position)
            Note over RewardsModule: Rewards for borrowing (if incentivized)
        else D3 Position
            RewardsModule->>RewardsModule: _calculateLiquidityRewards(position)
            Note over RewardsModule: Rewards for providing DEX liquidity
        else D4 Position
            RewardsModule->>RewardsModule: _calculateD4Rewards(position)
            Note over RewardsModule: Rewards for D4 smart debt positions
        end
    end
    
    RewardsModule->>RewardsModule: _updateRewardState(nftId, claimedAmount)
    
    RewardsModule->>RewardsContract: claimRewards(user, totalRewardAmount)
    
    RewardsContract->>RewardToken: mint(user, totalRewardAmount)
    RewardToken-->>User: Receive reward tokens
    
    RewardsModule-->>MoneyMarket: return claimedAmount
    MoneyMarket-->>User: return claimedAmount
    
    Note over User,StakingContract: User can now stake rewards for additional yield

    User->>StakingContract: stake(rewardAmount)
    Note over User,StakingContract: Stake FLUID tokens for additional rewards
    
    StakingContract->>RewardToken: safeTransferFrom(user, address(this), rewardAmount)
    RewardToken-->>StakingContract: Transfer staked tokens
    
    StakingContract->>StakingContract: _updateStakingRewards(user, rewardAmount)
    
    StakingContract-->>User: return stakingPosition
    
    Note over User,StakingContract: User earns additional rewards on staked tokens
```

---

## 22. GOVERNANCE PROPOSAL EXECUTION FLOW

```mermaid
sequenceDiagram
    participant Governance
    parameter GovernanceContract as Governance Contract
    participant Timelock as Timelock Controller
    participant MoneyMarket as FluidMoneyMarket
    participant AdminModule as Admin Module
    participant DexV2 as FluidDexV2
    participant Oracle as Price Oracle

    Governance->>GovernanceContract: propose(targets, values, calldatas, description)
    Note over Governance,GovernanceContract: Propose protocol upgrade/change
    
    GovernanceContract->>GovernanceContract: _validateProposal(proposal)
    GovernanceContract->>GovernanceContract: emit ProposalCreated(proposalId, proposer, targets, values, calldatas, description)
    
    Note over Governance,GovernanceContract: Voting period begins
    
    loop Voting Period
        Governance->>GovernanceContract: castVote(proposalId, support)
        GovernanceContract->>GovernanceContract: _countVote(proposalId, voter, support, weight)
    end
    
    Note over Governance,GovernanceContract: Voting period ends
    
    Governance->>GovernanceContract: queue(proposalId)
    Note over Governance,GovernanceContract: Queue proposal if passed
    
    GovernanceContract->>GovernanceContract: _validateProposalPassed(proposalId)
    
    GovernanceContract->>Timelock: schedule(targets, values, calldatas, salt, delay)
    Note over GovernanceContract,Timelock: Schedule execution with timelock delay
    
    Timelock->>Timelock: emit CallScheduled(id, index, target, value, data, predecessor, delay)
    
    Note over Governance,Timelock: Timelock delay period (e.g., 48 hours)
    
    Governance->>GovernanceContract: execute(proposalId)
    
    GovernanceContract->>Timelock: executeBatch(targets, values, calldatas, salt)
    
    Timelock->>Timelock: _validateTimelockReady(id)
    
    alt Protocol Parameter Update
        Timelock->>MoneyMarket: updateCollateralFactor(token, newFactor)
        MoneyMarket->>AdminModule: delegatecall updateCollateralFactor(token, newFactor)
        AdminModule->>AdminModule: _updateTokenConfig(token, newFactor)
        
    else Oracle Update
        Timelock->>MoneyMarket: updateOracle(newOracleAddress)
        MoneyMarket->>AdminModule: delegatecall updateOracle(newOracleAddress)
        AdminModule->>Oracle: _setNewOracle(newOracleAddress)
        
    else Implementation Upgrade
        Timelock->>MoneyMarket: upgradeTo(newImplementation)
        MoneyMarket->>MoneyMarket: _upgradeToAndCall(newImplementation, data)
        
    else DEX Parameter Update
        Timelock->>DexV2: updateSwapFee(poolId, newFee)
        DexV2->>DexV2: _updatePoolFee(poolId, newFee)
    end
    
    Timelock->>Timelock: emit CallExecuted(id, index, target, value, data)
    
    GovernanceContract->>GovernanceContract: emit ProposalExecuted(proposalId)
    
    GovernanceContract-->>Governance: return success
    
    Note over Governance,Oracle: Governance proposal executed, protocol updated
```

---

## 23. ERROR HANDLING AND RECOVERY FLOWS

```mermaid
sequenceDiagram
    participant User
    participant MoneyMarket as FluidMoneyMarket
    participant OperateModule as Operate Module
    participant DexV2 as FluidDexV2
    participant Liquidity as FluidLiquidity
    participant ErrorHandler as Error Handler
    participant RecoveryModule as Recovery Module

    User->>MoneyMarket: operate(nftId, positionIndex, actionData)
    Note over User,MoneyMarket: User attempts operation that may fail
    
    MoneyMarket->>OperateModule: delegatecall operate(nftId, positionIndex, actionData)
    
    OperateModule->>OperateModule: _validateOperateParams(params)
    
    alt Invalid Parameters
        OperateModule->>ErrorHandler: handleValidationError(ERROR_INVALID_PARAMS)
        ErrorHandler->>ErrorHandler: _logError(user, operation, errorCode)
        ErrorHandler->>OperateModule: revert("Invalid operation parameters")
        OperateModule-->>MoneyMarket: revert
        MoneyMarket-->>User: revert("Invalid operation parameters")
        
    else Parameters Valid
        OperateModule->>DexV2: startOperation(callbackData)
        
        alt DexV2 Operation Fails
            DexV2->>ErrorHandler: handleOperationError(ERROR_DEX_OPERATION_FAILED)
            ErrorHandler->>ErrorHandler: _logError(user, dexOperation, errorCode)
            ErrorHandler->>RecoveryModule: attemptRecovery(user, operation)
            
            RecoveryModule->>RecoveryModule: _analyzeFailureReason(operation)
            
            alt Recoverable Error (e.g., slippage)
                RecoveryModule->>RecoveryModule: _adjustOperationParams(operation)
                RecoveryModule->>DexV2: retryOperation(adjustedParams)
                
                alt Retry Successful
                    DexV2-->>RecoveryModule: return success
                    RecoveryModule-->>ErrorHandler: return recovered
                    ErrorHandler-->>OperateModule: return success
                else Retry Failed
                    RecoveryModule->>RecoveryModule: _markOperationFailed(operation)
                    RecoveryModule-->>ErrorHandler: return failed
                    ErrorHandler->>OperateModule: revert("Operation failed after recovery attempt")
                end
                
            else Non-Recoverable Error
                RecoveryModule->>RecoveryModule: _markOperationFailed(operation)
                RecoveryModule-->>ErrorHandler: return failed
                ErrorHandler->>OperateModule: revert("Non-recoverable operation error")
            end
            
        else DexV2 Operation Succeeds
            OperateModule->>OperateModule: _checkHf(nftId, IS_OPERATE)
            
            alt Health Factor Too Low
                OperateModule->>ErrorHandler: handleHealthFactorError(ERROR_INSUFFICIENT_COLLATERAL)
                ErrorHandler->>ErrorHandler: _logError(user, healthCheck, errorCode)
                ErrorHandler->>OperateModule: revert("Insufficient collateral")
                
            else Health Factor OK
                OperateModule-->>MoneyMarket: return success
                MoneyMarket-->>User: return success
            end
        end
    end
```

---

## 24. ADVANCED LIQUIDATION STRATEGIES

```mermaid
sequenceDiagram
    participant Liquidator
    participant LiquidationBot as Liquidation Bot
    participant MoneyMarket as FluidMoneyMarket
    participant LiquidateModule as Liquidate Module
    participant DexV2 as FluidDexV2
    participant ExternalDEX as External DEX
    participant FlashLoanProvider as Flash Loan Provider

    LiquidationBot->>MoneyMarket: getUnhealthyPositions()
    MoneyMarket-->>LiquidationBot: return unhealthyPositions[]
    
    LiquidationBot->>LiquidationBot: _analyzePositions(unhealthyPositions)
    LiquidationBot->>LiquidationBot: _calculateOptimalLiquidation(position)
    
    alt Simple Liquidation (Bot has capital)
        LiquidationBot->>MoneyMarket: liquidate(liquidateParams)
        Note over LiquidationBot,MoneyMarket: Standard liquidation flow
        
    else Flash Loan Liquidation (Bot needs capital)
        LiquidationBot->>FlashLoanProvider: flashLoan(token, amount, liquidationCallbackData)
        
        FlashLoanProvider->>LiquidationBot: flashLoanCallback(token, amount, fee, data)
        
        LiquidationBot->>MoneyMarket: liquidate(liquidateParams)
        
        MoneyMarket->>LiquidateModule: delegatecall liquidate(liquidateParams)
        
        LiquidateModule->>LiquidateModule: _executePartialLiquidation(position, liquidationAmount)
        
        Note over LiquidationBot,LiquidateModule: Receive collateral from liquidation
        
        LiquidationBot->>ExternalDEX: swap(collateralToken, debtToken, collateralAmount)
        ExternalDEX-->>LiquidationBot: Receive debt tokens
        
        LiquidationBot->>FlashLoanProvider: repayFlashLoan(token, amount + fee)
        
        Note over LiquidationBot,FlashLoanProvider: Keep liquidation profit
        
    else Complex D3/D4 Liquidation
        LiquidationBot->>DexV2: startOperation(complexLiquidationData)
        
        DexV2->>LiquidationBot: startOperationCallback(data)
        
        LiquidationBot->>MoneyMarket: liquidate(d3PositionParams)
        Note over LiquidationBot,MoneyMarket: Liquidate D3 position
        
        LiquidationBot->>DexV2: operate(3, 2, removeLiquidityData)
        Note over LiquidationBot,DexV2: Remove liquidity from D3 position
        
        LiquidationBot->>DexV2: operate(3, 1, swapData)
        Note over LiquidationBot,DexV2: Swap seized tokens for profit
        
        LiquidationBot->>DexV2: settle(token0, netAmount0, 0, 0, liquidator, false)
        LiquidationBot->>DexV2: settle(token1, netAmount1, 0, 0, liquidator, false)
        
        Note over LiquidationBot,DexV2: Complex liquidation with DEX operations
    end
    
    LiquidationBot->>LiquidationBot: _calculateProfit(liquidationResult)
    LiquidationBot->>LiquidationBot: _updateLiquidationStrategy(profit, gasUsed)
    
    Note over Liquidator,FlashLoanProvider: Liquidation completed, profit realized
```

This completes the comprehensive user flow documentation. The document now covers:

## **Complete Coverage Achieved:**

### **Core User Flows (1-8):**
- D3/D4 position creation and management
- Trading and swapping mechanisms  
- Supply/borrow operations
- Liquidation processes
- Efficiency mode changes
- Lending protocol interactions
- Vault operations

### **Advanced Flows (9-14):**
- Complex position modifications
- Multi-hop trading routes
- Admin operations
- Callback pattern details

### **Extended Flows (15-24):**
- Flash loan arbitrage
- Batch operations
- Cross-chain integration
- Emergency controls
- Oracle price updates
- NFT transfers with positions
- Reward distribution
- Governance execution
- Error handling and recovery
- Advanced liquidation strategies

### **Technical Implementation Details:**
- **Complete call chains** from user to final state
- **All delegatecalls** and internal routing
- **Token transfer sequences** with exact flows
- **Validation logic** and error conditions
- **Health factor calculations** and checks
- **Callback patterns** for atomic operations
- **Library usage** (OperationControl, PendingTransfers, BigMath, etc.)
- **Storage updates** and state changes
- **Reentrancy protection** mechanisms
- **Emergency controls** and pause functionality

This provides the **exact detailed sequence** you requested, showing precisely how users interact with the protocol, what internal functions are called, when delegate calls occur, and why each step is necessary for protocol safety and functionality.