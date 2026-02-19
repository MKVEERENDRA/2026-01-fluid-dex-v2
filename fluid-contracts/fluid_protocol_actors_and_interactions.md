# Fluid Protocol - Complete Actor Analysis: DexV2 & MoneyMarket

## Overview

This document provides a comprehensive analysis of all actors (users/roles) in the Fluid Protocol, specifically focusing on **DexV2** and **MoneyMarket** contracts, their accessible functions, restrictions, and internal library interactions.

---

## 1. LIQUIDITY PROVIDERS (LPs) - D3/D4 Position Creators

### **Role Description:**
Users who provide concentrated liquidity to DEX pools, creating D3 (smart collateral) or D4 (smart debt) positions.

### **DexV2 Contract Interactions:**

#### **Direct Functions Accessible:**
```solidity
// ❌ CANNOT call directly - must use MoneyMarket as entry point
// DexV2 functions are only accessible through MoneyMarket callbacks
```

#### **Indirect Access via MoneyMarket:**
```solidity
// Through MoneyMarket.operate() → DexV2.startOperation()
startOperation(bytes calldata data_) external returns (bytes memory result_)
operate(uint256 dexType_, uint256 implementationId_, bytes memory data_) external
settle(address token_, int256 supplyAmount_, int256 borrowAmount_, int256 storeAmount_, address to_, bool isCallback_) external payable
```

### **MoneyMarket Contract Interactions:**

#### **Primary Functions:**
```solidity
// ✅ Main entry point for D3/D4 positions
operate(uint256 nftId_, uint256 positionIndex_, bytes calldata actionData_) external payable returns (uint256, uint256)

// ✅ Create new NFT for positions
mint() external returns (uint256 nftId_)

// ✅ Change efficiency mode
changeEmode(uint256 nftId_, uint256 newEmode_) external payable

// ✅ Get position health info
getHfInfo(uint256 nftId_, bool isOperate_) external view returns (uint256 healthFactor_, uint256 collateralValue_, uint256 debtValue_)
```

#### **Callback Functions (Implemented by LP):**
```solidity
// ✅ Must implement for D3/D4 operations
startOperationCallback(bytes calldata data_) external returns (bytes memory)

// ✅ Must implement for token transfers
dexCallback(address token_, address to_, uint256 amount_) external
```

### **Internal Libraries Used:**
- **OperationControl (OC)**: `activateOperation()`, `deactivateOperation()`
- **PendingTransfers (PT)**: `addPendingSupply()`, `addPendingBorrow()`, `setPendingSupply()`
- **MoneyMarketSlotsLink (MSL)**: Storage slot calculations
- **DexV2BaseSlotsLink**: D3/D4 position data access
- **BigMathMinified**: Number compression for storage
- **SafeTransfer**: Secure token transfers

### **Restrictions:**
- ❌ Cannot directly call DexV2 functions
- ❌ Cannot create positions without sufficient collateral (HF > 1.0)
- ❌ Cannot operate during protocol pause
- ❌ Must implement required callback functions
- ✅ Can create multiple D3/D4 positions in single NFT
- ✅ Can modify existing positions (add/remove liquidity)

---

## 2. TRADERS/SWAPPERS - Token Exchange Users

### **Role Description:**
Users who execute token swaps through D3/D4 pools for trading or arbitrage.

### **DexV2 Contract Interactions:**

#### **Direct Functions Accessible:**
```solidity
// ✅ Primary entry point for swaps
startOperation(bytes calldata data_) external returns (bytes memory result_)

// ❌ Cannot call directly - only after startOperation
operate(uint256 dexType_, uint256 implementationId_, bytes memory data_) external _onlyAfterOperationStarted

// ❌ Cannot call directly - only after startOperation  
settle(address token_, int256 supplyAmount_, int256 borrowAmount_, int256 storeAmount_, address to_, bool isCallback_) external payable _onlyAfterOperationStarted
```

#### **Required Callback Implementation:**
```solidity
// ✅ Must implement this interface
interface IDexV2Callbacks {
    function startOperationCallback(bytes calldata data_) external returns (bytes memory result_);
    function dexCallback(address token_, address to_, uint256 amount_) external;
}
```

### **MoneyMarket Contract Interactions:**

#### **Functions Accessible:**
```solidity
// ❌ Traders typically don't interact with MoneyMarket directly
// ❌ MoneyMarket is for position management, not pure trading
```

