# Fluid DEXv2 Clear Call Traces

## 🎯 QUICK REFERENCE

| Function | Success Paths | Failure Paths | Key Conditions |
|----------|---------------|--------------|----------------|
| **Operate Entry** | 3 | 2 | nftId, positionIndex |
| **D3 Deposit** | 1 | 3 | Pool init, amounts, limits |
| **D3 Withdraw** | 2 | 1 | Pool init, amounts, empty pos |
| **D4 Borrow** | 1 | 1 | Whitelist, amounts, limits |
| **D4 Payback** | 2 | 1 | Whitelist, amounts, empty pos |
| **D3 Swap In** | 2 | 1 | Pool init, amounts, fees |
| **D4 Swap In** | 1 | 1 | Pool init, amounts |
| **D3 Swap Out** | 1 | 1 | Pool init, amounts |
| **D4 Swap Out** | 1 | 1 | Pool init, amounts |
| **Settle** | 2 | 1 | Amounts, balance, liquidity |
| **Callback** | 2 | 1 | Action type, permissions |

---

## 🚀 1. OPERATE ENTRY POINT

### ✅ Path 1: CREATE NEW NFT (nftId = 0)
```
User calls: operate(nftId=0, positionIndex=0, actionData)
    ↓
Check: if (nftId == 0)? → YES
    ↓
Step 1: Create NFT
    ├─ Generate nftId = totalNFTs + 1
    ├─ Check: if (nftId >= limit)? → NO → Continue
    ├─ Update total NFTs count
    └─ Set owner = msg.sender
    ↓
Step 2: Create First Position
    ├─ Decode actionData
    ├─ Check position type:
    │   ├─ Type 1 → Normal supply
    │   ├─ Type 2 → Normal borrow  
    │   ├─ Type 3 → D3 liquidity
    │   └─ Type 4 → D4 liquidity
    └─ Create position
    ↓
Return: (newNftId, newPositionIndex)
```

### ✅ Path 2: ADD POSITION TO EXISTING NFT (nftId > 0, positionIndex = 0)
```
User calls: operate(nftId>0, positionIndex=0, actionData)
    ↓
Check: if (nftId == 0)? → NO
    ↓
Check: if (positionIndex == 0)? → YES
    ↓
Step 1: Verify Ownership
    ├─ Get nftConfig[nftId]
    ├─ Check: if (owner != msg.sender)? → NO → Continue
    └─ Get emode from config
    ↓
Step 2: Create New Position
    ├─ Decode actionData
    ├─ Check position type (same as Path 1)
    └─ Create position in existing NFT
    ↓
Return: (nftId, newPositionIndex)
```

### ✅ Path 3: MODIFY EXISTING POSITION (nftId > 0, positionIndex > 0)
```
User calls: operate(nftId>0, positionIndex>0, actionData)
    ↓
Check: if (nftId == 0)? → NO
    ↓
Check: if (positionIndex == 0)? → NO
    ↓
Step 1: Verify Position Exists
    ├─ Get nftConfig[nftId]
    ├─ Check: if (owner != msg.sender)? → NO → Continue
    ├─ Check: if (positionIndex > totalPositions)? → NO → Continue
    └─ Get positionData[positionIndex]
    ↓
Step 2: Route by Position Type
    ├─ Get positionType from data
    ├─ Type 1 → Normal supply action
    ├─ Type 2 → Normal borrow action
    ├─ Type 3 → D3 DEX_V2.startOperation()
    ├─ Type 4 → D4 DEX_V2.startOperation()
    └─ Other → ERROR: Invalid position type
    ↓
Return: (nftId, positionIndex)
```

### ❌ Failure Paths
```
Path X: Invalid Owner
    Check: if (owner != msg.sender)? → YES → REVERT
    
Path Y: Invalid Position Index  
    Check: if (positionIndex > totalPositions)? → YES → REVERT
```

---

## 💰 2. D3 DEPOSIT (Smart Collateral)

