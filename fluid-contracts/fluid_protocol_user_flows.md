# Fluid Protocol - Complete User Flow Analysis

## Protocol Overview

Fluid Protocol is a modular DeFi architecture with three main layers:
1. **Liquidity Layer**: Core contract holding all funds
2. **Money Market Protocol**: NFT-based lending/borrowing with collateral management
3. **DexV2 Protocol**: Concentrated liquidity DEX with smart collateral (D3) and smart debt (D4)

---

## User Types and Their Key Differences

**IMPORTANT DISTINCTION:**

1. **LIQUIDITY PROVIDERS (LPs)** = Create **D3/D4 positions** in DEX pools (concentrated liquidity)
   - Provide liquidity to specific price ranges in DEX pools
   - Earn swap fees from traders
   - Use **both tokens as collateral (D3)** or **both tokens as debt (D4)**
   - Interact with **DexV2 protocol** through Money Market

2. **SUPPLIERS** = Create **normal supply positions** (traditional lending)
   - Supply single tokens to earn interest
   - Tokens become available for others to borrow
   - Use **single token as collateral**
   - Interact with **Liquidity layer** through Money Market
net50
3. **BORROWERS** = Create **normal borrow positions** (traditional borrowing)
   - Borrow tokens against existing collateral
   - Pay interest on borrowed amounts
   - Must maintain health factor > 1.0
   - Use **single token as debt**

## Protocol Comparisons & Examples

### **LIQUIDITY PROVIDERS (DEX LPs)**

**Similar Protocols:**
- **Uniswap V3**: Concentrated liquidity with tick ranges
- **Curve**: Stable swap pools with custom curves
- **Balancer**: Weighted pools with multiple tokens

**How Others Do It:**
```
Uniswap V3:
User → UniswapV3Pool.mint(recipient, tickLower, tickUpper, amount, data)
├─ Directly deposit tokens to pool contract
├─ Receive NFT representing position
└─ Earn fees from swaps in range

Curve:
User → CurvePool.add_liquidity([amount0, amount1], min_mint_amount)
├─ Deposit tokens to pool
├─ Receive LP tokens proportional to share
└─ Earn fees from all swaps
```

**How Fluid Does It (UNIQUE APPROACH):**
```
Fluid Innovation: LP positions are COLLATERAL/DEBT in Money Market!

User → FluidMoneyMarket.operate(D3_POSITION_TYPE) 
├─ Creates NFT position that acts as COLLATERAL
├─ LP position earns swap fees AND can be used for borrowing
├─ Can borrow against LP position value
└─ LP fees compound as collateral value

D3 (Smart Collateral): Both tokens act as collateral
D4 (Smart Debt): Both tokens act as debt - REVOLUTIONARY!
```

**Fluid's Advantage:**
- LP positions are **composable collateral** - can borrow against them
- **Capital efficiency** - same capital earns fees AND enables borrowing
- **Unified risk management** - all positions in one NFT with single health factor

### **SUPPLIERS (Lending)**

**Similar Protocols:**
- **Aave**: Supply tokens to earn interest
- **Compound**: Supply tokens, receive cTokens
- **Maker**: Supply collateral to mint DAI

**How Others Do It:**
```
Aave:
User → AavePool.supply(asset, amount, onBehalfOf, referralCode)
├─ Transfer tokens to Aave pool
├─ Receive aTokens (interest-bearing)
├─ aTokens automatically compound interest
└─ Can use aTokens as collateral for borrowing

Compound:
User → CToken.mint(mintAmount)
├─ Transfer underlying tokens to Compound
├─ Receive cTokens representing share
├─ cTokens appreciate in value (interest)
└─ Can use cTokens as collateral
```

**How Fluid Does It:**
```
Fluid Approach: Direct supply to central Liquidity layer

User → FluidMoneyMarket.operate(NORMAL_SUPPLY_POSITION_TYPE)
├─ Creates NFT position with supply amount
├─ Tokens go to central Liquidity contract
├─ Earns interest from all borrowers across ALL protocols
├─ Position tracked in NFT, not separate token
└─ Can combine with other position types in same NFT

Key Difference: No separate supply tokens (like aTokens/cTokens)
All positions unified in NFT system
```

**Fluid's Advantage:**
- **Unified positions** - supply + borrow + LP in one NFT
- **Cross-protocol yield** - earns from all Fluid protocols
- **Gas efficient** - no separate token transfers
- **Composable** - can combine with D3/D4 positions

### **BORROWERS (Lending)**

**Similar Protocols:**
- **Aave**: Borrow against collateral
- **Compound**: Borrow against cToken collateral  
- **MakerDAO**: Borrow DAI against ETH collateral

**How Others Do It:**
```
Aave:
User → AavePool.borrow(asset, amount, interestRateMode, referralCode, onBehalfOf)
├─ Must have existing collateral (aTokens)
├─ Check health factor > 1.0
├─ Transfer borrowed tokens to user
└─ Accrue interest debt over time

Compound:
User → CToken.borrow(borrowAmount)
├─ Must have cToken collateral
├─ Check collateral factor requirements
├─ Transfer borrowed tokens to user
└─ Interest compounds automatically

MakerDAO:
User → CDPManager.frob(cdp, dink, dart)
├─ Lock ETH collateral in CDP
├─ Generate DAI debt
├─ Must maintain 150%+ collateralization
└─ Pay stability fee
```