### **Internal Libraries Used:**
- **OperationControl (OC)**: `activateOperation()`, `deactivateOperation()`, `isOperationActive()`
- **PendingTransfers (PT)**: `addPendingSupply()`, `addPendingBorrow()`, `requireAllPendingTransfersCleared()`
- **DexSlotsLink**: Pool state access
- **TickMath**: Price/tick calculations
- **SafeTransfer**: Token transfer safety

### **Restrictions:**
- ❌ Cannot call `operate()` or `settle()` without active operation
- ❌ Must clear all pending transfers before operation ends
- ❌ Cannot perform nested operations (reentrancy protection)
- ✅ Can perform multi-hop swaps in single transaction
- ✅ Can use flash loans for arbitrage
- ✅ No position ownership required

---

## 3. SUPPLIERS - Normal Supply Position Creators

### **Role Description:**
Users who supply single tokens to earn interest, creating traditional lending positions.

### **DexV2 Contract Interactions:**

#### **Functions Accessible:**
```solidity
// ❌ Suppliers don't interact with DexV2
// ❌ Normal supply positions are handled by Liquidity layer only
```

### **MoneyMarket Contract Interactions:**

#### **Primary Functions:**
```solidity
// ✅ Main function for supply operations
operate(uint256 nftId_, uint256 positionIndex_, bytes calldata actionData_) external payable returns (uint256, uint256)
// actionData format: {positionType: 1, tokenIndex: X, amount: positive, controller: 0x0}

// ✅ Create NFT for positions
mint() external returns (uint256 nftId_)

// ✅ Change efficiency mode for better rates
changeEmode(uint256 nftId_, uint256 newEmode_) external payable

// ✅ Check position health
getHfInfo(uint256 nftId_, bool isOperate_) external view returns (uint256, uint256, uint256)
```

#### **Callback Functions:**
```solidity
// ✅ Called by Liquidity layer for token transfers
liquidityCallback(address token_, uint amount_, bytes calldata data_) external
```

### **Internal Libraries Used:**
- **MoneyMarketSlotsLink (MSL)**: Position data storage
- **LiquidityCalcs**: Interest rate calculations
- **BigMathMinified**: Storage compression
- **SafeTransfer**: Secure token operations
- **LiquiditySlotsLink**: Liquidity layer data access

### **Restrictions:**
- ❌ Cannot supply tokens not listed in protocol
- ❌ Cannot withdraw more than available (withdrawal limits)
- ❌ Must maintain minimum supply amounts
- ✅ Can supply multiple different tokens
- ✅ Earns interest automatically
- ✅ Can use as collateral for borrowing

---

## 4. BORROWERS - Normal Borrow Position Creators

### **Role Description:**
Users who borrow tokens against existing collateral, creating debt positions.

### **DexV2 Contract Interactions:**

#### **Functions Accessible:**
```solidity
// ❌ Borrowers don't interact with DexV2 for normal borrowing
// ❌ Normal borrow positions use Liquidity layer only
```

### **MoneyMarket Contract Interactions:**

#### **Primary Functions:**
```solidity
// ✅ Main function for borrow operations
operate(uint256 nftId_, uint256 positionIndex_, bytes calldata actionData_) external payable returns (uint256, uint256)
// actionData format: {positionType: 2, tokenIndex: Y, amount: positive, controller: 0x0}

// ✅ Check health factor before/after operations
getHfInfo(uint256 nftId_, bool isOperate_) external view returns (uint256, uint256, uint256)

// ✅ Change efficiency mode for better borrowing terms
changeEmode(uint256 nftId_, uint256 newEmode_) external payable
```

#### **Callback Functions:**
```solidity
// ✅ Called for payback operations
liquidityCallback(address token_, uint amount_, bytes calldata data_) external
```

### **Internal Libraries Used:**
- **MoneyMarketSlotsLink (MSL)**: Position management
- **LiquidityCalcs**: Borrow rate calculations
- **BigMathMinified**: Data compression
- **SafeTransfer**: Token safety
- **Oracle integration**: Price feeds for health factor

### **Restrictions:**
- ❌ Cannot borrow without sufficient collateral (HF must stay > 1.0)
- ❌ Cannot borrow tokens not listed in protocol
- ❌ Must have existing supply position as collateral
- ❌ Subject to borrow limits and interest rates
- ✅ Can borrow multiple different tokens
- ✅ Can payback partial or full amounts
- ✅ Can increase collateral to borrow more

---

## 5. LIQUIDATORS - Position Liquidation Specialists