### ✅ SUCCESS PATH: Normal Deposit
```
D3_USER_MODULE.deposit(params)
    ↓
Step 1: Basic Checks
    ├─ PL.lock(dexId) → Check: already locked? → NO
    ├─ Get pool variables
    ├─ Check: if (pool not initialized)? → NO → Continue
    ├─ Check: if (amount0 > 0)? → YES → Verify limits
    └─ Check: if (amount1 > 0)? → YES → Verify limits
    ↓
Step 2: Convert Amounts
    ├─ Calculate raw amounts using supply prices
    ├─ Check: if (amount rounds to zero)? → NO → Continue
    └─ Verify adjusted amount limits
    ↓
Step 3: Add Liquidity
    ├─ Calculate liquidity from amounts
    ├─ Round DOWN (protocol advantage)
    ├─ Get actual token amounts needed
    ├─ Update tick data:
    │   ├─ New tick? → Initialize
    │   ├─ Check: if (exceeds max per tick)? → NO → Continue
    │   └─ Update liquidity nets
    └─ Update position
    ↓
Step 4: Final Calculations
    ├─ Convert back to normal amounts (Round UP)
    ├─ Convert fees (Round DOWN)
    ├─ Check: if (below minimums)? → NO → Continue
    ├─ Add pending supply (amount - fees)
    └─ Emit LogDeposit
    ↓
Return: (amount0, amount1, fee0, fee1, liquidity)
```

### ❌ FAILURE PATHS

#### Path A: Pool Not Initialized
```
Step 1: Get pool variables
    Check: if (pool not initialized)? → YES → REVERT
```

#### Path B: Amount Rounds to Zero
```
Step 2: Convert amounts
    Calculate raw amounts
    Check: if (amount rounds to zero)? → YES → REVERT
```

#### Path C: Exceeds Tick Limits
```
Step 3: Update tick data
    Update tickLiquidityGross
    Check: if (exceeds max per tick)? → YES → REVERT
```

---

## 🏦 3. D3 WITHDRAW (Smart Collateral)

### ✅ SUCCESS PATH: Normal Withdraw
```
D3_USER_MODULE.withdraw(params)
    ↓
Step 1: Basic Checks
    ├─ PL.lock(dexId)
    ├─ Get pool variables
    └─ Check: if (pool not initialized)? → NO → Continue
    ↓
Step 2: Convert & Remove
    ├─ Convert amounts to raw (using supply prices)
    ├─ Remove liquidity:
    │   ├─ Calculate liquidity to remove
    │   ├─ Update tick data
    │   ├─ Check: if (tick becomes empty)? → YES → De-initialize
    │   └─ Update position
    ├─ Convert back to normal (Round DOWN)
    └─ Convert fees (Round DOWN)
    ↓
Step 3: Final Checks
    ├─ Check: if (below minimums)? → NO → Continue
    ├─ Add negative pending supply (amount + fees)
    └─ Emit LogWithdraw
    ↓
Return: (amount0, amount1, fee0, fee1, liquidity)
```

### ✅ SPECIAL PATH: Position Becomes Empty
```
Step 3: After successful withdraw
    ↓
MoneyMarket Callback:
    ├─ Decode return data
    ├─ Check: if (position empty)? → YES
    ├─ Delete position data
    ├─ Update NFT position count
    ├─ Update collateral caps
    └─ Return: POSITION_DELETED + amounts
```

### ✅ LIQUIDATION SAFE MODE
```
Note: Amount limit checks are SKIPPED in withdraw
Why: To prevent liquidations from getting stuck
Result: Withdraw always succeeds if position has liquidity
```

### ❌ FAILURE PATH: Pool Not Initialized
```
Step 1: Get pool variables
    Check: if (pool not initialized)? → YES → REVERT
```

---

## 🏦 4. D4 BORROW (Smart Debt)