**How Fluid Does It:**
```
Fluid Innovation: Multi-position NFTs with advanced risk management

User → FluidMoneyMarket.operate(NORMAL_BORROW_POSITION_TYPE)
├─ Creates borrow position in existing NFT (with collateral)
├─ Advanced health factor calculation across ALL positions
├─ Supports multiple collateral types in single NFT
├─ Efficiency modes (emodes) for correlated assets
└─ Can combine with LP positions for complex strategies

Example Complex Position:
NFT #123:
├─ Position 1: Supply 10 ETH (collateral)
├─ Position 2: Supply 5000 USDC (collateral)  
├─ Position 3: Borrow 3000 USDT (debt)
├─ Position 4: D3 LP ETH/USDC (collateral earning fees)
└─ Position 5: D4 LP USDC/USDT (debt earning fees)
```

**Fluid's Advantage:**
- **Multi-asset positions** - multiple collateral/debt in one NFT
- **LP as collateral** - can borrow against DEX positions
- **Efficiency modes** - higher leverage for correlated assets
- **Unified health factor** - sophisticated risk calculation
- **Composable strategies** - combine lending + DEX in one position

### **TRADERS/SWAPPERS**

**Similar Protocols:**
- **Uniswap**: Direct token swaps
- **1inch**: Aggregated swaps across DEXes
- **Curve**: Low slippage stable swaps

**How Others Do It:**
```
Uniswap V2:
User → UniswapV2Router.swapExactTokensForTokens(amountIn, amountOutMin, path, to, deadline)
├─ Direct swap through router
├─ Pays fees to LPs
└─ Simple token exchange

Uniswap V3:
User → SwapRouter.exactInputSingle(params)
├─ Swap through concentrated liquidity
├─ Route through optimal tick ranges
└─ Pay fees to active LPs
```

**How Fluid Does It:**
```
Fluid Innovation: Swaps through startOperation pattern with complex routing

User → FluidDexV2.startOperation(swapData)
├─ Atomic operation wrapper
├─ Can route through multiple D3/D4 pools
├─ Supports complex multi-hop swaps
├─ Integrates with Money Market for leverage trading
└─ Advanced fee structures and dynamic pricing

Advanced Example - Leveraged Trading:
User → FluidDexV2.startOperation()
├─ Borrow USDC from Money Market
├─ Swap USDC → ETH through D3 pool
├─ Supply ETH as collateral to Money Market
└─ All in single atomic transaction
```

**Fluid's Advantage:**
- **Atomic complex operations** - multiple steps in one transaction
- **Integrated leverage** - borrow and swap atomically
- **Advanced routing** - through D3/D4 concentrated liquidity
- **Dynamic fees** - based on market conditions
- **Composable with lending** - leverage trading built-in

## **Fluid's Revolutionary Innovations:**

### 1. **Smart Collateral (D3) & Smart Debt (D4)**
```
Traditional: LP position OR collateral position (separate)
Fluid: LP position IS collateral position (unified)

D3: Both tokens in LP position count as collateral
D4: Both tokens in LP position count as debt
```

### 2. **NFT-Based Position Management**
```
Traditional: Separate contracts/tokens for each position type
Fluid: All positions unified in single NFT with cross-position risk management
```

### 3. **Central Liquidity Layer**
```
Traditional: Each protocol has own liquidity
Fluid: Shared liquidity across all protocols = better capital efficiency
```

### 4. **Atomic Complex Operations**
```
Traditional: Multiple transactions for complex strategies
Fluid: startOperation pattern enables complex multi-step atomic transactions
```

### 5. **Efficiency Modes (Emodes)**
```
Traditional: Fixed risk parameters for all users
Fluid: Custom risk parameters for correlated asset strategies
```

This makes Fluid a **next-generation DeFi protocol** that combines the best of DEX, lending, and advanced position management in a unified, capital-efficient system.

### 1. LIQUIDITY PROVIDERS (LPs) - D3/D4 Position Creators (DEX LIQUIDITY)