### **Role Description:**
Users who liquidate unhealthy positions to earn liquidation penalties and maintain protocol solvency.

### **DexV2 Contract Interactions:**

#### **Functions Accessible (for D3/D4 liquidations):**
```solidity
// ✅ Used for complex D3/D4 position liquidations
startOperation(bytes calldata data_) external returns (bytes memory result_)
operate(uint256 dexType_, uint256 implementationId_, bytes memory data_) external
settle(address token_, int256 supplyAmount_, int256 borrowAmount_, int256 storeAmount_, address to_, bool isCallback_) external payable
```

### **MoneyMarket Contract Interactions:**

#### **Primary Functions:**
```solidity
// ✅ Main liquidation function
liquidate(LiquidateParams calldata liquidateParams_) external payable returns (LiquidateResult memory)

// ✅ Check which positions are liquidatable
getHfInfo(uint256 nftId_, bool isOperate_) external view returns (uint256, uint256, uint256)

// ✅ Get position details for liquidation analysis
getPositionData(uint256 nftId_, uint256 positionIndex_) external view returns (PositionData memory)
```

#### **Callback Functions:**
```solidity
// ✅ For token transfers during liquidation
liquidityCallback(address token_, uint amount_, bytes calldata data_) external
dexCallback(address token_, address to_, uint256 amount_) external
startOperationCallback(bytes calldata data_) external returns (bytes memory)
```

### **Internal Libraries Used:**
- **MoneyMarketSlotsLink (MSL)**: Position data access
- **LiquidityCalcs**: Liquidation amount calculations
- **BigMathMinified**: Data handling
- **SafeTransfer**: Secure token operations
- **OperationControl (OC)**: For D3/D4 liquidations
- **PendingTransfers (PT)**: Complex liquidation flows

### **Restrictions:**
- ❌ Can only liquidate positions with HF < 1.0
- ❌ Cannot liquidate more than allowed percentage
- ❌ Must improve position health factor after liquidation
- ❌ Subject to liquidation penalties and limits
- ✅ Can liquidate any unhealthy position
- ✅ Earns liquidation penalty as profit
- ✅ Can use flash loans for liquidation capital

---

## 6. ADMINS - Protocol Management

### **Role Description:**
Authorized addresses that can manage protocol parameters, list new tokens, and perform administrative functions.

### **DexV2 Contract Interactions:**

#### **Admin Functions:**
```solidity
// ✅ Update authorized addresses
updateAuth(address auth_, bool isAuth_) external _onlyAuth

// ✅ Update implementation modules
updateDexTypeToAdminImplementation(uint256 dexType_, uint256 implementationId_, address newImplementation_) external _onlyAuth

// ✅ Add/remove tokens from DEX
addOrRemoveTokens(address token_, uint256 seedAmount_) external payable _onlyAuth

// ✅ Rebalance token reserves
rebalance(address token_) external _onlyAuth

// ✅ Upgrade proxy implementation
upgradeTo(address newImplementation_) external _onlyAuth
```

### **MoneyMarket Contract Interactions:**

#### **Admin Functions:**
```solidity
// ✅ List new tokens for positions
listToken(address tokenAddress_, uint256 collateralClass_, uint256 debtClass_, uint256 collateralFactor_, uint256 liquidationThreshold_, uint256 liquidationPenalty_) external _onlyAuth

// ✅ Create efficiency modes
listEmode(TokenConfig[] calldata tokenConfigs_, address[] calldata debtTokens_) external _onlyAuth

// ✅ Update oracle address
updateOracle(address newOracle_) external _onlyAuth

// ✅ Update authorized addresses
updateAuth(address auth_, bool isAuth_) external _onlyAuth

// ✅ Emergency pause protocol
pause() external _onlyAuth
unpause() external _onlyAuth
```

### **Internal Libraries Used:**
- **All libraries** - Admins have access to modify library implementations
- **AdminModuleSlotsLink**: Admin-specific storage
- **MoneyMarketSlotsLink (MSL)**: Protocol configuration
- **DexV2BaseSlotsLink**: DEX configuration

### **Restrictions:**
- ❌ Must be authorized admin address
- ❌ Some functions require timelock delay
- ❌ Cannot break protocol invariants
- ✅ Can pause protocol in emergencies
- ✅ Can upgrade implementations
- ✅ Can modify risk parameters

---

## 7. GUARDIANS - Emergency Response

### **Role Description:**
Special addresses with limited emergency powers to pause protocol during critical situations.