### ✅ SUCCESS PATH: Normal Borrow
```
D4_USER_MODULE.borrow(params)
    ↓
Step 1: Permission Checks
    ├─ Check: if (user whitelisted)? → YES → Continue
    ├─ PL.lock(dexId)
    ├─ Get pool variables
    └─ Check: if (pool not initialized)? → NO → Continue
    ↓
Step 2: Convert to Debt Amounts
    ├─ Convert amounts using BORROW prices
    ├─ Check: if (amount rounds to zero)? → NO → Continue
    ├─ Calculate geometric mean prices
    ├─ Convert debt → reserve amounts
    └─ Check: if (within limits)? → YES → Continue
    ↓
Step 3: Add Liquidity (using reserves)
    ├─ Calculate liquidity from reserves
    ├─ Round UP (protocol advantage)
    ├─ Update tick data (same as D3)
    └─ Update position
    ↓
Step 4: Convert Back & Track
    ├─ Convert reserves → debt amounts
    ├─ Convert to normal (Round DOWN)
    ├─ Check: if (below minimums)? → NO → Continue
    ├─ Add pending borrow (+amount)
    ├─ Add pending supply (-fees)
    └─ Emit LogBorrow
    ↓
Return: (amount0, amount1, fee0, fee1, liquidity)
```

### ❌ FAILURE PATH: User Not Whitelisted
```
Step 1: Permission Checks
    Check: if (user whitelisted)? → NO → REVERT
```

---

## 🏦 5. D4 PAYBACK (Smart Debt)

### ✅ SUCCESS PATH: Normal Payback
```
D4_USER_MODULE.payback(params)
    ↓
Step 1: Basic Checks
    ├─ Check: if (user whitelisted)? → YES → Continue
    ├─ PL.lock(dexId)
    ├─ Get pool variables
    └─ Check: if (pool not initialized)? → NO → Continue
    ↓
Step 2: Convert & Remove
    ├─ Convert amounts using BORROW prices
    ├─ Calculate geometric mean prices
    ├─ Convert debt → reserve amounts
    ├─ Remove liquidity (using reserves)
    ├─ Convert reserves → debt amounts
    └─ Convert to normal (Round UP - user pays more)
    ↓
Step 3: Final Checks
    ├─ Check: if (below minimums)? → NO → Continue
    ├─ Add pending borrow (-amount)
    ├─ Add pending supply (-fees)
    └─ Emit LogPayback
    ↓
Return: (amount0, amount1, fee0, fee1, liquidity)
```

### ✅ SPECIAL PATH: Position Becomes Empty
```
Step 3: After successful payback
    ↓
MoneyMarket Callback:
    ├─ Decode return data
    ├─ Check: if (position empty)? → YES
    ├─ Delete position data
    ├─ Update NFT position count
    ├─ Update debt caps
    └─ Return: POSITION_DELETED + amounts
```

### ✅ LIQUIDATION SAFE MODE
```
Note: Amount limit checks are SKIPPED in payback
Why: To prevent liquidations from getting stuck
Result: Payback always succeeds if position has debt
```

---

## 🔄 6. SWAP IN (D3 - Smart Collateral)

### ✅ Path A: Constant Fee
```
D3_SWAP_MODULE.swapIn(params)
    ↓
Step 1: Basic Checks
    ├─ PL.lock(dexId)
    ├─ Check: if (pool not initialized)? → NO → Continue
    ├─ Verify amountIn limits
    └─ Get SUPPLY exchange prices
    ↓
Step 2: Convert Amount
    ├─ Convert amountIn → raw (using supply prices)
    ├─ Round DOWN (protocol advantage)
    └─ Verify adjusted limits
    ↓
Step 3: Swap Logic
    ├─ Extract pool state
    ├─ Get fee version
    ├─ Check: if (feeVersion == 0)? → YES → Constant fee
    ├─ Get constant LP fee
    ├─ Check: if (fetch dynamic fee)? → NO → Use constant
    ├─ While (amountRemaining > 0):
    │   ├─ Calculate amounts for current tick
    │   ├─ Update fees and price
    │   ├─ Cross to next tick if needed
    │   └─ Decrease amountRemaining
    └─ Update final pool state
    ↓
Step 4: Finalize
    ├─ Round DOWN amountOut (protocol advantage)
    ├─ Convert to normal (using supply prices)
    ├─ Check: if (below minimum)? → NO → Continue
    ├─ Add pending supply: +tokenIn, -tokenOut
    └─ Emit LogSwapIn
    ↓
Return: (amountOut, protocolFee, lpFee)
```

