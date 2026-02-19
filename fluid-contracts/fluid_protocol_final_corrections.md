# Fluid Protocol - FINAL CORRECTIONS Based on Codebase Analysis

## CRITICAL FINDINGS FROM ACTUAL CODEBASE

After thorough examination of the actual Fluid Protocol codebase, here are the **DEFINITIVE CORRECTIONS** to the actor analysis document:

---

## ✅ CONFIRMED CORRECT ITEMS

### **1. DexV2 Direct Access - CONFIRMED CORRECT**
**✅ REALITY:** Anyone CAN directly call DexV2 functions

```solidity
// ✅ PUBLIC function - no access restrictions
function startOperation(bytes calldata data_) external returns (bytes memory result_)

// ✅ Can call after startOperation
function operate(uint256 dexType_, uint256 implementationId_, bytes memory data_) external _onlyAfterOperationStarted

// ✅ Can call after startOperation  
function settle(...) external payable _onlyAfterOperationStarted
```

### **2. Health Factor Requirement - CONFIRMED CORRECT**
**✅ REALITY:** HF ≥ 1.0 (greater than or equal to 1.0)

```solidity
function _checkHf(uint256 nftId_, bool isOperate_) internal {
    // CONFIRMED: HF must be >= 1e18 (which is 1.0)
    if (hfInfo_.hf < EIGHTEEN_DECIMALS) revert FluidMoneyMarketError(ErrorTypes.Helpers__HealthFactorFailed);
}
```

### **3. Liquidation Threshold - CONFIRMED CORRECT**
**✅ REALITY:** Can only liquidate positions with HF < 1.0

```solidity
function liquidate(...) external payable returns (...) {
    HfInfo memory hfInfo_ = _getHfInfo(params_.nftId, IS_LIQUIDATE);
    // CONFIRMED: Position must be unhealthy (HF < 1.0) to liquidate
    if (hfInfo_.hf >= EIGHTEEN_DECIMALS) revert FluidMoneyMarketError(ErrorTypes.LiquidateModule__NotLiquidatable);
}
```

---

## ❌ MAJOR CORRECTIONS NEEDED

### **1. PAUSE FUNCTIONALITY - DOCUMENT IS WRONG**

**❌ Document Claims:**
- "Emergency pause protocol" functions exist in main contracts
- Guardians can call `emergencyPause()` 
- Admins can call `pause()` and `unpause()`

**✅ ACTUAL REALITY:**
- **NO global protocol pause** exists in MoneyMarket main contract
- **NO global protocol pause** exists in DexV2 main contract
- **ONLY pool-specific pause** exists in DEX admin modules

**What Actually Exists:**
```solidity
// In DexV2 admin modules ONLY - pool-specific pause
function pauseSwap(DexKey memory dexKey_) public _onlyDelegateCall
function unpauseSwap(DexKey memory dexKey_) public _onlyDelegateCall
function pauseUser(DexKey memory dexKey_, address user_) public _onlyDelegateCall
function unpauseUser(DexKey memory dexKey_, address user_) public _onlyDelegateCall
```

**CORRECTION NEEDED:**
- Remove all references to `emergencyPause()` in main contracts
- Remove Guardian pause capabilities
- Update to reflect only pool-specific and user-specific pause in DEX admin modules

### **2. ADMIN FUNCTIONS - PARTIALLY WRONG**

**❌ Document Claims:**
```solidity
// ❌ These functions DON'T EXIST in main contracts
pause() external _onlyAuth
unpause() external _onlyAuth
emergencyPause() external _onlyGuardian
```

**✅ ACTUAL ADMIN FUNCTIONS in MoneyMarket:**
```solidity
// ✅ These are the REAL admin functions (via fallback)
updateAuth(address auth_, bool isAuth_) external _onlyDelegateCall _onlyGovernance
upgradeTo(address newImplementation_) external _onlyDelegateCall _onlyGovernance
updateOracle(address newOracle_) external _onlyDelegateCall
updateMaxPositionsPerNFT(uint256 newMaxPositions_) external _onlyDelegateCall
updateMinNormalizedCollateralValue(uint256 newMinNormalizedCollateralValue_) external _onlyDelegateCall
updateHfLimitForLiquidation(uint256 newHfLimit_) external _onlyDelegateCall
addDebtToEmode(uint256 emode_, address token_) external _onlyDelegateCall
removeDebtFromEmode(uint256 emode_, address token_) external _onlyDelegateCall
updateCollateralFactor(uint256 emode_, address token_, uint256 newCollateralFactor_) external _onlyDelegateCall
updateLiquidationPenalty(uint256 emode_, address token_, uint256 newLiquidationPenalty_) external _onlyDelegateCall
updateTokenSupplyCap(address token_, uint256 maxSupplyCap_) external _onlyDelegateCall
updateTokenDebtCap(address token_, uint256 maxDebtCap_) external _onlyDelegateCall
```

### **3. GUARDIAN ROLE - DOCUMENT IS WRONG**

**❌ Document Claims:**
- Guardians exist as separate role
- Guardians can call emergency pause functions

**✅ ACTUAL REALITY:**
- **NO Guardian role** found in main MoneyMarket contract
- **NO Guardian role** found in main DexV2 contract
- **NO emergency pause functions** in main contracts