### **DexV2 Contract Interactions:**

#### **Guardian Functions:**
```solidity
// ✅ Emergency pause DEX operations
emergencyPause() external _onlyGuardian

// ❌ Cannot unpause (only admins can unpause)
```

### **MoneyMarket Contract Interactions:**

#### **Guardian Functions:**
```solidity
// ✅ Emergency pause all operations
emergencyPause() external _onlyGuardian

// ❌ Cannot unpause (only admins can unpause)
// ❌ Cannot modify parameters (only pause)
```

### **Internal Libraries Used:**
- **Limited access** - Only pause-related functionality
- **OperationControl (OC)**: Emergency operation blocking

### **Restrictions:**
- ❌ Can only pause, not unpause
- ❌ Cannot modify protocol parameters
- ❌ Cannot access user funds
- ✅ Can act quickly in emergencies
- ✅ Independent of admin multisig delays

---

## 8. ORACLES - Price Feed Providers

### **Role Description:**
Authorized price feed providers that supply asset prices for health factor calculations.

### **DexV2 Contract Interactions:**

#### **Functions Accessible:**
```solidity
// ❌ Oracles don't directly interact with DexV2
// ❌ Price data flows through MoneyMarket oracle integration
```

### **MoneyMarket Contract Interactions:**

#### **Oracle Integration:**
```solidity
// ✅ Called by MoneyMarket for price data
getPrice(address token_) external view returns (uint256 price_)

// ✅ Called for price validation
validatePrice(address token_, uint256 price_) external view returns (bool valid_)
```

### **Internal Libraries Used:**
- **Oracle-specific libraries**: Price validation, aggregation
- **BigMathMinified**: Price data compression
- **SafeMath**: Price calculations

### **Restrictions:**
- ❌ Must be authorized oracle address
- ❌ Prices must pass validation checks
- ❌ Cannot directly affect user positions
- ✅ Critical for protocol health factor calculations
- ✅ Can provide multiple price sources

---

## 9. CONTROLLERS - Position Management Delegates

### **Role Description:**
Authorized addresses that can manage specific positions on behalf of users (for D3/D4 positions).

### **DexV2 Contract Interactions:**

#### **Controller Functions:**
```solidity
// ✅ Manage D3/D4 positions via MoneyMarket callbacks
// Access through startOperationCallback() when authorized
```

### **MoneyMarket Contract Interactions:**

#### **Functions Accessible:**
```solidity
// ✅ Operate on behalf of position owner (if authorized)
operate(uint256 nftId_, uint256 positionIndex_, bytes calldata actionData_) external payable
// Must be set as controller in position data

// ✅ Check positions they control
getPositionData(uint256 nftId_, uint256 positionIndex_) external view returns (PositionData memory)
```

### **Internal Libraries Used:**
- **MoneyMarketSlotsLink (MSL)**: Position authorization checks
- **OperationControl (OC)**: For D3/D4 operations
- **PendingTransfers (PT)**: Complex operations

### **Restrictions:**
- ❌ Must be explicitly authorized by position owner
- ❌ Cannot transfer NFT ownership
- ❌ Subject to same health factor rules
- ✅ Can manage positions automatically
- ✅ Useful for automated strategies

---

## 10. FLASH LOAN USERS - Atomic Capital Users

### **Role Description:**
Sophisticated users who use flash loans for arbitrage, liquidations, or complex strategies.

### **DexV2 Contract Interactions:**

#### **Primary Functions:**
```solidity
// ✅ Main entry for flash loan operations
startOperation(bytes calldata data_) external returns (bytes memory result_)

// ✅ Execute flash loan logic in callback
startOperationCallback(bytes calldata data_) external returns (bytes memory)

// ✅ Settle flash loan repayment
settle(address token_, int256 supplyAmount_, int256 borrowAmount_, int256 storeAmount_, address to_, bool isCallback_) external payable
```

### **MoneyMarket Contract Interactions:**

#### **Functions Accessible:**
```solidity
// ✅ Can be used in flash loan strategies
liquidate(LiquidateParams calldata liquidateParams_) external payable
operate(uint256 nftId_, uint256 positionIndex_, bytes calldata actionData_) external payable
```

### **Internal Libraries Used:**
- **OperationControl (OC)**: Atomic operation management
- **PendingTransfers (PT)**: Complex transfer tracking
- **SafeTransfer**: Secure token handling
- **All calculation libraries**: For strategy optimization