### ✅ Path B: Dynamic Fee
```
Step 3: Swap Logic
    ├─ Extract pool state
    ├─ Get fee version
    ├─ Check: if (feeVersion == 0)? → NO → Dynamic fee
    ├─ Calculate dynamic fee variables:
    │   ├─ Calculate price impact
    │   ├─ Determine fee based on utilization
    │   └─ Return dynamic fee
    ├─ Check: if (priceImpact factor == 0)? → YES → Use minFee
    └─ Continue with calculated dynamic fee
    ↓
Continue with same finalization as Path A
```

### ❌ FAILURE PATH: Amount Out Too Low
```
Step 4: Finalize
    Convert to normal amounts
    Check: if (below minimum)? → YES → REVERT
```

---

## 🔄 7. SWAP IN (D4 - Smart Debt)

### ✅ SUCCESS PATH: Borrow-Based Swap
```
D4_SWAP_MODULE.swapIn(params)
    ↓
Step 1: Basic Checks
    ├─ PL.lock(dexId)
    ├─ Check: if (pool not initialized)? → NO → Continue
    ├─ Verify amountIn limits
    └─ Get BORROW exchange prices (KEY DIFFERENCE)
    ↓
Step 2: Convert & Swap
    ├─ Convert amountIn → raw (using BORROW prices)
    ├─ Round DOWN (protocol advantage)
    ├─ Execute swap logic (same as D3)
    └─ Convert to normal (using BORROW prices)
    ↓
Step 3: Track Borrow/Swap
    ├─ Check swap direction:
    │   ├─ swap0To1 = true:
    │   │   ├─ Add pending borrow: -token0 (payback)
    │   │   ├─ Add pending borrow: +token1+fees (borrow)
    │   │   └─ Add pending supply: +fees (to liquidity)
    │   └─ swap0To1 = false:
    │       ├─ Add pending borrow: -token1 (payback)
    │       ├─ Add pending borrow: +token0+fees (borrow)
    │       └─ Add pending supply: +fees (to liquidity)
    ├─ Check: if (below minimum)? → NO → Continue
    └─ Emit LogSwapIn
    ↓
Return: (amountOut, protocolFee, lpFee)
```

### ❌ FAILURE PATH: Amount Out Too Low
```
Step 3: Track Borrow/Swap
    Convert to normal amounts
    Check: if (below minimum)? → YES → REVERT
```

---

## 🔄 8. SWAP OUT (D3 - Smart Collateral)

### ✅ SUCCESS PATH: Exact Output
```
D3_SWAP_MODULE.swapOut(params)
    ↓
Step 1: Basic Checks
    ├─ PL.lock(dexId)
    ├─ Check: if (pool not initialized)? → NO → Continue
    ├─ Verify amountOut limits
    └─ Get SUPPLY exchange prices
    ↓
Step 2: Convert & Calculate
    ├─ Convert amountOut → raw (using supply prices)
    ├─ Round UP (protocol advantage)
    ├─ Execute swapOut logic:
    │   ├─ Use binary search to find exact input
    │   ├─ Calculate required input for exact output
    │   ├─ Handle price impact and fees
    │   └─ Return amountInRaw + fees
    └─ Round UP amountIn (protocol advantage)
    ↓
Step 3: Finalize
    ├─ Convert to normal (using supply prices)
    ├─ Check: if (above maximum)? → NO → Continue
    ├─ Add pending supply: +tokenIn, -tokenOut
    └─ Emit LogSwapOut
    ↓
Return: (amountIn, protocolFee, lpFee)
```

