# Fluid Protocol Invariants, Actors, and Complete Function Reference

## Table of Contents
1. [Protocol Actors](#protocol-actors)
2. [D3 (Smart Collateral) Protocol](#d3-smart-collateral-protocol)
3. [D4 (Smart Debt) Protocol](#d4-smart-debt-protocol)
4. [MoneyMarket Protocol](#moneymarket-protocol)
5. [Complete Admin Functions Reference](#complete-admin-functions-reference)
6. [Controller Module Functions](#controller-module-functions)

---

## Protocol Actors

### DexV2 Base Protocol Actors

**1. Governance**
- **Role**: Ultimate authority over the protocol
- **Powers**: 
  - Upgrade contracts (UUPS proxy upgrades)
  - Update authorization for other addresses
  - Register new DEX type implementations
  - Manage protocol-wide settings
- **Access**: `onlyGovernance` modifier

**2. Authorized Addresses (Auths)**
- **Role**: Operational management and configuration
- **Powers**:
  - Add/remove tokens from DEX contract
  - Rebalance token positions with Liquidity layer
  - Execute admin operations on DEX pools
- **Access**: `onlyAuths` modifier

**3. Pool Controllers**
- **Role**: Manage individual pool parameters
- **Powers**:
  - Update dynamic fee settings
  - Toggle fee fetching mechanisms
  - Configure fee parameters (min, max, decay time)
- **Access**: `_onlyController` modifier (must be dexKey.controller)

**4. Whitelisted Users (D3/D4)**
- **Role**: Authorized liquidity providers for D3/D4 pools
- **Powers**:
  - Initialize new pools
  - Deposit/withdraw (D3) or borrow/payback (D4)
  - Create concentrated liquidity positions
- **Access**: Whitelist check in user modules

**5. Regular Users (Swappers)**
- **Role**: Trade tokens through DEX pools
- **Powers**:
  - Execute swaps (swapIn/swapOut)
  - No special permissions required
- **Access**: Public functions

---

## D3 (Smart Collateral) Protocol

### System Overview
D3 pools use **supply-based exchange prices** and function as collateral positions in the Fluid ecosystem.


### D3 System-Level Invariants

**INV-D3-1: Pool Initialization**
- Once initialized, `sqrtPriceX96 > 0` must always hold
- Pool cannot be re-initialized
- Initial price must be within valid bounds (MIN_SQRT_PRICE_X96 to MAX_SQRT_PRICE_X96)

**INV-D3-2: Operation State Management**
- `startOperation()` must activate operation state
- Operation state must be deactivated before function returns
- No nested operations allowed (operation already active check)
- `operate()` and `settle()` can only be called within active operation

**INV-D3-3: Pending Transfers Cleared**
- All pending supply/borrow transfers must be zero at end of operation
- `requireAllPendingTransfersCleared()` must pass before operation completes
- For all users and all tokens: `pendingSupply == 0 && pendingBorrow == 0`

**INV-D3-4: Reserve Bounds**
- Token reserves must fit within uint128: `reserve0 <= type(uint128).max`
- Token reserves must fit within uint128: `reserve1 <= type(uint128).max`
- Prevents overflow in concentrated liquidity calculations

**INV-D3-5: Price Bounds**
- `sqrtPriceX96 >= 327115581591561469` (MIN_SQRT_PRICE_X96)
- `sqrtPriceX96 <= 19189247130466284822469633870301185392758` (MAX_SQRT_PRICE_X96)
- Corresponds to tick range [-887272, 887272]

**INV-D3-6: Liquidity Non-Negative**
- Total liquidity in pool must be >= 0
- Individual position liquidity must be >= 0
- Removing more liquidity than exists must revert

**INV-D3-7: Conservation of Value**
- Total deposits - total withdrawals ≈ net swap flow (accounting for fees)
- Value locked in pool = sum of all position values
- Fees collected = protocol fees + LP fees

**INV-D3-8: Whitelist Persistence**
- Whitelisted users remain whitelisted throughout operation
- Only admin can modify whitelist
- Whitelist check occurs at operation start

**INV-D3-9: Exchange Price Consistency**
- Supply exchange prices used for all D3 calculations
- Exchange prices fetched from Liquidity layer
- Prices must be > 0 and reasonable

**INV-D3-10: Access Control**
- `operate()` requires active operation
- `settle()` requires active operation
- `operateAdmin()` requires auth/governance
- User operations require whitelist


### D3 Function-Level Invariants

#### `deposit()` Function

**PRE-CONDITIONS:**
- Pool must be initialized (`sqrtPriceX96 > 0`)
- Caller must be whitelisted
- `amount0 > 0` OR `amount1 > 0` (at least one non-zero)
- Amounts must be within valid limits (< X128)
- Operation must be active

**POST-CONDITIONS:**
- Liquidity increased by returned amount
- Actual amounts deposited >= minimum amounts specified
- Pending supply updated: `+amount0` for token0, `+amount1` for token1
- Pending supply reduced by fees: `-feeAccrued0`, `-feeAccrued1`
- Position liquidity increased
- Reserves increased

**INVARIANTS:**
- `actualAmount0 >= amount0Min`
- `actualAmount1 >= amount1Min`
- `liquidityIncrease > 0` if amounts > 0
- Rounding favors protocol (user pays slightly more)

#### `withdraw()` Function

**PRE-CONDITIONS:**
- Pool must be initialized
- Caller must be whitelisted
- Position must have sufficient liquidity
- Operation must be active

**POST-CONDITIONS:**
- Liquidity decreased by specified amount
- Actual amounts withdrawn >= minimum amounts specified
- Pending supply updated: `-amount0` for token0, `-amount1` for token1
- Position liquidity decreased
- Reserves decreased

**INVARIANTS:**
- `actualAmount0 >= amount0Min`
- `actualAmount1 >= amount1Min`
- `liquidityDecrease <= position.liquidity`
- Rounding favors protocol (user receives slightly less)

#### `swapIn()` Function

**PRE-CONDITIONS:**
- Pool must be initialized
- `amountIn > 0` and within limits
- Operation must be active

**POST-CONDITIONS:**
- `amountOut >= amountOutMin`
- Fees deducted from output
- Pending supply updated for both tokens
- Pool price updated based on swap
- Reserves adjusted

**INVARIANTS:**
- `amountOut < amountIn * price` (accounting for fees)
- `protocolFee + lpFee < amountOut`
- Price moves in expected direction
- Slippage protection via `amountOutMin`

#### `swapOut()` Function

**PRE-CONDITIONS:**
- Pool must be initialized
- `amountOut > 0` and within limits
- Operation must be active

**POST-CONDITIONS:**
- `amountIn <= amountInMax`
- Fees included in input
- Pending supply updated for both tokens
- Pool price updated based on swap

**INVARIANTS:**
- `amountIn > amountOut * price` (accounting for fees)
- `amountIn <= amountInMax` (slippage protection)
- Price moves in expected direction


---

## D4 (Smart Debt) Protocol

### System Overview
D4 pools use **borrow-based exchange prices** and function as debt positions in the Fluid ecosystem.

### D4 System-Level Invariants

**INV-D4-1: Pool Initialization**
- Once initialized, `sqrtPriceX96 > 0` must always hold
- Pool cannot be re-initialized
- Initial price must be within valid bounds

**INV-D4-2: Operation State Management**
- Same as D3: operation state must be properly managed
- No nested operations
- `operate()` and `settle()` gated behind active operation

**INV-D4-3: Pending Transfers Cleared**
- All pending supply/borrow transfers must be zero at end of operation
- For all users and all tokens: `pendingSupply == 0 && pendingBorrow == 0`

**INV-D4-4: Reserve and Debt Bounds**
- Token reserves must fit within uint128
- Token debt amounts must fit within uint128
- Prevents overflow in calculations

**INV-D4-5: Price Bounds**
- Same as D3: `sqrtPriceX96` within [MIN_SQRT_PRICE_X96, MAX_SQRT_PRICE_X96]

**INV-D4-6: Debt Consistency**
- Total debt = sum of all position debts
- Debt can only increase through borrows or interest accrual
- Debt can only decrease through paybacks

**INV-D4-7: Reserve-Debt Relationship**
- Reserves calculated from debt amounts using geometric mean price
- `reserve0 = f(debt0, debt1, price)`
- `reserve1 = f(debt0, debt1, price)`
- Relationship must be maintained for concentrated liquidity math

**INV-D4-8: Whitelist Persistence**
- Same as D3: whitelisted users remain whitelisted

**INV-D4-9: Exchange Price Consistency**
- Borrow exchange prices used for all D4 calculations
- Prices must be > 0 and reasonable

**INV-D4-10: Access Control**
- Same as D3: proper access control on all functions

**INV-D4-11: Fee Accounting**
- Fees are borrowed from protocol (increase debt)
- Fees are then supplied back to liquidity layer
- Net effect: protocol earns fees, user pays via increased debt


### D4 Function-Level Invariants

#### `borrow()` Function

**PRE-CONDITIONS:**
- Pool must be initialized
- Caller must be whitelisted
- `amount0 > 0` OR `amount1 > 0`
- Amounts must be within valid limits
- Operation must be active

**POST-CONDITIONS:**
- Debt position created/increased
- Actual amounts borrowed >= minimum amounts specified
- Pending borrow updated: `+amount0` for token0, `+amount1` for token1
- Pending supply reduced by fees (fees supplied back to liquidity)
- Position liquidity increased
- Reserves calculated from debt amounts

**INVARIANTS:**
- `actualAmount0 >= amount0Min`
- `actualAmount1 >= amount1Min`
- `liquidityIncrease > 0` if amounts > 0
- Rounding favors protocol (user borrows slightly less)
- `debt0 + debt1 > 0` after borrow

#### `payback()` Function

**PRE-CONDITIONS:**
- Pool must be initialized
- Caller must be whitelisted
- Position must have sufficient debt
- Operation must be active

**POST-CONDITIONS:**
- Debt position decreased
- Actual amounts paid back <= maximum amounts specified
- Pending borrow updated: `-amount0` for token0, `-amount1` for token1
- Position liquidity decreased
- Reserves recalculated

**INVARIANTS:**
- `actualAmount0 <= amount0Max`
- `actualAmount1 <= amount1Max`
- `liquidityDecrease <= position.liquidity`
- Rounding favors protocol (user pays slightly more)
- Cannot payback more than owed

#### `swapIn()` Function (D4)

**PRE-CONDITIONS:**
- Pool must be initialized
- `amountIn > 0` and within limits
- Operation must be active

**POST-CONDITIONS:**
- `amountOut >= amountOutMin`
- Input token borrowed (negative pending borrow)
- Output token borrowed with fees (positive pending borrow)
- Fees supplied back to liquidity layer
- Pool price updated

**INVARIANTS:**
- `amountOut < amountIn * price` (accounting for fees)
- Borrow exchange prices used for calculations
- Net effect: user borrows output, repays input

#### `swapOut()` Function (D4)

**PRE-CONDITIONS:**
- Pool must be initialized
- `amountOut > 0` and within limits
- Operation must be active

**POST-CONDITIONS:**
- `amountIn <= amountInMax`
- Similar borrow/supply mechanics as swapIn
- Pool price updated

**INVARIANTS:**
- `amountIn > amountOut * price` (accounting for fees)
- Slippage protection via `amountInMax`


---

## MoneyMarket Protocol

### System Overview
MoneyMarket is an NFT-based lending protocol that supports:
- Normal supply/borrow positions (position types 1 & 2)
- D3 positions (smart collateral, position type 3)
- D4 positions (smart debt, position type 4)
- Emode (efficiency mode) for correlated assets

### MoneyMarket Actors

**1. Governance**
- **Role**: Ultimate authority
- **Powers**:
  - Upgrade contracts
  - Update authorization
  - List new tokens and emodes
  - Configure protocol parameters

**2. Authorized Addresses**
- **Role**: Operational management
- **Powers**:
  - Update token configurations
  - Update position caps
  - Manage isolated caps
  - Configure collateral factors and liquidation parameters

**3. NFT Owners**
- **Role**: Position holders
- **Powers**:
  - Operate on their own NFT positions
  - Supply, borrow, withdraw, payback
  - Create D3/D4 positions
  - Change emode for their NFT

**4. Liquidators**
- **Role**: Maintain protocol solvency
- **Powers**:
  - Liquidate unhealthy positions (HF < 1.0)
  - Seize collateral at discount
  - Repay debt on behalf of position

**5. Oracle**
- **Role**: Price feed provider
- **Powers**:
  - Provide token prices for health factor calculations
  - Critical for liquidation mechanics


### MoneyMarket System-Level Invariants

**INV-MM-1: NFT Ownership**
- Only NFT owner can operate on their position
- NFT ownership verified via `_nftConfigs[nftId]`
- Ownership cannot be bypassed

**INV-MM-2: Health Factor Constraint**
- After any operation: `healthFactor >= 1.0` (or position reverts)
- `healthFactor = totalCollateralValue / totalDebtValue`
- Positions with HF < 1.0 are liquidatable

**INV-MM-3: Position Count Limits**
- `numberOfPositions <= maxPositionsPerNFT`
- `maxPositionsPerNFT <= 1023` (10-bit limit)
- Cannot exceed configured maximum

**INV-MM-4: Token Listing**
- Only listed tokens can be used (tokenIndex > 0)
- Token indices assigned sequentially starting from 1
- Index 0 reserved for "not listed"

**INV-MM-5: Emode Consistency**
- Emode must be valid: `emode <= totalEmodes`
- Token configs in emode must differ from NO_EMODE (if custom)
- Debt tokens must be explicitly allowed in emode

**INV-MM-6: Collateral Class Consistency**
- When changing emode, collateral class must not change for existing positions
- Prevents unexpected liquidation risk changes

**INV-MM-7: Debt Class Consistency**
- When changing emode, debt class must not change for existing positions
- Debt tokens must be allowed in new emode

**INV-MM-8: Position Cap Enforcement**
- Supply positions: `totalSupply <= maxSupplyCap`
- Borrow positions: `totalDebt <= maxDebtCap`
- D3/D4 positions: within tick range and amount caps

**INV-MM-9: Isolated Collateral Rules**
- Isolated collateral (class 3) can only be used with specific debt tokens
- Isolated cap enforced per (isolatedToken, debtToken) pair
- Cannot mix isolated collateral with other collateral

**INV-MM-10: Liquidation Threshold**
- `collateralFactor < liquidationThreshold` always
- `(liquidationThreshold * (1 + liquidationPenalty)) <= 0.99`
- Ensures liquidation is profitable

**INV-MM-11: Oracle Dependency**
- Oracle address must be valid (non-zero)
- Oracle must provide prices for all listed tokens
- Stale prices should be rejected

**INV-MM-12: Minimum Collateral Value**
- If configured, `totalCollateralValue >= minNormalizedCollateralValue`
- Prevents dust positions

**INV-MM-13: Callback Authentication**
- `liquidityCallback()` only callable by LIQUIDITY contract
- `dexCallback()` only callable by DEX_V2 contract
- Action identifiers must be valid

**INV-MM-14: Position Type Validity**
- Position type must be 1 (supply), 2 (borrow), 3 (D3), or 4 (D4)
- Invalid position types must revert


### MoneyMarket Function-Level Invariants

#### `operate()` Function

**PRE-CONDITIONS:**
- Caller must own the NFT (or be authorized)
- NFT must exist
- Operation data must be valid

**POST-CONDITIONS:**
- Health factor >= 1.0 (or reverts)
- Position state updated correctly
- Callbacks executed if needed
- Events emitted

**INVARIANTS:**
- Cannot operate on non-existent NFT
- Cannot operate on someone else's NFT
- Health factor checked after operation

#### `mint()` Function

**PRE-CONDITIONS:**
- Called via operate module (internal call)
- `_msgSender != address(0)`

**POST-CONDITIONS:**
- New NFT minted to `_msgSender`
- NFT ID assigned sequentially
- Initial configuration set

**INVARIANTS:**
- NFT ID > 0
- Owner set correctly
- Initial emode = 0 (NO_EMODE)

#### `changeEmode()` Function

**PRE-CONDITIONS:**
- Caller must own the NFT
- New emode must be valid (`<= totalEmodes`)
- New emode must differ from current emode

**POST-CONDITIONS:**
- Emode updated in NFT config
- All positions validated for new emode
- Health factor >= 1.0 in new emode

**INVARIANTS:**
- Collateral classes unchanged for existing positions
- Debt classes unchanged for existing positions
- Debt tokens allowed in new emode
- Health factor maintained

#### `liquidate()` Function

**PRE-CONDITIONS:**
- Target NFT health factor < liquidation limit
- Liquidator has sufficient tokens to repay debt
- Liquidation amount within bounds

**POST-CONDITIONS:**
- Debt reduced by repayment amount
- Collateral seized (debt + penalty)
- Position health factor improved
- Liquidator receives collateral

**INVARIANTS:**
- Can only liquidate unhealthy positions
- Liquidation penalty applied correctly
- Partial liquidations allowed
- Full liquidation if debt fully repaid


---

## Complete Admin Functions Reference

### DexV2 Base Admin Functions

#### `updateAuth(address auth_, bool isAuth_)`
- **Purpose**: Grant or revoke admin privileges
- **Access**: Only governance
- **What it does**: Updates `_isAuth` mapping for the address
- **Use case**: Add/remove operational managers

#### `upgradeTo(address newImplementation_)`
- **Purpose**: Upgrade proxy to new implementation
- **Access**: Only governance
- **What it does**: 
  - Validates new implementation is a contract
  - Performs UUPS safety checks
  - Updates implementation slot
- **Invariants**: Must support `proxiableUUID()`

#### `upgradeToAndCall(address newImplementation_, bytes calldata data_)`
- **Purpose**: Upgrade and initialize in one transaction
- **Access**: Only governance
- **What it does**: Upgrades then calls initialization function
- **Use case**: Upgrade with state migration

#### `updateDexTypeToAdminImplementation(uint256 dexType_, uint256 adminImplementationId_, address adminImplementation_)`
- **Purpose**: Register admin module for a DEX type
- **Access**: Only governance
- **What it does**:
  - Validates DEX type and Liquidity address match
  - Updates `_dexTypeToAdminImplementation` mapping
- **Use case**: Deploy new D3/D4 admin modules

#### `addOrRemoveTokens(address token_, int256 amount_)`
- **Purpose**: Seed or withdraw tokens from DEX contract
- **Access**: Only auths
- **What it does**:
  - Positive amount: adds tokens to contract
  - Negative amount: removes tokens from contract
  - Updates `_totalAuthAddedAmount` tracking
- **Use case**: Initial liquidity seeding, emergency withdrawals

#### `rebalance(address token_)`
- **Purpose**: Sync token accounting with Liquidity layer
- **Access**: Only auths
- **What it does**:
  - Calculates unaccounted borrow amounts
  - Executes supply/borrow operations with Liquidity
  - Clears `_unaccountedBorrowAmount`
- **Use case**: Periodic accounting reconciliation


### D3 Admin Functions

#### `updateProtocolFee(DexKey calldata dexKey_, bool swap0To1_, uint256 protocolFee_)`
- **Purpose**: Set protocol fee for specific swap direction
- **Access**: Only auths (via operateAdmin)
- **Parameters**:
  - `dexKey_`: Pool identifier
  - `swap0To1_`: true for token0→token1, false for token1→token0
  - `protocolFee_`: Fee in basis points
- **What it does**: Updates fee configuration for the specified direction
- **Use case**: Adjust protocol revenue per pool

#### `updateProtocolCutFee(DexKey calldata dexKey_, uint256 protocolCutFee_)`
- **Purpose**: Set what percentage of total fees goes to protocol
- **Access**: Only auths
- **Parameters**:
  - `protocolCutFee_`: Percentage (e.g., 200 = 20%)
- **What it does**: Updates protocol's share of fees
- **Use case**: Adjust protocol vs LP fee split

#### `updateUserWhitelist(address user_, bool isWhitelisted_)`
- **Purpose**: Grant or revoke D3 access for a user
- **Access**: Only auths
- **What it does**: Updates `_whitelistedUsers` mapping
- **Use case**: Manage who can provide liquidity to D3 pools

#### `stopPerPoolAccounting(DexKey calldata dexKey_)`
- **Purpose**: Disable per-pool accounting for a specific pool
- **Access**: Only auths
- **What it does**: Stops tracking individual pool metrics
- **Use case**: Gas optimization for mature pools

### D4 Admin Functions

Same functions as D3 but for D4 pools:
- `updateProtocolFee()` - Set protocol fee for D4 pool
- `updateProtocolCutFee()` - Set protocol cut for D4 pool
- `updateUserWhitelist()` - Manage D4 whitelist
- `stopPerPoolAccounting()` - Disable D4 pool accounting

**Key Difference**: D4 uses borrow exchange prices instead of supply prices


---

## Controller Module Functions

### D3 Controller Functions

#### `updateFetchDynamicFeeFlag(DexKey calldata dexKey_, bool newFetchDynamicFeeFlag_)`
- **Purpose**: Enable/disable dynamic fee fetching for a pool
- **Access**: Only pool controller (dexKey.controller)
- **What it does**: Toggles whether pool uses dynamic fees
- **Use case**: Switch between static and dynamic fee models

#### `updateFeeVersion0(DexKey calldata dexKey_, uint256 lpFee_)`
- **Purpose**: Set static LP fee (fee version 0)
- **Access**: Only pool controller
- **Parameters**:
  - `lpFee_`: Static fee in basis points
- **What it does**: Configures pool to use fixed fee
- **Use case**: Simple fee model for stable pools

#### `updateFeeVersion1(DexKey calldata dexKey_, uint256 maxDecayTime_, uint256 priceImpactToFeeDivisionFactor_, uint256 minFee_, uint256 maxFee_)`
- **Purpose**: Configure dynamic fee parameters (fee version 1)
- **Access**: Only pool controller
- **Parameters**:
  - `maxDecayTime_`: Time for fee to decay from max to min
  - `priceImpactToFeeDivisionFactor_`: How price impact affects fee
  - `minFee_`: Minimum fee in basis points
  - `maxFee_`: Maximum fee in basis points
- **What it does**: Sets up dynamic fee model that adjusts based on:
  - Price impact of trades
  - Time since last trade
  - Volatility
- **Use case**: Adaptive fees for volatile pools

### D4 Controller Functions

Same functions as D3 controller:
- `updateFetchDynamicFeeFlag()` - Toggle dynamic fees for D4
- `updateFeeVersion0()` - Set static fee for D4
- `updateFeeVersion1()` - Configure dynamic fees for D4

**Purpose**: Allow pool controllers to optimize fee structures for their specific pools


---

## MoneyMarket Admin Functions

### Core Admin Functions

#### `updateAuth(address auth_, bool isAuth_)`
- **Purpose**: Grant or revoke admin privileges
- **Access**: Only governance
- **What it does**: Updates authorization mapping
- **Use case**: Manage operational team

#### `upgradeTo(address newImplementation_)` / `upgradeToAndCall()`
- **Purpose**: UUPS proxy upgrades
- **Access**: Only governance
- **What it does**: Upgrade MoneyMarket implementation
- **Use case**: Protocol upgrades and bug fixes

#### `updateOracle(address newOracle_)`
- **Purpose**: Change oracle address
- **Access**: Only governance
- **What it does**: Updates price feed source
- **Use case**: Switch to better oracle, emergency oracle change

#### `updateMaxPositionsPerNFT(uint256 newMaxPositions_)`
- **Purpose**: Set maximum positions per NFT
- **Access**: Only auths
- **Parameters**: `newMaxPositions_` (max 1023)
- **What it does**: Limits complexity per NFT
- **Use case**: Gas optimization, risk management

#### `updateMinNormalizedCollateralValue(uint256 newMinNormalizedCollateralValue_)`
- **Purpose**: Set minimum collateral value for positions
- **Access**: Only auths
- **Parameters**: Value in 18 decimals
- **What it does**: Prevents dust positions
- **Use case**: Reduce protocol overhead

#### `updateHfLimitForLiquidation(uint256 newHfLimit_)`
- **Purpose**: Set health factor threshold for liquidation
- **Access**: Only auths
- **Parameters**: HF limit (typically ~1.0)
- **What it does**: Defines when positions become liquidatable
- **Use case**: Adjust liquidation sensitivity


### Token Management Functions

#### `listToken(address token_, uint256 collateralClass_, uint256 debtClass_, uint256 collateralFactor_, uint256 liquidationThreshold_, uint256 liquidationPenalty_)`
- **Purpose**: Add new token to MoneyMarket
- **Access**: Only auths
- **Parameters**:
  - `token_`: Token address
  - `collateralClass_`: 0=disabled, 1=permissioned, 2=permissionless, 3=isolated
  - `debtClass_`: 0=disabled, 1=permissioned, 2=permissionless
  - `collateralFactor_`: Max LTV (e.g., 800 = 80%)
  - `liquidationThreshold_`: Liquidation LTV (e.g., 850 = 85%)
  - `liquidationPenalty_`: Liquidator bonus (e.g., 50 = 5%)
- **What it does**:
  - Assigns token index (sequential from 1)
  - Stores token configuration
  - Validates parameters
- **Invariants**:
  - `collateralFactor < liquidationThreshold`
  - `(liquidationThreshold * (1 + liquidationPenalty)) <= 0.99`
- **Use case**: Onboard new assets

#### `updateCollateralFactor(uint256 emode_, address token_, uint256 newCollateralFactor_)`
- **Purpose**: Update max LTV for a token
- **Access**: Only auths
- **Parameters**:
  - `emode_`: 0 for NO_EMODE, or specific emode
  - `token_`: Token address
  - `newCollateralFactor_`: New max LTV
- **What it does**: Updates borrowing power of collateral
- **Invariants**: Must be < liquidationThreshold
- **Use case**: Adjust risk parameters

#### `updateLiquidationPenalty(uint256 emode_, address token_, uint256 newLiquidationPenalty_)`
- **Purpose**: Update liquidator bonus
- **Access**: Only auths
- **What it does**: Changes liquidation incentive
- **Use case**: Ensure liquidations remain profitable


### Emode Management Functions

#### `listEmode(TokenConfig[] calldata tokenConfigsList_, address[] calldata debtTokens_)`
- **Purpose**: Create new efficiency mode with custom parameters
- **Access**: Only auths
- **Parameters**:
  - `tokenConfigsList_`: Custom configs for tokens in this emode
  - `debtTokens_`: Tokens allowed as debt in this emode
- **What it does**:
  - Assigns emode ID (sequential from 1)
  - Stores custom token configs
  - Sets debt allowlist
  - Updates emode map
- **Use case**: Create correlated asset groups (e.g., stablecoins, ETH derivatives)

#### `addDebtToEmode(uint256 emode_, address token_)`
- **Purpose**: Allow a token as debt in an emode
- **Access**: Only auths
- **What it does**: Sets debt allowed bit in emode map
- **Use case**: Expand borrowing options in emode

#### `removeDebtFromEmode(uint256 emode_, address token_)`
- **Purpose**: Disallow a token as debt in an emode
- **Access**: Only auths
- **What it does**: Clears debt allowed bit
- **Use case**: Restrict risky debt tokens

### Position Cap Functions

#### `updateTokenSupplyCap(address token_, uint256 maxSupplyCap_)`
- **Purpose**: Set maximum total supply for a token
- **Access**: Only auths
- **What it does**:
  - Converts to raw adjusted amount
  - Updates position cap config
- **Use case**: Limit protocol exposure to specific tokens

#### `updateTokenDebtCap(address token_, uint256 maxDebtCap_)`
- **Purpose**: Set maximum total debt for a token
- **Access**: Only auths
- **What it does**: Similar to supply cap but for borrows
- **Use case**: Limit borrowing of specific tokens


#### `updateD3PositionCap(DexKey calldata dexKey_, int24 minTick_, int24 maxTick_, uint256 maxAmount0Cap_, uint256 maxAmount1Cap_)`
- **Purpose**: Set position limits for D3 (smart collateral) pools
- **Access**: Only auths
- **Parameters**:
  - `dexKey_`: Pool identifier
  - `minTick_`, `maxTick_`: Allowed tick range
  - `maxAmount0Cap_`, `maxAmount1Cap_`: Maximum token amounts
- **What it does**:
  - Converts amounts to raw adjusted using supply prices
  - Stores position cap configuration
  - Adds to permissioned dexes list if new
- **Use case**: Control D3 position sizes and ranges

#### `updateD4PositionCap(DexKey calldata dexKey_, int24 minTick_, int24 maxTick_, uint256 maxAmount0Cap_, uint256 maxAmount1Cap_)`
- **Purpose**: Set position limits for D4 (smart debt) pools
- **Access**: Only auths
- **What it does**: Same as D3 but uses borrow exchange prices
- **Use case**: Control D4 debt position sizes

#### `updateD3DefaultPermissionlessDexCap(address token0_, address token1_, int24 minTick_, int24 maxTick_, uint256 maxAmount0Cap_, uint256 maxAmount1Cap_)`
- **Purpose**: Set default caps for permissionless D3 pools
- **Access**: Only auths
- **Parameters**: Token pair and cap parameters
- **What it does**: Creates template for any D3 pool with this token pair
- **Use case**: Enable permissionless D3 pool creation with safety limits

#### `updateD4DefaultPermissionlessDexCap(address token0_, address token1_, int24 minTick_, int24 maxTick_, uint256 maxAmount0Cap_, uint256 maxAmount1Cap_)`
- **Purpose**: Set default caps for permissionless D4 pools
- **Access**: Only auths
- **What it does**: Same as D3 default but for D4
- **Use case**: Enable permissionless D4 pool creation

#### `updateD3GlobalDefaultPermissionlessDexCap(int24 minTick_, int24 maxTick_, uint256 maxRawAdjustedAmount0Cap_, uint256 maxRawAdjustedAmount1Cap_)`
- **Purpose**: Set global fallback caps for all D3 pools
- **Access**: Only auths
- **Parameters**: Raw adjusted amounts (no conversion)
- **What it does**: Sets universal default when no specific cap exists
- **Use case**: Blanket safety limit for all D3 pools

#### `updateD4GlobalDefaultPermissionlessDexCap(int24 minTick_, int24 maxTick_, uint256 maxRawAdjustedAmount0Cap_, uint256 maxRawAdjustedAmount1Cap_)`
- **Purpose**: Set global fallback caps for all D4 pools
- **Access**: Only auths
- **What it does**: Same as D3 global default but for D4
- **Use case**: Blanket safety limit for all D4 pools


#### `updateIsolatedCap(address isolatedToken_, address debtToken_, uint256 newMaxDebtCapRaw_)`
- **Purpose**: Set debt cap for isolated collateral pairs
- **Access**: Only auths
- **Parameters**:
  - `isolatedToken_`: The isolated collateral token
  - `debtToken_`: The debt token
  - `newMaxDebtCapRaw_`: Maximum debt in raw amount
- **What it does**: Limits borrowing against isolated collateral
- **Use case**: Risk management for isolated positions

---

## Summary of Invariant Categories

### 1. **State Consistency Invariants**
- Operation state properly managed
- Pending transfers cleared
- NFT ownership verified
- Position counts within limits

### 2. **Economic Invariants**
- Health factor >= 1.0 (or liquidatable)
- Conservation of value
- Fee accounting correct
- Exchange price consistency

### 3. **Bounds Invariants**
- Reserves within uint128
- Prices within valid range
- Amounts within configured limits
- Position caps enforced

### 4. **Access Control Invariants**
- Only authorized addresses can admin
- Only NFT owners can operate
- Only whitelisted users for D3/D4
- Callback authentication

### 5. **Configuration Invariants**
- Collateral factor < liquidation threshold
- Liquidation penalty reasonable
- Token configs valid
- Emode consistency

### 6. **Liquidation Invariants**
- Only unhealthy positions liquidatable
- Liquidation penalty applied
- Collateral seized correctly
- Health factor improved after liquidation

---

## Critical Security Considerations

### Reentrancy Protection
- Operation state prevents nested calls
- Reentrancy lock on settle()
- Callback authentication

### Oracle Manipulation
- Health factor depends on oracle prices
- Stale price detection important
- Multiple oracle sources recommended

### Flash Loan Attacks
- Operation atomicity prevents flash loan manipulation
- All pending transfers must clear
- Health factor checked at end

### Precision Loss
- Rounding always favors protocol
- Explicit rounding in conversions
- Big number format for large values

### Overflow Protection
- Reserves limited to uint128
- Amounts validated before operations
- Unchecked blocks used carefully

This comprehensive documentation covers all invariants, actors, and admin functions across D3, D4, and MoneyMarket protocols.


---

## COMPREHENSIVE ACCESS CONTROL MATRIX

### What Each Actor CAN and CANNOT Do

#### GOVERNANCE (Highest Authority)

**CAN DO:**
- ✅ Upgrade all contracts (UUPS proxy upgrades)
- ✅ Add/remove authorized addresses
- ✅ Register new DEX type implementations
- ✅ Update oracle address
- ✅ List new tokens in MoneyMarket
- ✅ Create new emodes
- ✅ Change any protocol parameter
- ✅ Emergency actions (pause, unpause if implemented)
- ✅ Transfer governance to new address

**CANNOT DO:**
- ❌ Operate on user NFT positions (only NFT owner can)
- ❌ Steal user funds (all operations require user signatures)
- ❌ Bypass health factor checks
- ❌ Modify user positions without their consent
- ❌ Change immutable contract addresses (Liquidity, DexV2)

**WHAT HAPPENS IF GOVERNANCE IS COMPROMISED:**
- 🚨 Can upgrade contracts to malicious implementations
- 🚨 Can change oracle to manipulate prices
- 🚨 Can set extreme parameters (100% liquidation penalty)
- 🚨 Can drain protocol-owned funds via addOrRemoveTokens()
- ✅ CANNOT directly steal user funds from positions
- ✅ Users can withdraw before malicious upgrade takes effect

---

#### AUTHORIZED ADDRESSES (Auths)

**CAN DO:**
- ✅ Add/remove tokens from DEX contract balance
- ✅ Rebalance tokens with Liquidity layer
- ✅ Update protocol fees for pools
- ✅ Update protocol cut fees
- ✅ Whitelist/unwhitelist users for D3/D4
- ✅ Stop per-pool accounting
- ✅ Update token supply/debt caps
- ✅ Update position caps (D3/D4)
- ✅ Update collateral factors
- ✅ Update liquidation penalties
- ✅ Add/remove debt tokens from emodes
- ✅ Update isolated caps
- ✅ Configure default permissionless caps

**CANNOT DO:**
- ❌ Upgrade contracts (only governance)
- ❌ Add/remove other auths (only governance)
- ❌ List new tokens (only governance via specific function)
- ❌ Create new emodes (only governance)
- ❌ Change oracle address (only governance)
- ❌ Operate on user positions
- ❌ Bypass access control checks

**WHAT HAPPENS IF AUTH IS COMPROMISED:**
- 🚨 Can set extreme fees (100% protocol fee)
- 🚨 Can set caps to 0 (DOS attack)
- 🚨 Can manipulate collateral factors (increase liquidation risk)
- 🚨 Can drain protocol-owned tokens via addOrRemoveTokens()
- ✅ CANNOT upgrade contracts
- ✅ CANNOT change oracle
- ✅ CANNOT directly steal user funds

---

#### POOL CONTROLLERS

**CAN DO:**
- ✅ Update dynamic fee flag for THEIR pool only
- ✅ Set static fee (version 0) for THEIR pool
- ✅ Configure dynamic fee parameters (version 1) for THEIR pool
- ✅ Optimize fee structure for their specific pool

**CANNOT DO:**
- ❌ Control other pools (only their own via dexKey.controller)
- ❌ Update protocol fees (only auths)
- ❌ Whitelist users (only auths)
- ❌ Access admin functions
- ❌ Operate on user positions
- ❌ Change pool reserves or liquidity

**WHAT HAPPENS IF CONTROLLER IS COMPROMISED:**
- 🚨 Can set extreme fees for their pool (DOS attack)
- 🚨 Can make pool unusable with bad fee parameters
- ✅ Impact limited to single pool
- ✅ CANNOT affect other pools
- ✅ CANNOT steal funds

---

#### WHITELISTED USERS (D3/D4)

**CAN DO:**
- ✅ Initialize new D3/D4 pools
- ✅ Deposit tokens to D3 positions
- ✅ Withdraw tokens from D3 positions
- ✅ Borrow tokens via D4 positions
- ✅ Payback D4 debt positions
- ✅ Create concentrated liquidity positions
- ✅ Collect fees from their positions

**CANNOT DO:**
- ❌ Swap without being whitelisted (swaps are public)
- ❌ Access admin functions
- ❌ Modify other users' positions
- ❌ Bypass position caps
- ❌ Bypass tick range restrictions
- ❌ Create positions outside allowed parameters

**WHAT HAPPENS IF WHITELISTED USER IS MALICIOUS:**
- 🚨 Can create positions up to caps
- 🚨 Can potentially manipulate pool price (limited by caps)
- ✅ Cannot exceed position caps
- ✅ Cannot affect other users' positions
- ✅ Subject to same economic rules as everyone

---

#### NFT OWNERS (MoneyMarket)

**CAN DO:**
- ✅ Operate on THEIR OWN NFT positions only
- ✅ Supply collateral to their position
- ✅ Borrow against their collateral
- ✅ Withdraw collateral (if health factor allows)
- ✅ Payback debt
- ✅ Create D3/D4 positions within their NFT
- ✅ Change emode for their NFT (if positions compatible)
- ✅ Transfer their NFT to another address

**CANNOT DO:**
- ❌ Operate on other users' NFTs
- ❌ Bypass health factor checks
- ❌ Borrow more than collateral factor allows
- ❌ Withdraw collateral if it makes HF < 1.0
- ❌ Change emode if positions incompatible
- ❌ Exceed position caps
- ❌ Use unlisted tokens

**WHAT HAPPENS IF NFT OWNER IS MALICIOUS:**
- 🚨 Can borrow maximum allowed by collateral
- 🚨 Can try to manipulate oracle (if vulnerable)
- 🚨 Can create risky positions (but only risk their own funds)
- ✅ CANNOT affect other users' positions
- ✅ CANNOT bypass health factor
- ✅ Will be liquidated if HF < 1.0

---

#### LIQUIDATORS

**CAN DO:**
- ✅ Liquidate ANY position with health factor < liquidation limit
- ✅ Repay debt on behalf of unhealthy position
- ✅ Seize collateral at discount (debt + penalty)
- ✅ Perform partial liquidations
- ✅ Perform full liquidations
- ✅ Profit from liquidation penalty

**CANNOT DO:**
- ❌ Liquidate healthy positions (HF >= 1.0)
- ❌ Seize more collateral than entitled
- ❌ Bypass liquidation penalty calculation
- ❌ Liquidate without repaying debt
- ❌ Manipulate health factor calculation

**WHAT HAPPENS IF LIQUIDATOR IS MALICIOUS:**
- 🚨 Can front-run other liquidators
- 🚨 Can liquidate maximum allowed amount
- ✅ CANNOT liquidate healthy positions
- ✅ CANNOT steal extra collateral
- ✅ Must repay debt to liquidate

---

#### REGULAR USERS (Swappers)

**CAN DO:**
- ✅ Swap tokens in any D3/D4 pool
- ✅ Execute swapIn (exact input)
- ✅ Execute swapOut (exact output)
- ✅ No whitelist required for swaps
- ✅ No special permissions needed

**CANNOT DO:**
- ❌ Provide liquidity to D3/D4 (requires whitelist)
- ❌ Initialize pools (requires whitelist)
- ❌ Access admin functions
- ❌ Bypass slippage protection
- ❌ Bypass fee payments

**WHAT HAPPENS IF SWAPPER IS MALICIOUS:**
- 🚨 Can perform sandwich attacks (MEV)
- 🚨 Can try to manipulate price (limited by liquidity)
- ✅ CANNOT bypass fees
- ✅ CANNOT affect liquidity providers directly
- ✅ Subject to slippage limits

---

## MATHEMATICAL INVARIANTS

### Exchange Price Invariants

**INV-MATH-1: Exchange Price Bounds**
```
For all tokens:
- supplyExchangePrice >= 1.0 (grows with interest)
- borrowExchangePrice >= 1.0 (grows with interest)
- borrowExchangePrice >= supplyExchangePrice (spread for protocol)
```

**INV-MATH-2: Exchange Price Growth**
```
For any token at time t2 > t1:
- supplyExchangePrice(t2) >= supplyExchangePrice(t1)
- borrowExchangePrice(t2) >= borrowExchangePrice(t1)
- Exchange prices are monotonically increasing
```

**INV-MATH-3: Raw Amount Conversion**
```
D3 (Supply-based):
rawAmount = (normalAmount * PRECISION * numeratorPrecision) / (supplyExchangePrice * denominatorPrecision)

D4 (Borrow-based):
rawAmount = (normalAmount * PRECISION * numeratorPrecision) / (borrowExchangePrice * denominatorPrecision)

Invariant: rawAmount <= normalAmount (due to exchange price >= 1.0)
```

### Concentrated Liquidity Math Invariants

**INV-MATH-4: Sqrt Price Bounds**
```
MIN_SQRT_PRICE_X96 = 327115581591561469
MAX_SQRT_PRICE_X96 = 19189247130466284822469633870301185392758

For all pools:
MIN_SQRT_PRICE_X96 <= sqrtPriceX96 <= MAX_SQRT_PRICE_X96
```

**INV-MATH-5: Tick-Price Relationship**
```
sqrtPriceX96 = 1.0001^(tick/2) * 2^96

For tick in [-887272, 887272]:
- Tick increases => Price increases
- Each tick = 0.01% price change
```

**INV-MATH-6: Liquidity Calculation**
```
For position in range [tickLower, tickUpper]:

If current price in range:
liquidity = sqrt(amount0 * amount1 * price)

If price below range:
liquidity = amount0 * sqrt(priceUpper)

If price above range:
liquidity = amount1 / sqrt(priceLower)

Invariant: liquidity >= 0
```

**INV-MATH-7: Reserve-Debt Relationship (D4)**
```
For D4 positions:
reserve0 = debt0 * sqrt(priceUpper / geometricMeanPrice)
reserve1 = debt1 * sqrt(geometricMeanPrice / priceLower)

Where geometricMeanPrice = sqrt(priceLower * priceUpper)

Invariant: reserves >= debts (due to concentrated liquidity math)
```

### Fee Calculation Invariants

**INV-MATH-8: Fee Deduction**
```
For swaps:
amountOut = amountIn * price * (1 - totalFee)
totalFee = protocolFee + lpFee

Invariant: 
- 0 <= totalFee < 1.0
- protocolFee >= 0
- lpFee >= 0
```

**INV-MATH-9: Protocol Cut**
```
protocolFeeAmount = totalFeeAmount * protocolCutFee / 1000
lpFeeAmount = totalFeeAmount - protocolFeeAmount

Invariant:
- protocolFeeAmount + lpFeeAmount = totalFeeAmount
- 0 <= protocolCutFee <= 1000 (0-100%)
```

**INV-MATH-10: Dynamic Fee Bounds**
```
For dynamic fees (version 1):
minFee <= currentFee <= maxFee

currentFee = f(priceImpact, timeSinceLastSwap, volatility)

Invariant: Fee stays within configured bounds
```

### Health Factor Math Invariants

**INV-MATH-11: Health Factor Calculation**
```
healthFactor = totalCollateralValue / totalDebtValue

Where:
totalCollateralValue = Σ(collateralAmount_i * price_i * collateralFactor_i)
totalDebtValue = Σ(debtAmount_i * price_i)

Invariant: 
- HF >= 1.0 for healthy positions
- HF < 1.0 for liquidatable positions
```

**INV-MATH-12: Collateral Factor Constraint**
```
For all tokens:
0 <= collateralFactor < liquidationThreshold <= 1.0

Typical values:
- collateralFactor: 0.75-0.85 (75-85%)
- liquidationThreshold: 0.80-0.90 (80-90%)
```

**INV-MATH-13: Liquidation Penalty Constraint**
```
liquidationPenalty <= 1.0 (100%)

(liquidationThreshold * (1 + liquidationPenalty)) <= 0.99

This ensures:
- Liquidation is profitable
- Protocol doesn't give away too much collateral
```

**INV-MATH-14: Liquidation Math**
```
debtToRepay = min(maxDebtToRepay, totalDebt)
collateralToSeize = debtToRepay * (1 + liquidationPenalty) / price

Invariant:
- collateralToSeize > debtToRepay (liquidator profits)
- collateralToSeize <= totalCollateral
```

### Rounding Invariants

**INV-MATH-15: Protocol-Favorable Rounding**
```
D3 Deposits (user supplies):
- Amount converted: ROUND UP (user pays more)
- Amount received: ROUND DOWN (user gets less)

D3 Withdrawals (user receives):
- Amount converted: ROUND DOWN (user gets less)

D4 Borrows (user borrows):
- Amount converted: ROUND DOWN (user borrows less)

D4 Paybacks (user repays):
- Amount converted: ROUND UP (user pays more)

Invariant: Protocol always wins on rounding
```

**INV-MATH-16: Explicit Rounding**
```
ROUNDING_FACTOR = 1e9
ROUNDING_FACTOR_MINUS_ONE = 999999999
ROUNDING_FACTOR_PLUS_ONE = 1000000001

Round down: (value * ROUNDING_FACTOR_MINUS_ONE) / ROUNDING_FACTOR
Round up: (value * ROUNDING_FACTOR_PLUS_ONE) / ROUNDING_FACTOR

Then subtract/add 1 for extra safety
```

### Precision Invariants

**INV-MATH-17: Token Decimals Handling**
```
For token with decimals d:
numeratorPrecision = 10^(18-d) if d <= 18, else 1
denominatorPrecision = 1 if d <= 18, else 10^(d-18)

Invariant: Normalizes all tokens to 18 decimal precision
```

**INV-MATH-18: Big Number Format**
```
BigNumber = coefficient * 2^exponent

Where:
- coefficient: 10 bits (0-1023)
- exponent: 8 bits (0-255)

Used for storing large values efficiently

Invariant: Can represent values up to ~10^80
```

### Overflow Protection Invariants

**INV-MATH-19: Reserve Limits**
```
reserve0 <= type(uint128).max = 2^128 - 1
reserve1 <= type(uint128).max = 2^128 - 1

Prevents overflow in:
- Liquidity calculations
- Fee calculations
- Price updates
```

**INV-MATH-20: Amount Limits**
```
User input amounts limited to X128 (2^128 - 1)
Raw adjusted amounts limited to X86 (2^86 - 1)

Invariant: All intermediate calculations fit in uint256
```

---

## SYSTEM-LEVEL SECURITY INVARIANTS

### Atomicity Invariants

**INV-SEC-1: Operation Atomicity**
```
All operations must complete atomically:
1. startOperation() activates
2. operate() executes
3. settle() transfers tokens
4. All pending transfers cleared
5. deactivateOperation() completes

If any step fails, entire operation reverts
```

**INV-SEC-2: No Partial States**
```
System cannot be left in partial state:
- Either operation completes fully, or reverts fully
- No "half-executed" operations
- No pending transfers left over
```

### Reentrancy Invariants

**INV-SEC-3: Operation Lock**
```
operationActive flag prevents reentrancy:
- Set to 1 at start
- Checked before operate()/settle()
- Set to 0 at end

Invariant: No nested operations possible
```

**INV-SEC-4: Settle Lock**
```
settle() has additional reentrancy lock:
- Prevents reentrancy during token transfers
- Uses transient storage for gas efficiency
```

### Oracle Security Invariants

**INV-SEC-5: Oracle Dependency**
```
Health factor depends on oracle prices:
HF = Σ(collateral * oraclePrice * CF) / Σ(debt * oraclePrice)

Risks:
- Oracle manipulation => wrong HF
- Stale prices => incorrect liquidations
- Oracle failure => DOS

Mitigations:
- Use multiple oracle sources
- Implement staleness checks
- Have fallback oracles
```

**INV-SEC-6: Price Manipulation Resistance**
```
DEX pools use concentrated liquidity:
- Large trades have high price impact
- Fees increase with price impact (dynamic fees)
- Arbitrageurs restore price

Invariant: Price manipulation is expensive
```

### Flash Loan Protection Invariants

**INV-SEC-7: Same-Block Protection**
```
Operation atomicity prevents flash loan attacks:
- Borrow and repay must be in same operation
- Health factor checked at end of operation
- Cannot borrow, manipulate, then repay in separate txs
```

**INV-SEC-8: Price Oracle Resistance**
```
Oracle prices should not be manipulable via flash loans:
- Use TWAP (time-weighted average price)
- Use multiple blocks for price calculation
- Ignore single-block price spikes
```

### Access Control Security Invariants

**INV-SEC-9: Privilege Separation**
```
Governance > Auths > Controllers > Users

Each level can only access their permitted functions:
- Governance: upgrades, critical params
- Auths: operational params
- Controllers: pool-specific params
- Users: their own positions only
```

**INV-SEC-10: Callback Authentication**
```
Callbacks must verify caller:
- liquidityCallback: only LIQUIDITY contract
- dexCallback: only DEX_V2 contract
- startOperationCallback: only DEX_V2 contract

Invariant: Unauthorized callers cannot trigger callbacks
```

### Economic Security Invariants

**INV-SEC-11: Liquidation Profitability**
```
For liquidations to work:
liquidationPenalty > gasCost / debtValue

If penalty too low:
- No one liquidates
- Bad debt accumulates
- Protocol becomes insolvent

Invariant: Liquidations must be profitable
```

**INV-SEC-12: Collateral Sufficiency**
```
For all positions:
totalCollateralValue * liquidationThreshold >= totalDebtValue

If violated:
- Position is liquidatable
- Liquidator seizes collateral
- Position health restored

Invariant: System remains solvent through liquidations
```

**INV-SEC-13: Fee Sustainability**
```
Protocol fees must cover:
- Oracle costs
- Liquidation incentives
- Protocol development
- Reserve fund

borrowRate - supplyRate = protocolSpread

Invariant: Protocol is economically sustainable
```

---

## CRITICAL FAILURE SCENARIOS

### Scenario 1: Oracle Failure
**What Happens:**
- Health factors cannot be calculated
- Liquidations cannot occur
- New borrows blocked

**Mitigations:**
- Fallback oracle
- Manual intervention by governance
- Emergency pause mechanism

### Scenario 2: Governance Compromise
**What Happens:**
- Malicious upgrade possible
- Parameters can be manipulated
- Oracle can be changed

**Mitigations:**
- Timelock on upgrades
- Multi-sig governance
- Community monitoring

### Scenario 3: Mass Liquidation Event
**What Happens:**
- Many positions become unhealthy
- Liquidators compete
- Gas prices spike
- Some positions may not get liquidated

**Mitigations:**
- Conservative collateral factors
- Liquidation incentives
- Partial liquidations allowed

### Scenario 4: Token Depeg
**What Happens:**
- Stablecoin loses peg
- Collateral value drops
- Mass liquidations
- Protocol may accumulate bad debt

**Mitigations:**
- Isolated collateral for risky tokens
- Conservative LTV ratios
- Quick liquidations

### Scenario 5: Smart Contract Bug
**What Happens:**
- Funds may be locked
- Exploits possible
- Protocol reputation damaged

**Mitigations:**
- Extensive testing
- Formal verification
- Bug bounties
- Audits
- Gradual rollout

---

This comprehensive addition covers all access control details, mathematical invariants, and security considerations for the Fluid Protocol.