**CORRECTION NEEDED:**
- Remove entire Guardian section from main contract analysis
- Guardians may exist in other parts of protocol but NOT in MoneyMarket/DexV2 main contracts

### **4. MISSING FUNCTIONS - DOCUMENT INCOMPLETE**

**❌ Document Missing:**
The document doesn't include several important admin functions that actually exist:

```solidity
// ✅ MISSING from document - these exist in MoneyMarket admin
updateMaxPositionsPerNFT(uint256 newMaxPositions_)
updateMinNormalizedCollateralValue(uint256 newMinNormalizedCollateralValue_)
updateHfLimitForLiquidation(uint256 newHfLimit_)
updateTokenSupplyCap(address token_, uint256 maxSupplyCap_)
updateTokenDebtCap(address token_, uint256 maxDebtCap_)
```

---

## 🔧 REQUIRED CORRECTIONS TO DOCUMENT

### **1. Remove These Incorrect Functions:**

**From DexV2 Admin Functions:**
```solidity
// ❌ REMOVE - these don't exist
emergencyPause() external _onlyGuardian
```

**From MoneyMarket Admin Functions:**
```solidity
// ❌ REMOVE - these don't exist  
pause() external _onlyAuth
unpause() external _onlyAuth
emergencyPause() external _onlyGuardian
```

### **2. Add These Missing Functions:**

**To MoneyMarket Admin Functions:**
```solidity
// ✅ ADD - these actually exist
updateMaxPositionsPerNFT(uint256 newMaxPositions_) external _onlyDelegateCall
updateMinNormalizedCollateralValue(uint256 newMinNormalizedCollateralValue_) external _onlyDelegateCall  
updateHfLimitForLiquidation(uint256 newHfLimit_) external _onlyDelegateCall
updateTokenSupplyCap(address token_, uint256 maxSupplyCap_) external _onlyDelegateCall
updateTokenDebtCap(address token_, uint256 maxDebtCap_) external _onlyDelegateCall
```

### **3. Remove Guardian Section:**
- Delete entire "GUARDIANS - Emergency Response" section
- Remove Guardian columns from access matrices
- Remove Guardian references from restrictions

### **4. Update Pause Descriptions:**
- Change from "global protocol pause" to "pool-specific pause in DEX admin modules"
- Update admin capabilities to reflect actual pause scope

---

## 📊 CORRECTED ACCESS MATRICES

### **DexV2 Contract - CORRECTED Function Access:**

| Function | LPs | Traders | Suppliers | Borrowers | Liquidators | Admins | Flash Loan Users |
|----------|-----|---------|-----------|-----------|-------------|--------|------------------|
| `startOperation()` | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ |
| `operate()` | ✅* | ✅* | ✅* | ✅* | ✅* | ✅ | ✅* |
| `settle()` | ✅* | ✅* | ✅* | ✅* | ✅* | ✅ | ✅* |
| `operateAdmin()` | ❌ | ❌ | ❌ | ❌ | ❌ | ✅ | ❌ |
| ~~`emergencyPause()`~~ | ~~❌~~ | ~~❌~~ | ~~❌~~ | ~~❌~~ | ~~❌~~ | ~~❌~~ | ~~❌~~ |

*Only after calling `startOperation()`  
~~Strikethrough = Function doesn't exist~~

### **MoneyMarket Contract - CORRECTED Function Access:**

| Function | LPs | Traders | Suppliers | Borrowers | Liquidators | Admins | Flash Loan Users |
|----------|-----|---------|-----------|-----------|-------------|--------|------------------|
| `operate()` | ✅ | ❌ | ✅ | ✅ | ❌ | ✅ | ✅ |
| `liquidate()` | ❌ | ❌ | ❌ | ❌ | ✅ | ✅ | ✅ |
| `mint()` | ✅ | ❌ | ✅ | ❌ | ❌ | ✅ | ✅ |
| `changeEmode()` | ✅ | ❌ | ✅ | ✅ | ❌ | ✅ | ❌ |
| `updateOracle()` | ❌ | ❌ | ❌ | ❌ | ❌ | ✅ | ❌ |
| `updateTokenSupplyCap()` | ❌ | ❌ | ❌ | ❌ | ❌ | ✅ | ❌ |
| ~~`pause()`~~ | ~~❌~~ | ~~❌~~ | ~~❌~~ | ~~❌~~ | ~~❌~~ | ~~❌~~ | ~~❌~~ |
| ~~`emergencyPause()`~~ | ~~❌~~ | ~~❌~~ | ~~❌~~ | ~~❌~~ | ~~❌~~ | ~~❌~~ | ~~❌~~ |

~~Strikethrough = Function doesn't exist~~

---

## 📝 SUMMARY OF REQUIRED CHANGES

1. **Remove Guardian role** entirely from main contract analysis
2. **Remove pause functions** that don't exist in main contracts  
3. **Add missing admin functions** that actually exist
4. **Update pause descriptions** to reflect pool-specific scope only
5. **Correct access matrices** to remove non-existent functions
6. **Update actor capabilities** to remove incorrect pause-related abilities

The document needs these corrections to accurately reflect the actual Fluid Protocol implementation rather than assumed functionality.