### ❌ FAILURE PATH: Amount In Too High
```
Step 3: Finalize
    Convert to normal amounts
    Check: if (above maximum)? → YES → REVERT
```

---

## 🔄 9. SWAP OUT (D4 - Smart Debt)

### ✅ SUCCESS PATH: Borrow-Based Exact Output
```
D4_SWAP_MODULE.swapOut(params)
    ↓
Step 1: Basic Checks
    ├─ PL.lock(dexId)
    ├─ Check: if (pool not initialized)? → NO → Continue
    ├─ Verify amountOut limits
    └─ Get BORROW exchange prices
    ↓
Step 2: Convert & Calculate
    ├─ Convert amountOut → raw (using BORROW prices)
    ├─ Round UP (protocol advantage)
    ├─ Execute swapOut logic (same as D3)
    └─ Convert to normal (using BORROW prices)
    ↓
Step 3: Track Borrow/Swap
    ├─ Check swap direction:
    │   ├─ swap0To1 = true:
    │   │   ├─ Add pending borrow: -token0+fees (net payback)
    │   │   ├─ Add pending supply: +fees (to liquidity)
    │   │   └─ Add pending borrow: +token1 (borrow)
    │   └─ swap0To1 = false:
    │       ├─ Add pending borrow: -token1+fees (net payback)
    │       ├─ Add pending supply: +fees (to liquidity)
    │       └─ Add pending borrow: +token0 (borrow)
    ├─ Check: if (above maximum)? → NO → Continue
    └─ Emit LogSwapOut
    ↓
Return: (amountIn, protocolFee, lpFee)
```

### ❌ FAILURE PATH: Amount In Too High
```
Step 3: Track Borrow/Swap
    Convert to normal amounts
    Check: if (above maximum)? → YES → REVERT
```

---

## ⚖️ 10. SETTLE

### ✅ Path A: Contract Balance Sufficient (Optimized)
```
DEX_V2.settle(token, supplyAmount, borrowAmount, storeAmount, to, isCallback)
    ↓
Step 1: Validate Inputs
    ├─ Check: if (all amounts = 0)? → NO → Continue
    ├─ Check: if (amounts out of bounds)? → NO → Continue
    ├─ Handle special values:
    │   ├─ supplyAmount = max? → Get pending supply
    │   ├─ borrowAmount = max? → Get pending borrow
    │   └─ storeAmount = max? → Use borrow-supply
    ├─ Set to = msg.sender if empty
    └─ Check: if (native token + msg.value mismatch)? → NO → Continue
    ↓
Step 2: Calculate Net Amounts
    ├─ netSupply = supplyAmount + storeAmount
    ├─ netAmount = netSupply - borrowAmount
    └─ Get contract token balance
    ↓
Step 3: Optimized Path (Contract Has Balance)
    ├─ Check: if (netAmount > 0 && < contractBalance)? → YES
    ├─ Update storage BEFORE transfer (if netAmount <= 0)
    ├─ Handle transfer:
    │   ├─ Native token? → Check msg.value, refund excess
    │   ├─ Callback? → Call dexCallback(), verify balance
    │   └─ Otherwise → SafeTransferFrom
    ├─ Update borrow accounting
    ├─ Update storage AFTER transfer (if netAmount > 0)
    └─ Emit LogSettle
    ↓
Return: SUCCESS
```

### ✅ Path B: Liquidity Layer Required
```
Step 3: Check Balance
    ├─ Check: if (netAmount > 0 && < contractBalance)? → NO
    ├─ Check: if (netAmount < 0 && < contractBalance)? → NO
    └─ Use Liquidity Layer
    ↓
Step 4: Liquidity Layer
    ├─ Update storage BEFORE (if netAmount <= 0)
    ├─ Call _callLiquidityLayer():
    │   ├─ Check: if (supplyAmount == borrowAmount)? → NO
    │   ├─ LIQUIDITY.operate() → Transfer tokens
    │   └─ Return success/failure
    ├─ Check: if (liquidity layer failed)? → NO → Continue
    ├─ Update storage AFTER (if netAmount > 0)
    └─ Emit LogSettle
    ↓
Return: SUCCESS
```