```
┌─────────────────────────────────────────────────────────────────────────────────────┐
│                           LIQUIDITY PROVIDER FLOW                                  │
└─────────────────────────────────────────────────────────────────────────────────────┘

User (LP)
    │
    ▼
┌─────────────────────────────────────────────────────────────────────────────────────┐
│ 1. CREATE D3 POSITION (Smart Collateral - Both tokens as collateral)              │
│                                                                                     │
│ User → FluidMoneyMarket.operate(                                                   │
│           nftId: 0,                    // Create new NFT                           │
│           positionIndex: 0,            // Create new position                      │
│           actionData: {                                                             │
│               positionType: 3,         // D3_POSITION_TYPE                        │
│               token0Index: X,          // First token index                        │
│               token1Index: Y,          // Second token index                       │
│               tickLower: -887220,      // Lower tick boundary                     │
│               tickUpper: 887220,       // Upper tick boundary                     │
│               amount0: 1000e18,        // Token0 amount to deposit                │
│               amount1: 2000e6,         // Token1 amount to deposit                │
│               controller: 0x0          // No controller (permissionless)          │
│           }                                                                         │
│       )                                                                             │
│                                                                                     │
│ INTERNAL FLOW:                                                                      │
│ ├─ MoneyMarket._handleMsgDetails() → Sets _msgSender, _msgValue                   │
│ ├─ delegatecall OPERATE_MODULE_IMPLEMENTATION                                      │
│ │   ├─ mint() → Create new NFT for user                                           │
│ │   ├─ _createPosition() → Add D3 position to NFT                                 │
│ │   └─ DEX_V2.startOperation(callbackData)                                        │
│ │       ├─ OC.activateOperation() → Set operation active flag                     │
│ │       ├─ MoneyMarket.startOperationCallback(data)                               │
│ │       │   ├─ delegatecall CALLBACK_MODULE_IMPLEMENTATION                        │
│ │       │   ├─ DEX_V2.operate(3, 2, userData) → D3 user module                   │
│ │       │   │   └─ delegatecall D3_USER_MODULE_IMPLEMENTATION                     │
│ │       │   │       ├─ _deposit() → Add liquidity to tick range                   │
│ │       │   │       ├─ PT.addPendingSupply(user, token0, amount0)                 │
│ │       │   │       └─ PT.addPendingSupply(user, token1, amount1)                 │
│ │       │   └─ DEX_V2.settle(token0, amount0, 0, 0, address(0), false)           │
│ │       │       ├─ _callLiquidityLayer(token0, amount0, 0)                        │
│ │       │       │   └─ LIQUIDITY.operate() → liquidityCallback()                  │
│ │       │       │       └─ SafeTransfer.safeTransferFrom(token0, user, LIQUIDITY) │
│ │       │       └─ PT.setPendingSupply(user, token0, 0) → Clear pending           │
│ │       ├─ PT.requireAllPendingTransfersCleared()                                 │
│ │       └─ OC.deactivateOperation()                                               │
│ ├─ _checkHf(nftId, IS_OPERATE) → Validate health factor                          │
│ └─ Return (nftId, positionIndex)                                                   │
│                                                                                     │
│ CONTRACTS INTERACTED:                                                               │
│ • FluidMoneyMarket (main entry)                                                    │
│ • FluidDexV2 (startOperation, operate, settle)                                    │
│ • FluidLiquidity (token transfers)                                                 │
│ • D3UserModule (liquidity management)                                              │
│                                                                                     │
│ FUNCTIONS CALLED:                                                                   │
│ • MoneyMarket: operate(), liquidityCallback(), startOperationCallback()           │
│ • DexV2: startOperation(), operate(), settle()                                     │
│ • Liquidity: operate()                                                             │
│ • Libraries: OC.activateOperation(), PT.addPendingSupply(), SafeTransfer          │
└─────────────────────────────────────────────────────────────────────────────────────┘

┌─────────────────────────────────────────────────────────────────────────────────────┐
│ 2. CREATE D4 POSITION (Smart Debt - Both tokens as debt)                          │
│                                                                                     │
│ User → FluidMoneyMarket.operate(                                                   │
│           nftId: existingNftId,        // Use existing NFT                         │
│           positionIndex: 0,            // Create new position                      │
│           actionData: {                                                             │
│               positionType: 4,         // D4_POSITION_TYPE                        │
│               token0Index: X,          // First token index                        │
│               token1Index: Y,          // Second token index                       │
│               tickLower: -60,          // Lower tick boundary                     │
│               tickUpper: 60,           // Upper tick boundary                     │
│               amount0: -500e18,        // Token0 amount to borrow (negative)      │
│               amount1: -1000e6,        // Token1 amount to borrow (negative)      │
│               controller: 0x123...     // Controller address (if permissioned)    │
│           }                                                                         │
│       )                                                                             │
│                                                                                     │
│ INTERNAL FLOW:                                                                      │
│ ├─ Similar to D3 but uses D4_USER_MODULE_IMPLEMENTATION                           │
│ ├─ _borrow() instead of _deposit()                                                 │
│ ├─ PT.addPendingBorrow() instead of PT.addPendingSupply()Y", // or "REMOVE_LIQUIDITY"                   │
│               amount0: 500e18,         // Additional token0 amount                 │
│               amount1: 1000e6,         // Additional token1 amount                 │
│           }                                                                         │
│       )                                                                             │
│                                                                                     │
│ INTERNAL FLOW:                                                                      │
│ ├─ _processAction() → Modify existing position                                     │
│ ├─ DEX_V2.startOperation() → Same callback pattern                                │
│ └─ D3/D4 module updates liquidity in existing tick range                          │
└─────────────────────────────────────────────────────────────────────────────────────┘
```

### 2. TRADERS/SWAPPERS - Token Exchange Users