### **Restrictions:**
- ❌ Must repay flash loan + fees in same transaction
- ❌ Must implement callback interface correctly
- ❌ Subject to all protocol safety checks
- ✅ Can combine with any protocol operation
- ✅ Enables capital-efficient strategies
- ✅ No collateral requirements for flash loans

---

## Internal Library Access Matrix

| Actor Type | OperationControl | PendingTransfers | MoneyMarketSlotsLink | DexV2SlotsLink | BigMathMinified | SafeTransfer | LiquidityCalcs |
|------------|------------------|------------------|---------------------|----------------|-----------------|--------------|----------------|
| **LPs (D3/D4)** | ✅ Full | ✅ Full | ✅ Read | ✅ Full | ✅ Read | ✅ Full | ✅ Read |
| **Traders** | ✅ Full | ✅ Full | ❌ None | ✅ Read | ✅ Read | ✅ Full | ❌ None |
| **Suppliers** | ❌ None | ❌ None | ✅ Read | ❌ None | ✅ Read | ✅ Full | ✅ Read |
| **Borrowers** | ❌ None | ❌ None | ✅ Read | ❌ None | ✅ Read | ✅ Full | ✅ Read |
| **Liquidators** | ✅ Full | ✅ Full | ✅ Read | ✅ Read | ✅ Read | ✅ Full | ✅ Read |
| **Admins** | ✅ Full | ✅ Full | ✅ Full | ✅ Full | ✅ Full | ✅ Full | ✅ Full |
| **Guardians** | ✅ Limited | ❌ None | ✅ Limited | ✅ Limited | ❌ None | ❌ None | ❌ None |
| **Oracles** | ❌ None | ❌ None | ❌ None | ❌ None | ✅ Read | ❌ None | ❌ None |
| **Controllers** | ✅ Full | ✅ Full | ✅ Read | ✅ Read | ✅ Read | ✅ Full | ✅ Read |
| **Flash Loan Users** | ✅ Full | ✅ Full | ✅ Read | ✅ Read | ✅ Read | ✅ Full | ✅ Read |

---

## Function Access Summary

### **DexV2 Contract - Function Access by Actor:**

| Function | LPs | Traders | Suppliers | Borrowers | Liquidators | Admins | Guardians | Controllers | Flash Loan |
|----------|-----|---------|-----------|-----------|-------------|--------|-----------|-------------|------------|
| `startOperation()` | ❌* | ✅ | ❌ | ❌ | ✅ | ✅ | ❌ | ❌* | ✅ |
| `operate()` | ❌* | ✅** | ❌ | ❌ | ✅** | ✅ | ❌ | ❌* | ✅** |
| `settle()` | ❌* | ✅** | ❌ | ❌ | ✅** | ✅ | ❌ | ❌* | ✅** |
| `updateAuth()` | ❌ | ❌ | ❌ | ❌ | ❌ | ✅ | ❌ | ❌ | ❌ |
| `emergencyPause()` | ❌ | ❌ | ❌ | ❌ | ❌ | ✅ | ✅ | ❌ | ❌ |

*Via MoneyMarket callback only  
**Only after startOperation()

### **MoneyMarket Contract - Function Access by Actor:**

| Function | LPs | Traders | Suppliers | Borrowers | Liquidators | Admins | Guardians | Controllers | Flash Loan |
|----------|-----|---------|-----------|-----------|-------------|--------|-----------|-------------|------------|
| `operate()` | ✅ | ❌ | ✅ | ✅ | ❌ | ✅ | ❌ | ✅* | ✅ |
| `liquidate()` | ❌ | ❌ | ❌ | ❌ | ✅ | ✅ | ❌ | ❌ | ✅ |
| `mint()` | ✅ | ❌ | ✅ | ❌ | ❌ | ✅ | ❌ | ❌ | ✅ |
| `changeEmode()` | ✅ | ❌ | ✅ | ✅ | ❌ | ✅ | ❌ | ✅* | ❌ |
| `listToken()` | ❌ | ❌ | ❌ | ❌ | ❌ | ✅ | ❌ | ❌ | ❌ |
| `emergencyPause()` | ❌ | ❌ | ❌ | ❌ | ❌ | ✅ | ✅ | ❌ | ❌ |

*If authorized as controller

This comprehensive analysis shows exactly who can interact with what functions in the Fluid Protocol's DexV2 and MoneyMarket contracts, along with their internal library access patterns and restrictions.
---

