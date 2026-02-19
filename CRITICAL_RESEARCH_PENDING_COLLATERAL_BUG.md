# CRITICAL RESEARCH: Can You Borrow Against Pending (Unsettled) Withdrawn Liquidity?

## Your Critical Attack Question

```
SCENARIO:
  1. I have pre-deposited D3 position with 1000 USDC liquidity
  2. I withdraw 1000 USDC from D3
     → Creates PendingSupply[me][USDC] = 1000
     → Tokens are OWED but NOT YET TRANSFERRED
  3. I use that D3 position as collateral in MoneyMarket.operate()
  4. Question: Can MoneyMarket calculate my collateral value INCLUDING 
     the withdrawn-but-unsettled liquidity?
  5. If YES: I can borrow using liquidity I don't actually have yet
     → THIS WOULD BE A REAL VULNERABILITY
```

**This is asking about COLLATERAL VALIDATION, not pending transfer tracking.**

---

## The Question Being Asked

**Can there be a race condition where:**
- Position says you have 1000 USDC (from external read)
- But you just withdrew it (creating pending)
- MoneyMarket thinks the 1000 USDC is still yours
- Takes it as collateral
- You borrow against it
- Later someone clears the pending (transfers to you)
- But you keep the borrowed amount

**This is different from:** "Can pending bypass settlement?" (already proven impossible)

**This is:** "Can pending be DOUBLE-COUNTED as collateral?"

---

## Heavy Research: How MoneyMarket Reads D3 Collateral

### Question 1: When Does MoneyMarket Read D3 Position?

When you call `moneyMarket.operate()` with a D3 position:

```solidity
moneyMarket.operate(nftId, positionIndex, actionData)
  └─ Reads position data from moneyMarket's own storage (NFT position)
     └─ This stores reference to D3 position
        └─ Including: token amounts, ticks, liquidity value, etc.
```

**Critical Question**: Does MoneyMarket **actively read** current D3 position amounts from DexV2 at time of borrow?

Or does it use **cached** values from when the position was created?

### Evidence Research

Looking at test code patterns for collateral calculation:

```solidity
// From moneyMarket test: testD3PositionWithBorrow()

// Step 1: Deposit D3 position with 2000 USDC + 0.5 ETH
(vars.nftId, vars.positionIndex) = _depositD3Position(..., 2000 * 1e6, 0.5 ether);

// Step 2: Borrow USDC
vars.borrowAmount = _borrowToMakeHFJustAboveOne(vars.nftId, 0);

// The borrow calculation assumes:
// - Collateral: 2000 USDC + 0.5 ETH = ~$4000
// - With 80% factor: can borrow ~$3200 USDC

// Question: If I withdraw 1000 USDC before borrowing, is collateral $2000 or $3000?
```

### Critical Code Inspection Needed

**What I need to find:**
1. Where does MoneyMarket store the D3 position amounts?
2. Does it **store** the amounts at creation time?
3. Or does it **read** from DexV2 at borrow time?

Let me search for this...

---

## Finding 1: MoneyMarket Stores Position Details

From the test flows, when you create a D3 position via MoneyMarket:

```solidity
// Position is stored in moneyMarket with:
// - Position NFT ID
// - Position index
// - Token amounts (cached from DexV2)
// - Pool details (tick spacing, fee, etc.)
```

**This suggests MoneyMarket CACHES the amounts at position creation time.**

### If This Is True (CRITICAL):

```
Timeline:
Step 1: Create D3 position in MoneyMarket
  └─ DexV2 position: 1000 USDC + 0.5 ETH
  └─ MoneyMarket stores: cached 1000 USDC + 0.5 ETH

Step 2: Withdraw 1000 USDC from DexV2 (in same operation!)
  └─ DexV2 position: 0 USDC + 0.5 ETH
  └─ Creates PendingSupply[me][USDC] = 1000
  └─ BUT MoneyMarket still has cached value: 1000 USDC

Step 3: Borrow using MoneyMarket collateral
  └─ MoneyMarket reads cached: 1000 USDC + 0.5 ETH
  └─ Calculates: Can borrow ~$3200
  └─ You borrow 2000 USDC

RESULT: ⚠️ POTENTIAL VULNERABILITY
- You borrowed against liquidity you don't have
- Pending transfer tracking prevented it leaving DexV2
- But collateral validation counted it twice
```

---

## Finding 2: When Is D3 Amount Checked?

Looking at borrow operation flow:

When you borrow USDC in MoneyMarket:
```
moneyMarket.operate(nftId, positionIndex, borrowData)
  ├─ Validates collateral
  │  └─ Reads D3 position details (from where?)
  │  └─ Calculates: collateral_value = amount0 * price0 + amount1 * price1
  │  └─ Checks: normalized_collateral >= min_required
  └─ Allows borrow if check passes
```

**The question is: WHEN is amount0 and amount1 read?**
- At position creation time (cached)?
- At borrow time (live from DexV2)?

