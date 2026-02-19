# Fluid Protocol Functions Documentation

This document provides detailed explanations of every function in the Fluid Protocol's DexV2, D3, D4, and MoneyMarket components.

## Table of Contents
1. [DexV2 (Base DEX Protocol)](#dexv2-base-dex-protocol)
2. [D3 (Smart Collateral DEX Type)](#d3-smart-collateral-dex-type)
3. [D4 (Smart Debt DEX Type)](#d4-smart-debt-dex-type)
4. [MoneyMarket (Lending Protocol)](#moneymarket-lending-protocol)

---

## DexV2 (Base DEX Protocol)

### Main Contract: FluidDexV2

#### Core Operation Functions

**`startOperation(bytes calldata data_) → bytes memory result_`**
- **Purpose**: Initiates an atomic multi-step transaction in the DEX protocol
- **What it does**: 
  - Activates the operation state to prevent reentrancy
  - Calls back to the sender's `startOperationCallback` function with the provided data
  - Ensures all pending transfers are cleared before completing
  - Deactivates the operation state
- **Use case**: Required wrapper for all DEX operations to ensure atomicity

**`operate(uint256 dexType_, uint256 implementationId_, bytes memory data_) → bytes memory returnData_`**
- **Purpose**: Routes operations to specific DEX type implementations (D3 or D4)
- **Parameters**:
  - `dexType_`: 3 for D3 (smart collateral), 4 for D4 (smart debt)
  - `implementationId_`: 1=swap module, 2=user module, 3=controller module
  - `data_`: Encoded function call data for the target module
- **What it does**: 
  - Validates the DEX type and implementation ID
  - Routes the call to the appropriate module (D3/D4 swap, user, or controller)
  - Executes the operation via delegatecall
- **Use case**: Central routing for all user operations (swaps, deposits, withdrawals, borrows, paybacks)

**`settle(address token_, int256 supplyAmount_, int256 borrowAmount_, int256 storeAmount_, address to_, bool isCallback_)`**
- **Purpose**: Settles pending token transfers between user and protocol
- **Parameters**:
  - `token_`: Token address to settle
  - `supplyAmount_`: Net supply amount (positive=deposit, negative=withdraw)
  - `borrowAmount_`: Net borrow amount (positive=borrow, negative=payback)
  - `storeAmount_`: Amount to store/unstore in contract
  - `to_`: Recipient for outgoing tokens
  - `isCallback_`: Use dexCallback for transfers instead of transferFrom
- **What it does**:
  - Handles supply operations (deposit/withdraw to/from Liquidity layer)
  - Handles borrow operations (borrow/payback from/to Liquidity layer)
  - Manages contract's stored token balances
  - Optimizes by skipping Liquidity layer when contract has sufficient balance
- **Special features**: Use `type(int128).max/min` to clear entire pending amounts

#### Admin Functions

**`operateAdmin(uint256 dexType_, uint256 implementationId_, bytes memory data_) → bytes memory returnData_`**
- **Purpose**: Routes admin operations to DEX type implementations
- **What it does**: Similar to `operate()` but for admin functions like fee updates, whitelisting
- **Access**: Only callable by authorized addresses (governance/auths)

**`updateAuth(address auth_, bool isAuth_)`**
- **Purpose**: Updates authorization status for an address
- **What it does**: Grants or revokes admin privileges for the specified address
- **Access**: Only governance

**`upgradeTo(address newImplementation_)`**
- **Purpose**: Upgrades the proxy to a new implementation (UUPS pattern)
- **What it does**: 
  - Validates new implementation is a contract
  - Performs UUPS safety checks
  - Updates implementation slot
- **Access**: Only governance

---

## D3 (Smart Collateral DEX Type)

D3 pools use **supply-based exchange prices** and are designed for collateral positions.

### User Module: FluidDexV2D3UserModule

#### Position Management Functions

**`deposit(DepositParams calldata params_) → (uint256, uint256, uint256, uint256, uint256)`**
- **Purpose**: Deposits tokens into a concentrated liquidity position
- **Parameters**:
  - `dexKey`: Pool identifier (token0, token1 addresses)
  - `tickLower/tickUpper`: Price range for the position
  - `positionSalt`: Unique identifier for the position
  - `amount0/amount1`: Desired amounts to deposit
  - `amount0Min/amount1Min`: Minimum amounts to accept
- **What it does**:
  - Converts normal amounts to raw adjusted amounts using supply exchange prices
  - Adds liquidity to the concentrated liquidity position
  - Collects any accrued fees from the position
  - Updates pending supply transfers (user supplies tokens to protocol)
  - Rounds amounts up to ensure protocol advantage
- **Returns**: (actual amount0, actual amount1, fee0 accrued, fee1 accrued, liquidity increase)
- **Access**: Only whitelisted users

**`withdraw(WithdrawParams calldata params_) → (uint256, uint256, uint256, uint256, uint256)`**
- **Purpose**: Withdraws tokens from a concentrated liquidity position
- **Parameters**: Similar to deposit but with withdrawal amounts and minimums
- **What it does**:
  - Removes liquidity from the concentrated liquidity position
  - Collects any accrued fees
  - Converts raw adjusted amounts back to normal amounts
  - Updates pending supply transfers (protocol supplies tokens back to user)
  - Rounds amounts down to ensure protocol advantage
- **Returns**: (actual amount0, actual amount1, fee0 accrued, fee1 accrued, liquidity decrease)
- **Access**: Only whitelisted users

**`initialize(InitializeParams calldata params_) → uint256`**
- **Purpose**: Initializes a new D3 pool with an initial price
- **Parameters**:
  - `dexKey`: Pool identifier
  - `sqrtPriceX96`: Initial price in sqrt format
- **What it does**:
  - Sets up the initial state for a new D3 pool
  - Establishes the starting price for the pool
  - Initializes pool variables and configurations
- **Returns**: Pool ID
- **Access**: Only whitelisted users

### Swap Module: FluidDexV2D3SwapModule

#### Trading Functions

**`swapIn(SwapInParams calldata params_) → (uint256, uint256, uint256)`**
- **Purpose**: Executes a swap with exact input amount
- **Parameters**:
  - `dexKey`: Pool identifier
  - `swap0To1`: Direction (true = token0→token1, false = token1→token0)
  - `amountIn`: Exact input amount
  - `amountOutMin`: Minimum output amount to accept
  - `controllerData`: Additional data for advanced features
- **What it does**:
  - Converts input amount using supply exchange prices
  - Executes the swap through concentrated liquidity math
  - Calculates protocol and LP fees
  - Updates pending supply transfers (user supplies input, protocol supplies output)
  - Rounds amounts to ensure protocol advantage
- **Returns**: (actual output amount, protocol fee, LP fee)

**`swapOut(SwapOutParams calldata params_) → (uint256, uint256, uint256)`**
- **Purpose**: Executes a swap with exact output amount
- **Parameters**: Similar to swapIn but with exact output and maximum input
- **What it does**:
  - Calculates required input amount for desired output
  - Executes the swap through concentrated liquidity math
  - Handles fee calculations and transfers
- **Returns**: (actual input amount, protocol fee, LP fee)

### Admin Module: FluidDexV2D3AdminModule

#### Configuration Functions

**`updateProtocolFee(DexKey calldata dexKey_, bool swap0To1_, uint256 protocolFee_)`**
- **Purpose**: Updates the protocol fee for a specific swap direction in a pool
- **What it does**: Sets the fee percentage that goes to the protocol treasury
- **Access**: Only authorized addresses

**`updateProtocolCutFee(DexKey calldata dexKey_, uint256 protocolCutFee_)`**
- **Purpose**: Updates the protocol cut fee for a pool
- **What it does**: Sets what percentage of total fees the protocol takes
- **Access**: Only authorized addresses

**`updateUserWhitelist(address user_, bool isWhitelisted_)`**
- **Purpose**: Updates whitelist status for a user
- **What it does**: Grants or revokes access to D3 operations for specific users
- **Access**: Only authorized addresses

---

## D4 (Smart Debt DEX Type)

D4 pools use **borrow-based exchange prices** and are designed for debt positions.

### User Module: FluidDexV2D4UserModule

#### Debt Position Functions

**`borrow(BorrowParams calldata params_) → (uint256, uint256, uint256, uint256, uint256)`**
- **Purpose**: Borrows tokens by creating a concentrated liquidity debt position
- **Parameters**:
  - `dexKey`: Pool identifier
  - `tickLower/tickUpper`: Price range for the debt position
  - `positionSalt`: Unique identifier
  - `amount0/amount1`: Desired borrow amounts
  - `amount0Min/amount1Min`: Minimum amounts to accept
- **What it does**:
  - Converts desired borrow amounts using borrow exchange prices
  - Calculates required reserve amounts from debt amounts
  - Creates concentrated liquidity position representing the debt
  - Updates pending borrow transfers (user borrows from protocol)
  - Rounds amounts down to ensure protocol advantage
- **Returns**: (actual amount0, actual amount1, fee0 accrued, fee1 accrued, liquidity increase)
- **Access**: Only whitelisted users

**`payback(PaybackParams calldata params_) → (uint256, uint256, uint256, uint256, uint256)`**
- **Purpose**: Pays back borrowed tokens to reduce debt positions
- **Parameters**: Similar to borrow but for payback amounts
- **What it does**:
  - Removes liquidity from the debt position
  - Calculates actual payback amounts
  - Collects any accrued fees
  - Updates pending borrow transfers (user pays back to protocol)
  - Rounds amounts up to ensure protocol advantage
- **Returns**: (actual amount0, actual amount1, fee0 accrued, fee1 accrued, liquidity decrease)
- **Access**: Only whitelisted users

**`initialize(InitializeParams calldata params_) → uint256`**
- **Purpose**: Initializes a new D4 pool with an initial price
- **What it does**: Sets up initial state for new D4 debt pools
- **Access**: Only whitelisted users

### Swap Module: FluidDexV2D4SwapModule

#### Trading Functions

**`swapIn(SwapInParams calldata params_) → (uint256, uint256, uint256)`**
- **Purpose**: Executes a swap with exact input amount using borrow-based pricing
- **What it does**:
  - Converts input amount using borrow exchange prices
  - Executes swap through concentrated liquidity math
  - Updates pending borrow transfers (user borrows input, protocol borrows output with fees)
  - Fees are supplied back to liquidity layer
- **Key difference from D3**: Uses borrow exchange prices instead of supply prices

**`swapOut(SwapOutParams calldata params_) → (uint256, uint256, uint256)`**
- **Purpose**: Executes a swap with exact output amount using borrow-based pricing
- **What it does**: Similar to D3 swapOut but with borrow exchange price calculations

### Admin Module: FluidDexV2D4AdminModule

Same functions as D3 admin module but for D4 pools:
- `updateProtocolFee()`
- `updateProtocolCutFee()`
- `updateUserWhitelist()`

---

## MoneyMarket (Lending Protocol)

### Main Contract: FluidMoneyMarket

#### Core Position Functions

**`operate(uint256 nftId_, bytes calldata data_) → bytes memory returnData_`**
- **Purpose**: Performs operations on Money Market positions
- **What it does**:
  - Routes to operate module via delegatecall
  - Handles supply, borrow, withdraw, payback operations
  - Manages normal positions and D3/D4 positions
  - Validates NFT ownership and health factors
- **Operations supported**:
  - Create normal supply/borrow positions
  - Supply/withdraw from existing positions
  - Borrow/payback from existing positions
  - Create/manage D3/D4 positions

**`liquidate(uint256 nftId_, bytes calldata data_) → bytes memory returnData_`**
- **Purpose**: Liquidates unhealthy positions
- **What it does**:
  - Routes to liquidate module via delegatecall
  - Checks if position is liquidatable (health factor < 1)
  - Allows liquidators to repay debt and seize collateral
  - Handles partial and full liquidations

**`changeEmode(uint256 nftId_, uint256 newEmode_)`**
- **Purpose**: Changes the emode (efficiency mode) for an NFT position
- **What it does**:
  - Validates caller is NFT owner
  - Checks all positions are compatible with new emode
  - Ensures collateral/debt classes don't change inappropriately
  - Updates NFT configuration with new emode
  - Validates health factor after change
- **Emodes**: Allow different risk parameters for correlated assets

**`mint() → uint256 nftId_`**
- **Purpose**: Mints a new Money Market NFT for the current user
- **What it does**:
  - Creates new ERC721 NFT representing user's position
  - Initializes NFT with default configuration
  - Returns the new NFT ID
- **Access**: Only callable by contract itself (via operate module)

#### Information Functions

**`getHfInfo(uint256 nftId_) → (uint256, uint256, uint256, uint256, uint256, uint256, uint256, uint256)`**
- **Purpose**: Gets health factor and financial metrics for an NFT
- **Returns**:
  - Health factor (scaled by 1e18, <1e18 means liquidatable)
  - Total collateral value
  - Total debt value
  - Available collateral for borrowing
  - Available debt capacity
  - Net value (collateral - debt)
  - Liquidation threshold
  - Current LTV ratio

#### Callback Functions

**`liquidityCallback(address token_, uint amount_, bytes calldata data_)`**
- **Purpose**: Callback from Liquidity layer to transfer tokens from user
- **What it does**:
  - Validates caller is LIQUIDITY contract
  - Validates action identifier for security
  - Transfers tokens from user to LIQUIDITY contract
- **Used for**: Supply and payback operations

**`dexCallback(address token_, address to_, uint256 amount_)`**
- **Purpose**: Callback from DexV2 to transfer tokens from user
- **What it does**:
  - Validates caller is DEX_V2 contract
  - Validates destination address
  - Transfers tokens from user to specified destination
- **Used for**: DEX operations requiring token transfers

**`startOperationCallback(bytes calldata data_) → bytes memory returnData_`**
- **Purpose**: Callback from DexV2 for D3/D4 position operations
- **What it does**:
  - Routes to callback module via delegatecall
  - Handles complex D3/D4 position operations
  - Manages deposit/withdraw/borrow/payback for DEX positions

### Admin Module: FluidMoneyMarketAdminModuleImplementation

#### Governance Functions

**`updateAuth(address auth_, bool isAuth_)`**
- **Purpose**: Updates authorization status for an address
- **Access**: Only governance

**`updateOracle(address oracle_)`**
- **Purpose**: Updates the oracle address for price feeds
- **Access**: Only governance

**`upgradeTo(address newImplementation_)` / `upgradeToAndCall(address newImplementation_, bytes calldata data_)`**
- **Purpose**: UUPS proxy upgrades
- **Access**: Only governance

#### Token Management Functions

**`listToken(address token_, uint256 tokenConfig_)`**
- **Purpose**: Lists a new token with its configuration
- **What it does**:
  - Adds token to the protocol with risk parameters
  - Sets collateral factors, debt ceilings, interest rates
  - Configures oracle settings and liquidation parameters

**`updateCollateralFactor(uint256 tokenIndex_, uint256 collateralFactor_)`**
- **Purpose**: Updates the collateral factor for a token
- **What it does**: Changes how much can be borrowed against the token as collateral

#### Emode Management Functions

**`listEmode(uint256 emodeId_, uint256[] calldata tokenConfigs_)`**
- **Purpose**: Lists a new emode with custom token configurations
- **What it does**:
  - Creates efficiency mode for correlated assets
  - Allows higher LTV ratios for similar assets
  - Sets custom risk parameters per token in the emode

**`addDebtToEmode(uint256 emodeId_, uint256 tokenIndex_)`**
- **Purpose**: Adds a debt token to an existing emode
- **What it does**: Allows the token to be borrowed in the specified emode

**`removeDebtFromEmode(uint256 emodeId_, uint256 tokenIndex_)`**
- **Purpose**: Removes a debt token from an emode
- **What it does**: Prevents the token from being borrowed in the specified emode

---

## Key Concepts

### Exchange Prices
- **D3 (Smart Collateral)**: Uses supply exchange prices from Liquidity layer
- **D4 (Smart Debt)**: Uses borrow exchange prices from Liquidity layer
- **Purpose**: Converts between normal token amounts and protocol's internal accounting

### Concentrated Liquidity
- **Tick System**: Prices are represented as ticks with specific ranges
- **Position Management**: Users can create positions within specific price ranges
- **Fee Collection**: Fees accrue to liquidity providers within active price ranges

### Health Factor
- **Calculation**: Total collateral value / Total debt value
- **Liquidation**: Positions with health factor < 1.0 can be liquidated
- **Safety**: Users should maintain health factor > 1.0 to avoid liquidation

### Pending Transfers
- **Purpose**: Tracks token movements that need to be settled
- **Settlement**: Use `settle()` function to execute actual token transfers
- **Optimization**: Protocol can optimize transfers by using stored balances

This documentation covers all major functions in the Fluid Protocol's DexV2, D3, D4, and MoneyMarket components. Each function is explained in plain English with its purpose, parameters, and behavior.