```
┌─────────────────────────────────────────────────────────────────────────────────────┐
│                              TRADER/SWAPPER FLOW                                   │
└─────────────────────────────────────────────────────────────────────────────────────┘

User (Trader)
    │
    ▼
┌─────────────────────────────────────────────────────────────────────────────────────┐
│ 1. EXECUTE SWAP THROUGH D3/D4 POOLS                                                │
│                                                                                     │
│ User → FluidDexV2.startOperation(                                                  │
│           swapCallbackData: {                                                       │
│               dexId: poolId,           // Target D3/D4 pool                        │
│               zeroForOne: true,        // Swap direction (token0 → token1)         │
│               amountSpecified: 1000e18, // Input amount                            │
│               sqrtPriceLimitX96: 0,    // No price limit                          │
│               to: userAddress          // Recipient address                        │
│           }                                                                         │
│       )                                                                             │
│                                                                                     │
│ INTERNAL FLOW:                                                                      │
│ ├─ OC.activateOperation() → Set operation active flag                             │
│ ├─ User.startOperationCallback(data) → User implements callback                   │
│ │   ├─ DEX_V2.operate(3/4, 1, swapData) → D3/D4 swap module                     │
│ │   │   └─ delegatecall D3/D4_SWAP_MODULE_IMPLEMENTATION                          │
│ │   │       ├─ _swap() → Execute swap logic                                       │
│ │   │       ├─ _updateTicks() → Update tick liquidity                            │
│ │   │       ├─ _collectFees() → Distribute fees to LPs                           │
│ │   │       ├─ PT.addPendingSupply(user, tokenIn, -amountIn)                     │
│ │   │       └─ PT.addPendingBorrow(user, tokenOut, amountOut)                    │
│ │   ├─ DEX_V2.settle(tokenIn, -amountIn, 0, 0, address(0), true)                │
│ │   │   └─ dexCallback(tokenIn, LIQUIDITY, amountIn) → Transfer input tokens     │
│ │   └─ DEX_V2.settle(tokenOut, 0, amountOut, 0, userAddress, false)             │
│ │       └─ Transfer output tokens to user                                         │
│ ├─ PT.requireAllPendingTransfersCleared()                                         │
│ └─ OC.deactivateOperation()                                                       │
│                                                                                     │
│ CONTRACTS INTERACTED:                                                               │
│ • FluidDexV2 (main entry)                                                          │
│ • D3/D4SwapModule (swap execution)                                                 │
│ • FluidLiquidity (token transfers)                                                 │
│                                                                                     │
│ FUNCTIONS CALLED:                                                                   │
│ • DexV2: startOperation(), operate(), settle()                                     │
│ • User: startOperationCallback(), dexCallback()                                    │
│ • SwapModule: _swap(), _updateTicks(), _collectFees()                              │
│ • Libraries: OC, PT, SafeTransfer                                                  │
└─────────────────────────────────────────────────────────────────────────────────────┘

┌─────────────────────────────────────────────────────────────────────────────────────┐
│ 2. MULTI-HOP SWAP (Through Multiple Pools)                                         │
│                                                                                     │
│ User → FluidDexV2.startOperation(multiHopData)                                     │
│                                                                                     │
│ User.startOperationCallback():                                                      │
│ ├─ DEX_V2.operate(3, 1, swap1Data) → First pool swap                              │
│ ├─ DEX_V2.operate(4, 1, swap2Data) → Second pool swap                             │
│ ├─ DEX_V2.settle(tokenA, -inputAmount, 0, 0, address(0), true)                    │
│ ├─ DEX_V2.settle(tokenB, 0, 0, intermediateAmount, address(0), false)             │
│ └─ DEX_V2.settle(tokenC, 0, outputAmount, 0, userAddress, false)                  │
│                                                                                     │
│ RESULT: TokenA → TokenB → TokenC swap with optimal routing                         │
└─────────────────────────────────────────────────────────────────────────────────────┘
```

### 3. SUPPLIERS - Collateral Providers

```
┌─────────────────────────────────────────────────────────────────────────────────────┐
│                              SUPPLIER FLOW                                         │
└─────────────────────────────────────────────────────────────────────────────────────┘

User (Supplier)
    │
    ▼
┌─────────────────────────────────────────────────────────────────────────────────────┐
│ 1. SUPPLY COLLATERAL (Normal Supply Position)                                      │
│                                                                                     │
│ User → FluidMoneyMarket.operate(                                                   │
│           nftId: 0,                    // Create new NFT                           │
│           positionIndex: 0,            // Create new position                      │
│           actionData: {                                                             │
│               positionType: 1,         // NORMAL_SUPPLY_POSITION_TYPE             │
│               tokenIndex: X,           // Token to supply                          │
│               amount: 10000e18,        // Amount to supply                         │
│               mode: 1                  // Interest bearing mode                    │
│           }                                                                         │
│       )                                                                             │
│                                                                                     │
│ INTERNAL FLOW:                                                                      │
│ ├─ MoneyMarket._handleMsgDetails() → Sets _msgSender, _msgValue                   │
│ ├─ delegatecall OPERATE_MODULE_IMPLEMENTATION                                      │
│ │   ├─ mint() → Create new NFT for user                                           │
│ │   ├─ _createPosition() → Add supply position to NFT                             │
│ │   └─ LIQUIDITY.operate(token, amount, 0, address(0), user, callbackData)        │
│ │       └─ liquidityCallback() → Transfer tokens to Liquidity                     │
│ │           └─ SafeTransfer.safeTransferFrom(token, user, LIQUIDITY, amount)      │
│ ├─ _checkHf(nftId, IS_OPERATE) → Validate health factor (always passes for supply)│
│ └─ Return (nftId, positionIndex)                                                   │
│                                                                                     │
│ CONTRACTS INTERACTED:                                                               │
│ • FluidMoneyMarket (main entry)                                                    │
│ • FluidLiquidity (token supply)                                                    │
│ • OperateModule (position management)                                              │
│                                                                                     │
│ FUNCTIONS CALLED:                                                                   │
│ • MoneyMarket: operate(), liquidityCallback()                                      │
│ • Liquidity: operate()                                                             │
│ • OperateModule: mint(), _createPosition()                                         │
│ • Libraries: SafeTransfer                                                          │
└─────────────────────────────────────────────────────────────────────────────────────┘

┌─────────────────────────────────────────────────────────────────────────────────────┐
│ 2. WITHDRAW COLLATERAL                                                              │
│                                                                                     │
│ User → FluidMoneyMarket.operate(                                                   │
│           nftId: existingNftId,        // Existing NFT                             │
│           positionIndex: existingPos,  // Existing supply position                 │
│           actionData: {                                                             │
│               action: "WITHDRAW",      // Withdraw action                          │
│               amount: 5000e18,         // Amount to withdraw                       │
│           }                                                                         │
│       )                                                                             │
│                                                                                     │
│ INTERNAL FLOW:                                                                      │
│ ├─ _processAction() → Process withdrawal                                           │
│ ├─ LIQUIDITY.operate(token, 0, -amount, user, address(0), callbackData)           │
│ ├─ _checkHf(nftId, IS_OPERATE) → Ensure health factor remains > 1.0              │
│ └─ Transfer withdrawn tokens to user                                               │
│                                                                                     │
│ RESULT: User receives withdrawn tokens, position amount reduced                     │
└─────────────────────────────────────────────────────────────────────────────────────┘

┌─────────────────────────────────────────────────────────────────────────────────────┐
│ 3. ADD TO EXISTING SUPPLY POSITION                                                 │
│                                                                                     │
│ User → FluidMoneyMarket.operate(                                                   │
│           nftId: existingNftId,        // Existing NFT                             │
│           positionIndex: existingPos,  // Existing supply position                 │
│           actionData: {                                                             │
│               action: "SUPPLY",        // Supply more                              │
│               amount: 2000e18,         // Additional amount                        │
│           }                                                                         │
│       )                                                                             │
│                                                                                     │
│ RESULT: Existing supply position amount increased                                   │
└─────────────────────────────────────────────────────────────────────────────────────┘
```