## DETAILED ACTOR CAPABILITIES (What Users Can Actually Do)

### **1. LIQUIDITY PROVIDERS (LPs) - Complete Capabilities**

#### **What LPs Can Do:**

**Position Management:**
- ✅ **Create D3 positions** (smart collateral) - deposit both tokens into concentrated liquidity ranges
- ✅ **Create D4 positions** (smart debt) - borrow both tokens from concentrated liquidity ranges
- ✅ **Add liquidity** to existing D3/D4 positions to increase their size
- ✅ **Remove liquidity** from existing D3/D4 positions to decrease their size or close them
- ✅ **Modify tick ranges** by creating new positions with different price ranges
- ✅ **Collect fees** earned from traders who swap through their liquidity ranges
- ✅ **Close positions** completely by removing all liquidity

**Trading & Arbitrage:**
- ✅ **Execute swaps** directly through DexV2 for trading or arbitrage
- ✅ **Multi-hop swaps** across multiple D3/D4 pools in single transaction
- ✅ **Flash loan arbitrage** using DexV2's atomic operation pattern
- ✅ **MEV extraction** by front-running or back-running other transactions

**Risk Management:**
- ✅ **Monitor health factors** of their positions in real-time
- ✅ **Change efficiency modes** to get better collateral factors for correlated assets
- ✅ **Rebalance positions** by adjusting liquidity distribution across price ranges
- ✅ **Emergency exit** by quickly removing liquidity if market conditions change

**Advanced Strategies:**
- ✅ **Combine D3 and D4** positions for complex yield farming strategies
- ✅ **Leverage positions** using borrowed funds as collateral for more borrowing
- ✅ **Cross-collateralization** using multiple token types in single NFT
- ✅ **Automated strategies** through controller contracts they authorize

#### **What LPs Cannot Do:**
- ❌ **Update protocol configs** (collateral factors, liquidation thresholds, etc.)
- ❌ **Pause the protocol** or individual users
- ❌ **List new tokens** for trading or lending
- ❌ **Modify oracle prices** or price feed sources
- ❌ **Access admin functions** like upgrading implementations
- ❌ **Liquidate positions** with health factor ≥ 1.0
- ❌ **Create positions** with health factor < 1.0

---

### **2. TRADERS/SWAPPERS - Complete Capabilities**

#### **What Traders Can Do:**

**Basic Trading:**
- ✅ **Spot trading** - swap any token for any other token through D3/D4 pools
- ✅ **Market orders** - execute swaps at current market prices
- ✅ **Limit orders** (via external contracts) - execute swaps when price reaches target
- ✅ **Slippage protection** - set maximum acceptable price impact

**Advanced Trading:**
- ✅ **Multi-hop routing** - swap through multiple pools to get best prices (A→B→C)
- ✅ **Arbitrage trading** - profit from price differences between pools or protocols
- ✅ **Flash loan trading** - borrow tokens, trade, repay in single transaction
- ✅ **MEV strategies** - sandwich attacks, front-running (if profitable)

**Liquidity Interaction:**
- ✅ **Trade against D3 pools** (smart collateral liquidity)
- ✅ **Trade against D4 pools** (smart debt liquidity)
- ✅ **Pay fees to LPs** automatically when trading through their ranges
- ✅ **Access concentrated liquidity** for better price execution

**Risk Management:**
- ✅ **Set price limits** to prevent excessive slippage
- ✅ **Partial fills** - execute trades in smaller chunks
- ✅ **Deadline protection** - ensure trades execute within time limits
- ✅ **Gas optimization** - batch multiple swaps in single transaction

#### **What Traders Cannot Do:**
- ❌ **Create LP positions** (unless they also act as LPs)
- ❌ **Modify pool parameters** like fees or tick spacing
- ❌ **Access protocol admin functions**
- ❌ **Pause trading** or affect other users' positions
- ❌ **Manipulate oracle prices** directly

---

### **3. SUPPLIERS - Complete Capabilities**

#### **What Suppliers Can Do:**

**Basic Supply Operations:**
- ✅ **Deposit tokens** to earn interest from borrowers
- ✅ **Withdraw tokens** (subject to withdrawal limits and availability)
- ✅ **Earn interest** automatically on supplied tokens
- ✅ **Supply multiple tokens** in different positions within same NFT

**Collateral Management:* **What Borrowers Can Do:**