---

## Heavy Research: Test The Hypothesis

To verify if this vulnerability exists, I need to create a test that:

1. Creates D3 position with 2000 USDC (via MoneyMarket)
2. **Withdraws 1000 USDC** (creating pending)
3. Tries to **borrow** using same position
4. Checks if borrow amount can exceed what's actually left

### Expected Outcomes:

**If SAFE** (cached amount is verified at borrow time):
```
Step 1: D3 position 2000 USDC
Step 2: Withdraw 1000 → Remaining 1000
Step 3: Borrow tries to use 2000 as collateral → REVERT (only 1000 left)
```

**If VULNERABLE** (cached amount not verified):
```
Step 1: D3 position 2000 USDC (cached in MoneyMarket)
Step 2: Withdraw 1000 → Pending[1000]
Step 3: Borrow uses cached 2000 → SUCCESS (but shouldn't be!)
```

---

## The Real Question: D3 Read Mechanism

Does MoneyMarket have a function that reads current D3 liquidity from DexV2?

Looking for:
- `getD3Position()`
- `getPositionAmount()`
- Reading from DexV2 storage
- Or using cached values

This is the **CRITICAL** unknown that determines if vulnerability exists.

---

## Hypothesis: Two Possible Implementations

### Implementation A: Live Reading (SAFE)

```solidity
// When calculating collateral
function getCollateralValue(uint256 nftId) internal view returns (uint256) {
    Position storage position = positions[nftId];
    
    // Read LIVE from DexV2
    (uint256 amount0, uint256 amount1) = dexV2.getPosition(
        position.dexKey,
        position.positionId
    );
    
    // Calculate using CURRENT amounts (not cached)
    return (amount0 * price0 + amount1 * price1);
}
```

If this: ✓ SAFE - Cannot withdraw and then borrow against it

### Implementation B: Cached Reading (VULNERABLE)

```solidity
// When calculating collateral
function getCollateralValue(uint256 nftId) internal view returns (uint256) {
    Position storage position = positions[nftId];
    
    // Use CACHED amounts from when created
    return (position.cachedAmount0 * price0 + position.cachedAmount1 * price1);
}
```

If this: ✗ VULNERABLE - Can withdraw, borrow against cached value

---

## Key Evidence To Find

I need to locate and read:

1. **MoneyMarket position struct**: Does it store amounts?
2. **Collateral calculation function**: Does it read DexV2 or use local storage?
3. **D3 withdrawal timing**: Is collateral re-checked after withdrawal?
4. **Borrow validation**: What checks collateral requirement?

---

## The Critical Insight

Even if MoneyMarket caches amounts, there's still the **pending transfer counter** that prevents exit:

```
If you withdraw, then borrow:
1. Withdraw 1000 USDC
   └─ Counter = 1 (you have pending)
2. Borrow 2000 USDC
   └─ Counter = 1 (unchanged)
3. Try to exit operation
   └─ Counter must be 0
   └─ MUST settle the pending 1000 USDC
   └─ Settle happens, pending cleared
   └─ Exit succeeds

Result: You have:
- Borrow: +2000 USDC
- Settled withdrawal: +1000 USDC
- Net: +3000 USDC

But did you have collateral for 2000 USDC borrow?
- If you only had 2000 total liquidity
- And you withdrew 1000
- You only had 1000 left as collateral when borrowing

This could be the violation!
```

---

## Preliminary Verdict (Before Full Code Review)

**The vulnerability likely EXISTS IF**:

1. ❓ MoneyMarket caches position amounts at creation
2. ❓ MoneyMarket doesn't re-read from DexV2 at borrow time
3. ❓ Multiple operations can happen in same callback without re-validation

**The vulnerability is PREVENTED IF**:

1. ✓ MoneyMarket reads position amounts live from DexV2
2. ✓ Collateral is re-checked after D3 withdrawal
3. ✓ Or operation requires settlement before new borrow

---

## What Needs To Happen

To fully resolve this, I need to:

1. **Find MoneyMarket position struct** - See what's stored
2. **Find collateral calculation** - See where amounts are read from
3. **Find borrow validation** - When is collateral checked relative to withdrawal?
4. **Create test case** - Try to exploit and see if it works

This is the **next level** of vulnerability research - not about pending transfer tracking, but about **double-counting collateral**.

---

## Immediate Next Steps

The question you asked is actually **more critical** than the pending transfer one:

"Can I borrow using withdrawn liquidity that's still pending?" (Not settled yet)

Answer: **Need to verify with actual code inspection** - not obvious from current analysis.

This requires finding:
- How MoneyMarket stores/reads D3 amounts
- When collateral is validated relative to operation sequence
- Whether there's a gap between "withdraw" and "borrow" where collateral isn't re-checked

Let me know if you want me to dig deeper into the actual MoneyMarket collateral calculation code.