### 4. BORROWERS - Debt Position Creators

```
┌─────────────────────────────────────────────────────────────────────────────────────┐
│                              BORROWER FLOW                                         │
└─────────────────────────────────────────────────────────────────────────────────────┘

User (Borrower)
    │
    ▼
┌─────────────────────────────────────────────────────────────────────────────────────┐
│ 1. BORROW AGAINST COLLATERAL (Normal Borrow Position)                              │
│                                                                                     │
│ Prerequisites: User must have existing supply position(s) as collateral            │
│                                                                                     │
│ User → FluidMoneyMarket.operate(                                                   │
│           nftId: existingNftId,        // NFT with collateral positions            │
│           positionIndex: 0,            // Create new borrow position               │
│           actionData: {                                                             │
│               positionType: 2,         // NORMAL_BORROW_POSITION_TYPE             │
│               tokenIndex: Y,           // Token to borrow (different from collateral)│
│               amount: 5000e6,          // Amount to borrow                         │
│               mode: 1                  // Interest bearing mode                    │
│           }                                                                         │
│       )                                                                             │
│                                                                                     │
│ INTERNAL FLOW:                                                                      │
│ ├─ MoneyMarket._handleMsgDetails() → Sets _msgSender, _msgValue                   │
│ ├─ delegatecall OPERATE_MODULE_IMPLEMENTATION                                      │
│ │   ├─ _createPosition() → Add borrow position to existing NFT                    │
│ │   ├─ _validateDebtForEmode() → Check token allowed as debt in current emode     │
│ │   └─ LIQUIDITY.operate(token, 0, amount, user, address(0), callbackData)        │
│ │       └─ Transfer borrowed tokens to user                                        │
│ ├─ _checkHf(nftId, IS_OPERATE) → Validate health factor > 1.0                    │
│ │   ├─ Calculate total collateral value (all supply positions)                    │
│ │   ├─ Calculate total debt value (all borrow positions)                          │
│ │   ├─ Apply collateral factors and liquidation thresholds                        │
│ │   └─ Ensure HF = collateralValue / debtValue > 1.0                             │
│ └─ Return (nftId, positionIndex)                                                   │
│                                                                                     │
│ CONTRACTS INTERACTED:                                                               │
│ • FluidMoneyMarket (main entry)                                                    │
│ • FluidLiquidity (token borrow)                                                    │
│ • Oracle (price feeds for HF calculation)                                          │
│ • OperateModule (position management)                                              │
│                                                                                     │
│ FUNCTIONS CALLED:                                                                   │
│ • MoneyMarket: operate(), _checkHf()                                               │
│ • Liquidity: operate()                                                             │
│ • OperateModule: _createPosition(), _validateDebtForEmode()                        │
│ • Oracle: getPrice() (via HF calculation)                                          │
└─────────────────────────────────────────────────────────────────────────────────────┘

┌─────────────────────────────────────────────────────────────────────────────────────┐
│ 2. PAYBACK DEBT                                                                     │
│                                                                                     │
│ User → FluidMoneyMarket.operate(                                                   │
│           nftId: existingNftId,        // NFT with borrow position                 │
│           positionIndex: existingPos,  // Existing borrow position                 │
│           actionData: {                                                             │
│               action: "PAYBACK",       // Payback action                           │
│               amount: 2000e6,          // Amount to payback                        │
│           }                                                                         │
│       )                                                                             │
│                                                                                     │
│ INTERNAL FLOW:                                                                      │
│ ├─ _processAction() → Process payback                                              │
│ ├─ LIQUIDITY.operate(token, 0, -amount, address(0), user, callbackData)           │
│ │   └─ liquidityCallback() → Transfer tokens from user to Liquidity               │
│ ├─ _checkHf(nftId, IS_OPERATE) → Health factor improves                           │
│ └─ Update position debt amount                                                     │
│                                                                                     │
│ RESULT: Debt position reduced, health factor improved                              │
└─────────────────────────────────────────────────────────────────────────────────────┘

┌─────────────────────────────────────────────────────────────────────────────────────┐
│ 3. BORROW MORE FROM EXISTING POSITION                                               │
│                                                                                     │
│ User → FluidMoneyMarket.operate(                                                   │
│           nftId: existingNftId,        // NFT with borrow position                 │
│           positionIndex: existingPos,  // Existing borrow position                 │
│           actionData: {                                                             │
│               action: "BORROW",        // Borrow more                              │
│               amount: 1000e6,          // Additional amount                        │
│           }                                                                         │
│       )                                                                             │
│                                                                                     │
│ INTERNAL FLOW:                                                                      │
│ ├─ _processAction() → Process additional borrow                                    │
│ ├─ LIQUIDITY.operate() → Borrow additional tokens                                  │
│ ├─ _checkHf(nftId, IS_OPERATE) → Ensure HF still > 1.0 after additional debt     │
│ └─ Update position debt amount                                                     │
│                                                                                     │
│ RESULT: More debt, user receives additional tokens                                 │
└─────────────────────────────────────────────────────────────────────────────────────┘
```