### ✅ Path C: Liquidity Layer Fallback
```
Step 4: Liquidity Layer
    Call _callLiquidityLayer()
    Check: if (liquidity layer failed)? → YES
    ↓
Step 5: Fallback Handling
    ├─ Check: if (netAmount > 0)? → YES → Direct transfer
    ├─ Check: if (netAmount < 0)? → NO → Continue
    ├─ Check: if (netAmount == 0)? → NO → Continue
    ├─ Update storage AFTER (if netAmount > 0)
    └─ Emit LogSettle
    ↓
Return: SUCCESS
```

### ❌ FAILURE PATH: Invalid Amounts
```
Step 1: Validate Inputs
    Check: if (all amounts = 0)? → YES → REVERT
```

---

## 📞 11. LIQUIDITY CALLBACK

### ✅ Path A: SETTLE Action
```
LIQUIDITY.liquidityCallback(token, amount, data)
    ↓
Step 1: Validate Caller
    ├─ Check: if (caller != LIQUIDITY)? → NO → Continue
    ├─ Decode data
    └─ Check: if (dexIdentifier != DEXV2)? → NO → Continue
    ↓
Step 2: Handle SETTLE Action
    ├─ Check: if (action == SETTLE)? → YES
    ├─ Decode: (..., amountToSend, isCallback, from)
    ├─ Check: if (amountToSend < amount)? → NO → Continue
    ├─ Check: if (isCallback)? → NO → Continue
    ├─ SafeTransferFrom(from, LIQUIDITY, amountToSend)
    └─ Emit LogSettle
    ↓
Return: SUCCESS
```

### ✅ Path B: REBALANCE Action
```
Step 2: Handle Actions
    ├─ Check: if (action == SETTLE)? → NO
    ├─ Check: if (action == REBALANCE)? → YES
    ├─ Check: if (token == NATIVE)? → NO → Continue
    ├─ SafeTransfer(LIQUIDITY, amount)
    └─ Emit LogRebalance
    ↓
Return: SUCCESS
```

### ❌ FAILURE PATH: Invalid Action
```
Step 2: Handle Actions
    ├─ Check: if (action == SETTLE)? → NO
    ├─ Check: if (action == REBALANCE)? → NO
    └─ REVERT: InvalidActionIdentifier
```

---

## 🎯 KEY DECISION POINTS SUMMARY

### 🔐 **Permission Checks**
- **NFT Ownership**: `msg.sender == nftOwner`
- **D4 Whitelist**: `user whitelisted for D4 operations`
- **Position Validity**: `positionIndex <= totalPositions`

### 🏊 **Pool State**
- **Initialized**: `sqrtPriceX96 != 0`
- **Liquidity Available**: `activeLiquidity > 0`
- **Tick Limits**: `liquidityPerTick <= maxLimit`

### 💰 **Amount Calculations**
- **D3 Prices**: Use `tokenSupplyExchangePrice`
- **D4 Prices**: Use `tokenBorrowExchangePrice`
- **Rounding**: Always favors protocol
- **Zero Amounts**: `amountRawAdjusted > 0`

### 🔄 **Settlement Optimization**
- **Contract Balance**: Skip liquidity layer if sufficient
- **Net Amount**: `netAmount = netSupply - borrowAmount`
- **Special Values**: `type(int128).max/min` for auto-clear

### 📊 **Fee Models**
- **Constant Fee**: `feeVersion == 0`
- **Dynamic Fee**: `feeVersion == 1` + price impact
- **Controller Override**: Gas-limited external calls

### 🗑️ **Position Lifecycle**
- **Creation**: Initialize ticks, set liquidity
- **Modification**: Update nets, collect fees
- **Empty Detection**: Auto-delete + update caps
- **Liquidation Safe**: Skip limits in withdraw/payback