**Basic Borrowing:**
- ✅ **Borrow tokens** against existing collateral
- ✅ **Payback debt** partially or completely
- ✅ **Borrow multiple tokens** using cross-collateralization
- ✅ **Pay interest** on borrowed amounts automatically

**Leverage Strategies:**
- ✅ **Leverage positions** by borrowing and re-supplying same token
- ✅ **Cross-asset leverage** by borrowing different tokens than collateral
- ✅ **Yield farming** with borrowed funds
- ✅ **Arbitrage** using borrowed capital

**Risk Management:**
- ✅ **Monitor health factors** continuously
- ✅ **Add collateral** to improve health factor and avoid liquidation
- ✅ **Payback debt** to reduce liquidation risk
- ✅ **Switch efficiency modes** for better borrowing terms

**Advanced Features:**
- ✅ **Flash loans** for temporary capital without collateral
- ✅ **Refinancing** by paying back expensive debt with cheaper debt
- ✅ **Position optimization** by rebalancing collateral and debt
- ✅ **Automated management** through authorized controller contracts

#### **What Borrowers Cannot Do:**
- ❌ **Borrow without sufficient collateral** (health factor must stay ≥ 1.0)
- ❌ **Avoid liquidation** if health factor drops below 1.0
- ❌ **Borrow more than protocol limits** for specific tokens
- ❌ **Modify interest rates** they pay on debt
- ❌ **Access admin functions** or modify protocol parameters

---

### **5. LIQUIDATORS - Complete Capabilities**

#### **What Liquidators Can Do:**

**Basic Liquidation:**
- ✅ **Liquidate unhealthy positions** (health factor < 1.0)
- ✅ **Earn liquidation penalties** as profit for providing liquidation service
- ✅ **Choose liquidation amounts** (partial or full liquidation)
- ✅ **Liquidate any position type** (normal supply/borrow, D3, D4)

**Advanced Liquidation Strategies:**
- ✅ **Flash loan liquidations** - borrow capital, liquidate, repay, keep profit
- 6. ADMINS - Complete Capabilities**

#### **What Admins Can Do:**

**Protocol Configuration:**
- ✅ **List new tokens** for lending, borrowing, and DEX trading
- ✅ **Update collateral factors** and liquidation thresholds for tokens
- ✅ **Create efficiency modes** with custom risk parameters
- ✅ **Modify liquidation penalties** and incentives
- ✅ **Set borrowing/supply caps** for risk management

**Oracle Management:**
- ✅ **Update oracle addresses** for price feeds
- ✅ **Add new price sources** for better price accuracy
- ✅ **Configure price validation** parameters
- ✅ **Emergency oracle updates** if feeds become unreliable

**Implementation Upgrades:**
- ✅ **Upgrade contract implementations** via proxy patterns
- ✅ **Deploy new modules** for additional functionality
- ✅ **Update implementation addresses** in routing contracts
- ✅ **Test upgrades** on testnets before mainnet deployment

**Risk Management:**
- ✅ **Adjust risk parameters** based on market conditions
- ✅ **Emergency parameter updates** during market stress
- ✅ **Monitor protocol health** and take corrective actions
- ✅ **Coordinate with other protocols** for systemic risk management

**DEX Administration:**
- ✅ **Add/remove tokens** from DEX pools
- ✅ **Update swap fees** for different pool types
- ✅ **Rebalance protocol reserves** between Liquidity and DEX
- ✅ **Configure pool parameters** like tick spacing

#### **What Admins Cannot Do:**
- ❌ **Access user funds** directly (only through protocol mechanisms)
- ❌ **Bypass health factor checks** or safety mechanisms
- ❌ **Make changes without governance approval** (for major changes)
- ❌ **Instantly upgrade** without timelock delays (for security)
- ❌ **Modify user positions** directly without going through protocol

---

### **7. GUARDIANS - Complete Capabilities**

#### **What Guardians Can Do:**

**Emergency Response:**
- ✅ **Emergency pause** protocol operations during critical situations
- ✅ **Respond quickly** to security threats or exploits
- ✅ **Act independently** without waiting for governance votes
- ✅ **Coordinate emergency response** with other protocols

**Monitoring:**
- ✅ **Monitor protocol health** continuously
- ✅ **Watch for unusual activity** or potential exploits
- ✅ **Alert community** about potential issues
- ✅ **Coordinate with security researchers**

#### **What Guardians Cannot Do:**
- ❌ **Unpause the protocol** (only admins can unpause)
- ❌ **Modify protocol parameters** (only pause functionality)
- ❌ **Access user funds** or positions
- ❌ **Make permanent changes** to protocol configuration
- ❌ **Act maliciously** without community oversight