### 5. LIQUIDATORS - Position Liquidation Executors

```
┌─────────────────────────────────────────────────────────────────────────────────────┐
│                              LIQUIDATOR FLOW                                       │
└─────────────────────────────────────────────────────────────────────────────────────┘

Liquidator
    │
    ▼
┌─────────────────────────────────────────────────────────────────────────────────────┐
│ 1. LIQUIDATE UNHEALTHY POSITION                                                    │
│                                                                                     │
│ Prerequisites: Target NFT must have health factor < HF_LIMIT_FOR_LIQUIDATION       │
│                                                                                     │
│ Liquidator → FluidMoneyMarket.liquidate(                                           │
│                 LiquidateParams {                                                   │
│                     nftId: targetNftId,        // Unhealthy NFT to liquidate       │
│                     liquidateData: [           // Array of liquidation actions     │
│                         {                                                           │
│                             supplyPositionIndex: 1,    // Collateral to seize     │
│                             borrowPositionIndex: 2,    // Debt to payback         │
│                             supplyAmount: 8000e18,     // Collateral amount       │
│                             borrowAmount: 5000e6,      // Debt amount to payback  │
│                             withdrawTo: liquidatorAddr  // Receive seized collateral│
│                         }                                                           │
│                     ]                                                               │
│                 }                                                                   │
│             )                                                                       │
│                                                                                     │
│ INTERNAL FLOW:                                                                      │
│ ├─ MoneyMarket._handleMsgDetails() → Sets _msgSender, _msgValue                   │
│ ├─ delegatecall LIQUIDATE_MODULE_IMPLEMENTATION                                    │
│ │   ├─ _checkHf(nftId, IS_LIQUIDATE) → Verify HF < liquidation threshold         │
│ │   │   ├─ Calculate current health factor                                         │
│ │   │   └─ Revert if HF >= HF_LIMIT_FOR_LIQUIDATION                              │
│ │   ├─ For each liquidateData entry:                                              │
│ │   │   ├─ _validateLiquidation() → Check amounts and positions                   │
│ │   │   ├─ Calculate liquidation penalty (e.g., 5% bonus for liquidator)         │
│ │   │   ├─ LIQUIDITY.operate() → Payback debt position                            │
│ │   │   │   └─ liquidityCallback() → Transfer debt tokens from liquidator        │
│ │   │   ├─ LIQUIDITY.operate() → Withdraw collateral                              │
│ │   │   │   └─ Transfer seized collateral to liquidator                           │
│ │   │   ├─ Update position amounts (reduce debt, reduce collateral)               │
│ │   │   └─ Apply liquidation penalty to seized amount                             │
│ │   └─ _checkHf(nftId, IS_LIQUIDATE) → Verify HF improved but may still be < 1.0 │
│ └─ Return payback and withdraw data arrays                                         │
│                                                                                     │
│ CONTRACTS INTERACTED:                                                               │
│ • FluidMoneyMarket (main entry)                                                    │
│ • FluidLiquidity (debt payback, collateral seizure)                               │
│ • Oracle (price feeds for HF calculation)                                          │
│ • LiquidateModule (liquidation logic)                                              │
│                                                                                     │
│ FUNCTIONS CALLED:                                                                   │
│ • MoneyMarket: liquidate(), liquidityCallback(), _checkHf()                        │
│ • Liquidity: operate()                                                             │
│ • LiquidateModule: _validateLiquidation(), _calculateLiquidationPenalty()          │
│ • Oracle: getPrice() (via HF calculation)                                          │
│                                                                                     │
│ LIQUIDATION MECHANICS:                                                              │
│ • Liquidator pays back portion of borrower's debt                                  │
│ • Liquidator receives borrower's collateral + liquidation penalty                  │
│ • Penalty typically 5-10% bonus on seized collateral value                        │
│ • Position health factor must improve (but may still be < 1.0)                    │
│ • Multiple liquidations may be needed to fully restore health                      │
└─────────────────────────────────────────────────────────────────────────────────────┘

┌─────────────────────────────────────────────────────────────────────────────────────┐
│ 2. LIQUIDATE D3/D4 POSITIONS                                                       │
│                                                                                     │
│ Liquidator → FluidMoneyMarket.liquidate(                                           │
│                 LiquidateParams {                                                   │
│                     nftId: targetNftId,                                             │
│                     liquidateData: [                                                │
│                         {                                                           │
│                             supplyPositionIndex: 0,    // Not used for D3/D4      │
│                             borrowPositionIndex: 3,    // D3/D4 position index    │
│                             supplyAmount: 0,           // Not used                 │
│                             borrowAmount: 0,           // Calculated internally    │
│                             withdrawTo: liquidatorAddr                              │
│                         }                                                           │
│                     ]                                                               │
│                 }                                                                   │
│             )                                                                       │
│                                                                                     │
│ INTERNAL FLOW:                                                                      │
│ ├─ For D3/D4 positions, liquidation involves:                                     │
│ │   ├─ DEX_V2.startOperation() → Close position                                   │
│ │   ├─ Remove liquidity from tick range                                           │
│ │   ├─ Collect fees and convert to base tokens                                    │
│ │   ├─ Apply liquidation penalty                                                  │
│ │   └─ Transfer net proceeds to liquidator                                        │
│ └─ Complex interaction between MoneyMarket, DexV2, and Liquidity                  │
│                                                                                     │
│ RESULT: D3/D4 position closed, liquidator receives proceeds with penalty bonus     │
└─────────────────────────────────────────────────────────────────────────────────────┘
```

### 6. EFFICIENCY MODE (EMODE) USERS

```
┌─────────────────────────────────────────────────────────────────────────────────────┐
│                              EMODE USER FLOW                                       │
└─────────────────────────────────────────────────────────────────────────────────────┘

User
    │
    ▼
┌─────────────────────────────────────────────────────────────────────────────────────┐
│ 1. CHANGE EFFICIENCY MODE                                                           │
│                                                                                     │
│ User → FluidMoneyMarket.changeEmode(                                               │
│           nftId: existingNftId,        // NFT to change emode for                  │
│           newEmode: 2                  // New efficiency mode (e.g., stablecoin mode)│
│       )                                                                             │
│                                                                                     │
│ INTERNAL FLOW:                                                                      │
│ ├─ MoneyMarket._handleMsgDetails() → Sets _msgSender, _msgValue                   │
│ ├─ Validate caller is NFT owner                                                    │
│ ├─ Get current emode from NFT config                                              │
│ ├─ Validate new emode exists and is different                                     │
│ ├─ For each position in NFT:                                                       │
│ │   ├─ For supply positions: Check collateral class unchanged                     │
│ │   ├─ For borrow positions: Check debt class unchanged + validate debt allowed   │
│ │   ├─ For D3 positions: Check both token collateral classes unchanged           │
│ │   └─ For D4 positions: Check both token debt+collateral classes unchanged      │
│ ├─ Update NFT config with new emode                                               │
│ ├─ _checkHf(nftId, IS_EMODE_CHANGE) → Validate health factor in new emode        │
│ │   ├─ Use new emode's collateral factors                                         │
│ │   ├─ Use new emode's liquidation thresholds                                     │
│ │   └─ Ensure HF > 1.0 with new parameters                                       │
│ └─ Emit EmodeChanged event                                                         │
│                                                                                     │
│ EMODE BENEFITS:                                                                     │
│ • Higher collateral factors for correlated assets                                  │
│ • Lower liquidation thresholds (higher leverage)                                   │
│ • Restricted debt tokens (risk isolation)                                          │
│ • Custom liquidation penalties                                                     │
│                                                                                     │
│ EXAMPLE EMODES:                                                                     │
│ • NO_EMODE (0): Default mode, standard parameters                                  │
│ • STABLECOIN_EMODE (1): High CF for USD stablecoins                               │
│ • ETH_EMODE (2): High CF for ETH derivatives (wstETH, rETH, etc.)                 │
│ • BTC_EMODE (3): High CF for BTC derivatives (wBTC, tBTC, etc.)                   │
└─────────────────────────────────────────────────────────────────────────────────────┘
```

### 7. ADMIN OPERATIONS

```
┌─────────────────────────────────────────────────────────────────────────────────────┐
│                              ADMIN FLOW                                            │
└─────────────────────────────────────────────────────────────────────────────────────┘

Admin/Governance
    │
    ▼
┌─────────────────────────────────────────────────────────────────────────────────────┐
│ 1. LIST NEW TOKEN                                                                  │
│                                                                                     │
│ Admin → FluidMoneyMarket.listToken(                                                │
│            tokenAddress: 0x123...,     // New token to list                       │
│            collateralClass: 1,         // Collateral class (0-7)                  │
│            debtClass: 1,               // Debt class (0-7)                        │
│            collateralFactor: 8000,     // 80% collateral factor                   │
│            liquidationThreshold: 8500, // 85% liquidation threshold               │
│            liquidationPenalty: 500     // 5% liquidation penalty                  │
│        )                                                                            │
│                                                                                     │
│ INTERNAL FLOW:                                                                      │
│ ├─ Validate caller is authorized (governance or auth)                             │
│ ├─ Validate token not already listed                                              │
│ ├─ Assign new token index                                                         │
│ ├─ Store token configuration in _tokenConfigs[NO_EMODE][tokenIndex]               │
│ ├─ Update total tokens count                                                       │
│ └─ Emit TokenListed event                                                          │
└─────────────────────────────────────────────────────────────────────────────────────┘

┌─────────────────────────────────────────────────────────────────────────────────────┐
│ 2. CREATE NEW EFFICIENCY MODE                                                      │
│                                                                                     │
│ Admin → FluidMoneyMarket.listEmode(                                                │
│            tokenConfigs: [             // Custom configs for each token           │
│                {                                                                   │
│                    tokenIndex: 1,                                                  │
│                    collateralClass: 1,                                             │
│                    debtClass: 1,                                                   │
│                    collateralFactor: 9000,  // Higher CF for correlated assets    │
│                    liquidationThreshold: 9200,                                     │
│                    liquidationPenalty: 300  // Lower penalty                      │
│                },                                                                  │
│                // ... more token configs                                           │
│            ],                                                                      │
│            debtTokens: [1, 2, 3]       // Allowed debt token indices             │
│        )                                                                            │
│                                                                                     │
│ INTERNAL FLOW:                                                                      │
│ ├─ Validate caller is authorized                                                   │
│ ├─ Assign new emode index                                                         │
│ ├─ Store token configs in _tokenConfigs[emodeIndex][tokenIndex]                   │
│ ├─ Store debt allowances in _emodeMap[emodeIndex]                                 │
│ ├─ Update total emodes count                                                       │
│ └─ Emit EmodeCreated event                                                         │
└─────────────────────────────────────────────────────────────────────────────────────┘

┌─────────────────────────────────────────────────────────────────────────────────────┐
│ 3. UPDATE ORACLE                                                                   │
│                                                                                     │
│ Admin → FluidMoneyMarket.updateOracle(newOracleAddress)                            │
│                                                                                     │
│ INTERNAL FLOW:                                                                      │
│ ├─ Validate caller is governance                                                   │
│ ├─ Validate new oracle is contract                                                │
│ ├─ Update oracle address in _moneyMarketVariables                                 │
│ └─ Emit OracleUpdated event                                                        │
└─────────────────────────────────────────────────────────────────────────────────────┘

┌─────────────────────────────────────────────────────────────────────────────────────┐
│ 4. DEXV2 ADMIN OPERATIONS                                                          │
│                                                                                     │
│ Admin → FluidDexV2.updateAuth(authAddress, true)                                   │
│ Admin → FluidDexV2.updateDexTypeToAdminImplementation(3, 1, newImplementation)     │
│ Admin → FluidDexV2.addOrRemoveTokens(tokenAddress, seedAmount)                     │
│ Admin → FluidDexV2.rebalance(tokenAddress)                                         │
│ Admin → FluidDexV2.upgradeTo(newImplementation)                                    │
│                                                                                     │
│ FUNCTIONS:                                                                          │
│ • updateAuth: Grant/revoke authorization                                           │
│ • updateDexTypeToAdminImplementation: Register new D3/D4 modules                   │
│ • addOrRemoveTokens: Seed liquidity or withdraw excess                            │
│ • rebalance: Sync unaccounted amounts with Liquidity layer                        │
│ • upgradeTo: UUPS proxy upgrade                                                    │
└─────────────────────────────────────────────────────────────────────────────────────┘
```