---

### **8. ORACLES - Complete Capabilities**

#### **What Oracles Can Do:**

**Price Provision:**
- ✅ **Provide real-time prices** for all supported tokens
- ✅ **Aggregate multiple price sources** for accuracy
- ✅ **Validate price data** before submission
- ✅ **Handle price edge cases** and market disruptions

**Data Quality:**
- ✅ **Ensure price freshness** with regular updates
- ✅ **Detect price manipulation** attempts
- ✅ **Provide fallback prices** if primary sources fail
- ✅ **Maintain price history** for analysis

#### **What Oracles Cannot Do:**
- ❌ **Directly affect user positions** (only provide price data)
- ❌ **Manipulate prices** maliciously
- ❌ **Access protocol admin functions**
- ❌ **Modify their own authorization** status

---

### **9. CONTROLLERS - Complete Capabilities**

#### **What Controllers Can Do:**

**Automated Management:**
- ✅ **Manage positions automatically** on behalf of users who authorize them
- ✅ **Execute complex strategies** like yield farming or rebalancing
- ✅ **Respond to market conditions** automatically
- ✅ **Optimize positions** for maximum yield or minimum risk

**Strategy Implementation:**
- ✅ **Implement delta-neutral strategies** using D3/D4 positions
- ✅ **Automated liquidation protection** by adding collateral or paying debt
- ✅ **Yield optimization** by moving funds between different opportunities
- ✅ **Risk management** by automatically adjusting position sizes

#### **What Controllers Cannot Do:**
- ❌ **Act without user authorization** for specific positions
- ❌ **Transfer NFT ownership** (only manage positions within NFT)
- ❌ **Override health factor requirements**
- ❌ **Access positions** they're not explicitly authorized for

---

### **10. FLASH LOAN USERS - Complete Capabilities**

#### **What Flash Loan Users Can Do:**

**Arbitrage Strategies:**
- ✅ **Cross-protocol arbitrage** - exploit price differences between protocols
- ✅ **Cross-market arbitrage** - profit from price differences between markets
- ✅ **Liquidation arbitrage** - liquidate positions and immediately trade seized assets
- ✅ **Yield farming arbitrage** - move funds to highest-yield opportunities

**Capital-Efficient Operations:**
- ✅ **Leverage without capital** - use flash loans for temporary leverage
- ✅ **Debt refinancing** - pay off expensive debt with cheaper debt
- ✅ **Position restructuring** - change position composition without capital
- ✅ **Collateral swapping** - change collateral type without closing positions

**Complex Strategies:**
- ✅ **Multi-step operations** - combine multiple DeFi protocols in single transaction
- ✅ **Atomic liquidations** - liquidate and hedge in same transaction
- ✅ **Statistical arbitrage** - exploit temporary price inefficiencies
- ✅ **MEV extraction** - capture maximum extractable value from transactions

#### **What Flash Loan Users Cannot Do:**
- ❌ **Keep borrowed funds** beyond single transaction
- ❌ **Avoid repayment** of flash loan + fees
- ❌ **Use flash loans** for attacks on protocol security
- ❌ **Bypass protocol safety mechanisms** using flash loans

---

## CROSS-ACTOR INTERACTIONS

### **How Actors Interact With Each Other:**

**LPs ↔ Traders:**
- LPs provide liquidity that traders swap against
- Traders pay fees to LPs for using their liquidity
- Both can compete for MEV opportunities

**Suppliers ↔ Borrowers:**
- Suppliers provide funds that borrowers can borrow
- Borrowers pay interest to suppliers
- Both use same collateral/debt infrastructure

**Liquidators ↔ All Position Holders:**
- Liquidators monitor all positions for liquidation opportunities
- Position holders try to avoid liquidation by managing health factors
- Liquidators provide essential service to maintain protocol solvency

**Admins ↔ All Users:**
- Admins set parameters that affect all users' experience
- Users provide feedback on parameter effectiveness
- Admins respond to user needs and market conditions

**Controllers ↔ Position Holders:**
- Position holders authorize controllers to manage their positions
- Controllers implement automated strategies for position holders
- Relationship is opt-in and revocable by position holders

This comprehensive breakdown shows that the Fluid Protocol is designed to support a wide variety of DeFi strategies and use cases, with each actor type having specific capabilities that complement the others in the ecosystem.