---

## Complete Contract Interaction Summary

### Core Contract Functions by User Type:

**FluidMoneyMarket (Entry Point for Most Users):**
- `operate(nftId, positionIndex, actionData)` - Create/modify positions
- `liquidate(LiquidateParams)` - Liquidate unhealthy positions  
- `changeEmode(nftId, newEmode)` - Switch efficiency modes
- `liquidityCallback(token, amount, data)` - Receive Liquidity callbacks
- `dexCallback(token, to, amount)` - Receive DexV2 callbacks
- `startOperationCallback(data)` - Receive DexV2 operation callbacks

**FluidDexV2 (DEX Operations):**
- `startOperation(data)` - Wrap operations in atomic transaction
- `operate(dexType, implementationId, data)` - Route to D3/D4 modules
- `settle(token, supply, borrow, store, to, isCallback)` - Settle token transfers
- `operateAdmin(dexType, implementationId, data)` - Admin operations

**FluidLiquidity (Core Layer):**
- `operate(token, supplyAmount, borrowAmount, withdrawTo, borrowTo, callbackData)` - Core token operations
- Called internally by MoneyMarket and DexV2, not directly by users

### Library Functions Used Throughout:

**OperationControl (operationControl.sol):**
- `activateOperation()` - Set operation active flag
- `deactivateOperation()` - Clear operation active flag  
- `isOperationActive()` - Check operation status

**PendingTransfers (pendingTransfers.sol):**
- `setPendingSupply/Borrow(user, token, amount)` - Set pending amounts
- `addPendingSupply/Borrow(user, token, amount)` - Add to pending amounts
- `getPendingSupply/Borrow(user, token)` - Get pending amounts
- `requireAllPendingTransfersCleared()` - Validate all cleared

**ReentrancyLock (reentrancyLock.sol):**
- `lock()` - Acquire reentrancy protection
- `unlock()` - Release reentrancy protection

**BigMathMinified (bigMathMinified.sol):**
- `toBigNumber(normal, coefficientSize, exponentSize, roundUp)` - Compress for storage
- `fromBigNumber(bigNumber, exponentSize, exponentMask)` - Decompress from storage

### Storage Slot Libraries:

**MoneyMarketSlotsLink (moneyMarketSlotsLink.sol):**
- Defines storage slots and bit positions for Money Market data
- Used by resolvers and external integrations to read state

**DexV2BaseSlotsLink (dexV2BaseSlotsLink.sol):**
- Defines storage slots for DexV2 base contract data
- Includes auth mappings, user balances, admin implementations

**DexV2D3D4CommonSlotsLink (dexV2D3D4CommonSlotsLink.sol):**
- Defines storage slots for D3/D4 pool data
- Includes tick data, position data, reserves, fee configurations

**LiquiditySlotsLink (liquiditySlotsLink.sol):**
- Defines storage slots for Liquidity contract data
- Used for reading exchange prices, rates, total amounts, user positions

---

## Key Architectural Patterns:

1. **Atomic Operations**: All complex operations wrapped in startOperation/callback pattern
2. **Delegatecall Routing**: Modular implementations via delegatecall for upgradeability
3. **Transient Storage**: Operation state and pending transfers stored temporarily
4. **Callback Pattern**: Enables complex multi-step operations while maintaining atomicity
5. **NFT-Based Positions**: Money Market uses NFTs to represent user positions
6. **Bit-Packed Storage**: Efficient storage using stacked uint256 values
7. **BigMath Compression**: Trade precision for storage efficiency
8. **Health Factor Validation**: Continuous monitoring of position health
9. **Efficiency Modes**: Risk isolation through custom token configurations
10. **Reentrancy Protection**: Multiple lock mechanisms for security

This comprehensive flow analysis covers all major user interactions within the specified contract scope, showing the complete journey from user action to contract execution and state changes.