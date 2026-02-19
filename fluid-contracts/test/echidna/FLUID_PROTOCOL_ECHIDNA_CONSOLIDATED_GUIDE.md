# Fluid Protocol – Consolidated Echidna Invariants (D3 / D4 / MoneyMarket)

This repo already contains Echidna (“HEVM-style”) property tests for:
- **D3** (smart collateral)
- **D4** (smart debt)
- **MoneyMarket**

Your request was to make them runnable from **one Solidity file**, without using Foundry’s `forge-std` invariant harness.

This document explains:
- what the consolidated entrypoint is,
- what’s actually tested (real protocol vs mocks),
- what invariants exist today and what they mean,
- how to run them.

## 1. Consolidated Entrypoint

### File
- `test/echidna/FluidProtocolEchidnaInvariants.sol`

### What it contains
It imports the existing Echidna suites and exposes three “wrapper” contracts so you can run each suite from the **same Solidity file**:
- `FluidD3Echidna` (inherits `D3EchidnaTest`)
- `FluidD4Echidna` (inherits `D4EchidnaTest`)
- `FluidMoneyMarketEchidna` (inherits `MoneyMarketEchidnaTest`)

Why wrappers?
- Echidna can only fuzz one `--contract` at a time.
- Putting them in one file lets you use **one source file** while still selecting the target contract.

## 2. How Echidna Tests Work Here

### Pattern
Each suite follows the standard Echidna pattern:
- **Constructor does setup** (deploy mocks, deploy protocol pieces, initialize pools).
- **Public “action” functions** mutate state (Echidna calls these randomly).
- **`echidna_*` functions** return `bool` and must always stay `true`.

### Why this is “HEVM style”
Echidna runs the EVM directly and fuzzes transaction sequences; it does not require Foundry.

## 3. D3 Suite (Smart Collateral)

### Core files
- `test/echidna/d3/D3EchidnaSetup.sol`
- `test/echidna/d3/D3EchidnaTest.sol`
- `test/echidna/d3/MockLiquidity.sol`
- `test/echidna/common/MockERC20.sol`

### What is real vs mocked
- **Real**: `FluidDexV2` core + D3 modules (admin/swap/user/controller)
- **Mocked**: Liquidity layer (`MockLiquidity`), ERC20 tokens (`MockERC20`)

This means:
- the startOperation/callback/operate/settle flow is exercised against *real DexV2 code*.
- liquidity accounting and interest is simplified (mock).

### Invariants (meaning)
In `D3EchidnaTest.sol`:
- `echidna_poolInitialized()`
  - Pool must remain initialized after constructor initialization.
- `echidna_tokenBalancesNonNegative()`
  - Sanity: no underflow-like behavior (ERC20 balances are uints).
- `echidna_depositsGeWithdraws()`
  - High-level accounting: withdraws bounded by deposits (with slack due to fees).
- `echidna_dexV2Deployed()`, `echidna_d3ModulesDeployed()`, `echidna_tokensDeployed()`
  - Deployment sanity: addresses have code.
- `echidna_tokenSupplyIntegrity()`
  - Token supply not unexpectedly reduced (no burning in suite).
- `echidna_dexKeyIntegrity()`
  - Pool key (token0/token1/fee/tickSpacing/controller) stays constant.
- `echidna_ghostVariablesMonotonic()`
  - Ghost counters do not overflow / remain reasonable.
- `echidna_swapBoundedByLiquidity()`
  - No swaps should succeed when there is no liquidity.
- `echidna_failureTracking()`
  - Basic sanity that failure tracking doesn’t break.

### Actions
- `deposit(amount0, amount1)`
- `withdraw(amount0, amount1)`
- `swapIn(swap0To1, amountIn)`
- `swapOut(swap0To1, amountOut)`
- `depositAndSwap(...)`

## 4. D4 Suite (Smart Debt)

### Core files
- `test/echidna/d4/D4EchidnaSetup.sol`
- `test/echidna/d4/D4EchidnaTest.sol`
- `test/echidna/d4/MockLiquidity.sol`

### What is real vs mocked
- **Real**: `FluidDexV2` core + D4 modules
- **Mocked**: Liquidity layer + ERC20 tokens

### Invariants (meaning)
In `D4EchidnaTest.sol`:
- `echidna_poolInitialized()`
- `echidna_netBorrowConsistent()`
  - Net borrow tracking shouldn’t exceed total borrows.
- `echidna_paybacksLeThanBorrows()`
  - Paybacks bounded (simplified).
- `echidna_positionStateConsistent()`
  - If there’s net debt, position must exist.
- plus the same deployment + dexKey + ghost monotonicity checks.

### Actions
- `borrow(amount0, amount1)`
- `payback(amount0, amount1)`
- `swapIn(...)` / `swapOut(...)`
- combined actions `borrowAndSwap`, `borrowThenPayback`

## 5. MoneyMarket Suite

### Important note
The current MoneyMarket Echidna suite is **a simulation harness**, not the full MoneyMarket deployment.

Why?
- Real MoneyMarket uses hardcoded module addresses and needs `etch`-style bytecode placement.
- Echidna does not expose the same cheatcodes workflow as Foundry.

So this suite focuses on:
- position/NFT bookkeeping invariants
- borrow requires collateral constraints
- oracle price non-zero constraints

### Core files
- `test/echidna/moneymarket/MoneyMarketEchidnaSetup.sol`
- `test/echidna/moneymarket/MoneyMarketEchidnaTest.sol`

### Invariants (meaning)
In `MoneyMarketEchidnaTest.sol`:
- `echidna_initialized()`
- `echidna_ethSupplyGtWithdraw()` / `echidna_usdcSupplyGtWithdraw()`
  - Withdrawals bounded by supplies (with slack).
- `echidna_paybacksLeThanBorrows()`
  - Paybacks bounded by borrows (with slack).
- `echidna_nftCountConsistent()`
  - Basic NFT bookkeeping.
- `echidna_borrowRequiresNft()` / `echidna_borrowRequiresCollateral()`
  - Borrow requires NFT and collateral position.
- `echidna_oraclePricesSet()`
  - Oracle returns non-zero prices.

### Position types in MoneyMarket operate (1 / 2 / 3 / 4)

In the real protocol, almost all user-facing activity starts at:
- `FluidMoneyMarket.operate(nftId, positionIndex, actionData)`

The first call is typically:
- `operate(nftId=0, positionIndex=0, actionData=...)`
  - Creates a new NFT.
  - Creates the first position on that NFT (type comes from `actionData`).

There are **4 position types** a user can create under one NFT:

#### Type 1: Normal Supply (simple collateral)
- **What it is**
  - Supply a single token as collateral (ETH, USDC, etc.).
- **What the user gets**
  - Straightforward yield on supplied amount.
  - Clean collateral value and typically better risk parameters.
- **Why it exists even if D3 exists**
  - D3 is an LP position (range/IL risk, more complex valuation).
  - Normal supply is simpler, usually higher LTV, and no active management.
- **Main internal path**
  - `_createPosition(...)` or `_processNormalSupplyAction(...)`
  - `LIQUIDITY.operate(... supplyAmount ...)`

#### Type 2: Normal Borrow (simple debt)
- **What it is**
  - Borrow a single token against your collateral.
- **What the user gets**
  - Liquidity without selling collateral.
  - Simple and predictable debt accounting.
- **Why it exists even if D4 exists**
  - D4 is an LP-based debt position (complex, fee mechanics, range effects).
  - Normal borrow is the “standard lending market” debt leg.
- **Main internal path**
  - `_createPosition(...)` or `_processNormalBorrowAction(...)`
  - `LIQUIDITY.operate(... borrowAmount ... to ...)`

#### Type 3: D3 (DexV2 LP as smart collateral)
- **What it is**
  - A DexV2 LP position (token0/token1, ticks) that MoneyMarket treats as collateral.
- **What the user gets**
  - Trading fees from LP activity.
  - Collateral value derived from the LP position.
- **Why it exists**
  - Lets sophisticated users make markets and still borrow against that capital.
- **Main internal path**
  - `_createPosition(...)` builds a Dex key and calls `DEX_V2.startOperation(...)`.

#### Type 4: D4 (DexV2 LP as smart debt)
- **What it is**
  - A DexV2 LP-like position used on the “debt side” (smart debt).
- **What the user gets**
  - Advanced strategies where fees/LP mechanics interact with borrowing.
  - Potentially improved effective rates or hedged positioning depending on strategy.
- **Why it exists**
  - Enables borrowing in a way that is natively coupled to DexV2 liquidity + fee flows.
- **Main internal path**
  - Same startOperation pattern as D3, but with D4 checks and debt-class constraints.

### Actor personas: who should use which type

Most users should **not** use all 4 types. The typical “actor → position types” mapping looks like:

- **Passive lender / collateral depositor**
  - Uses: Type 1 (Normal Supply)
  - Avoids: D3/D4 (too complex)
  - Goal: earn yield, enable borrow later.

- **Simple borrower / leverage taker**
  - Uses: Type 1 + Type 2
  - Goal: supply collateral, borrow stablecoin, do something off-protocol.

- **Market maker / LP specialist**
  - Uses: Type 3 (often plus Type 1)
  - Goal: earn LP fees while still having borrowing power.
  - Note: may keep some Normal Supply collateral to stabilize HF.

- **Advanced strategist (LP + structured debt)**
  - Uses: Type 3 + Type 4 (optionally also Type 1)
  - Goal: highly capital-efficient strategies where both collateral and debt legs are “smart”.
  - Warning: higher complexity and more moving parts.

### Example flows (real protocol intent)

These examples explain the intended user journey. The exact `actionData` encoding is enforced by the operate module.

#### Example A: “Basic user supplies collateral” (Type 1)
**User:** Passive lender
**Goal:** Supply 10 ETH as collateral

**Step-by-step:**
1. User calls:
   ```solidity
   operate(
       nftId=0,
       positionIndex=0,
       actionData=abi.encode(
           NORMAL_SUPPLY_POSITION_TYPE,  // 1
           tokenIndex=1,                 // ETH token index
           supplyAmount=10 ether
       )
   )
   ```
2. MoneyMarket:
   - Mints NFT to user
   - Calls `LIQUIDITY.operate{value: 10 ether}(...)` to receive ETH
   - Records a Normal Supply position on the NFT
3. User ends with:
   - NFT ID 1
   - Position 1: Normal Supply, 10 ETH (collateral)

#### Example B: “Supply then borrow” (Type 1 + Type 2)
**User:** Simple borrower
**Goal:** Supply 10 ETH, borrow 5000 USDC

**Step 1: Supply collateral (Type 1)**
```solidity
operate(
    nftId=0,
    positionIndex=0,
    actionData=abi.encode(
        NORMAL_SUPPLY_POSITION_TYPE,  // 1
        tokenIndex=1,                 // ETH
        supplyAmount=10 ether
    )
)
```
- NFT minted, 10 ETH supplied

**Step 2: Borrow (Type 2)**
```solidity
operate(
    nftId=1,                         // existing NFT
    positionIndex=0,                 // create new position
    actionData=abi.encode(
        NORMAL_BORROW_POSITION_TYPE, // 2
        tokenIndex=2,                 // USDC
        borrowAmount=5000 * 1e6,     // 5000 USDC (6 decimals)
        to=userAddress
    )
)
```
- MoneyMarket checks HF, sends 5000 USDC to user
- Records Normal Borrow position on same NFT

**Result:**
- NFT ID 1 has:
  - Position 1: Normal Supply, 10 ETH
  - Position 2: Normal Borrow, 5000 USDC

#### Example C: “LP as collateral” (Type 3)
**User:** Market maker
**Goal:** Create ETH/USDC LP position as collateral

**Step-by-step:**
1. User calls:
   ```solidity
   operate(
       nftId=0,
       positionIndex=0,
       actionData=abi.encode(
           D3_POSITION_TYPE,          // 3
           CreateD3D4PositionParams({
               token0Index: 1,        // ETH
               token1Index: 2,        // USDC
               tickSpacing: 60,
               fee: 3000,
               controller: address(0),
               tickLower: -60720,
               tickUpper: 60720,
               amount0: 5 ether,
               amount1: 20000 * 1e6,  // 20000 USDC
               amount0Min: 4.9 ether,
               amount1Min: 19800 * 1e6,
               to: userAddress
           })
       )
   )
   ```
2. MoneyMarket:
   - Mints NFT
   - Calls `DEX_V2.startOperation(...)` with Dex key for ETH/USDC
   - DexV2 creates/updates LP position
   - MoneyMarket records D3 position as collateral
3. User ends with:
   - NFT ID 1
   - Position 1: D3 LP (ETH/USDC, 5 ETH + 20000 USDC) as collateral

#### Example D: “LP-driven debt strategy” (Type 4)
**User:** Advanced strategist
**Goal:** Borrow using D4 smart debt (LP-based)

**Prerequisites:** User already has collateral (e.g., from Example A or C)

**Step-by-step:**
1. User calls:
   ```solidity
   operate(
       nftId=1,                         // existing NFT with collateral
       positionIndex=0,                 // create new position
       actionData=abi.encode(
           D4_POSITION_TYPE,          // 4
           CreateD3D4PositionParams({
               token0Index: 1,        // ETH
               token1Index: 2,        // USDC
               tickSpacing: 60,
               fee: 3000,
               controller: address(0),
               tickLower: -60720,
               tickUpper: 60720,
               amount0: 3 ether,      // borrowing 3 ETH worth
               amount1: 12000 * 1e6,  // and 12000 USDC worth
               amount0Min: 2.9 ether,
               amount1Min: 11800 * 1e6,
               to: userAddress
           })
       )
   )
   ```
2. MoneyMarket:
   - Checks HF and debt caps
   - Calls `DEX_V2.startOperation(...)` for D4
   - DexV2 creates LP position and transfers borrowed amounts to user
   - MoneyMarket records D4 position as debt
3. User ends with:
   - NFT ID 1 with:
     - Position 1: Normal Supply (10 ETH) - collateral
     - Position 2: D4 LP (ETH/USDC) - smart debt

#### Example E: “Mixed strategy” (Type 1 + Type 3 + Type 4)
**User:** Power user
**Goal:** Max capital efficiency with multiple position types

**Step 1: Simple collateral (Type 1)**
```solidity
operate(0, 0, abi.encode(1, 1, 5 ether))  // Supply 5 ETH
```

**Step 2: LP collateral (Type 3)**
```solidity
operate(1, 0, abi.encode(3, CreateD3D4PositionParams({
    token0Index: 1, token1Index: 2,
    tickSpacing: 60, fee: 3000,
    controller: address(0),
    tickLower: -60720, tickUpper: 60720,
    amount0: 3 ether, amount1: 12000 * 1e6,
    amount0Min: 2.9 ether, amount1Min: 11800 * 1e6,
    to: userAddress
})))
```

**Step 3: Smart debt (Type 4)**
```solidity
operate(1, 0, abi.encode(4, CreateD3D4PositionParams({
    token0Index: 1, token1Index: 2,
    tickSpacing: 60, fee: 3000,
    controller: address(0),
    tickLower: -60720, tickUpper: 60720,
    amount0: 2 ether, amount1: 8000 * 1e6,
    amount0Min: 1.9 ether, amount1Min: 7800 * 1e6,
    to: userAddress
})))
```

**Final NFT state:**
- Position 1: Normal Supply (5 ETH) - simple collateral
- Position 2: D3 LP (3 ETH + 12000 USDC) - smart collateral
- Position 3: D4 LP (2 ETH + 8000 USDC) - smart debt

**Benefits:**
- Multiple sources of yield (supply + LP fees)
- Borrowing power from both simple and smart collateral
- Sophisticated hedging/arbitrage possibilities

### Why 1 vs 3 and 2 vs 4 are not redundant

Normal positions (1/2) are the “simple primitives”:
- Single-token accounting.
- Predictable behavior.
- Generally easier liquidation and risk limits.

D3/D4 positions (3/4) are “Dex-coupled primitives”:
- Two-token LP style accounting.
- More strategy surface area (fees, range, controller selection).
- More complex risk management.

This is why the protocol supports all four: **different user actors want different risk/complexity tradeoffs**.

### Case study: Alice with 10 ETH

**Alice's goal:** Maximize returns while maintaining borrowing power

#### Option 1: Alice uses Type 1 (Normal Supply)

**What Alice does:**
```solidity
operate(0, 0, abi.encode(1, 1, 10 ether))  // Supply 10 ETH as Normal Supply
```

**What Alice gets:**
- **Simple yield:** 5% APY on 10 ETH = 0.5 ETH/year
- **High LTV:** 80% loan-to-value ratio
- **Borrowing power:** Can borrow up to 8 ETH worth (~$32,000 if ETH=$4k)
- **No risk:** No impermanent loss, no range management
- **Gas cost:** ~50k gas

**Alice's position:**
- NFT with 1 position: 10 ETH Normal Supply
- Total value: 10 ETH
- Risk: 0 (just supply yield)

#### Option 2: Alice uses Type 3 (D3 LP)

**What Alice does:**
```solidity
operate(0, 0, abi.encode(3, CreateD3D4PositionParams({
    token0Index: 1, token1Index: 2,  // ETH/USDC
    tickSpacing: 60, fee: 3000,
    controller: address(0),
    tickLower: -60720, tickUpper: 60720,
    amount0: 5 ether, amount1: 20000 * 1e6,  // 5 ETH + 20000 USDC
    amount0Min: 4.9 ether, amount1Min: 19800 * 1e6,
    to: alice
})))
```

**What Alice gets:**
- **Double yield:** 
  - Supply yield: 5% on LP value
  - Trading fees: 10-30% APY depending on volume
- **Lower LTV:** 60% loan-to-value (LP positions are riskier)
- **Borrowing power:** Can borrow up to 6 ETH worth (~$24,000)
- **Risk:** Impermanent loss, position can go out of range
- **Gas cost:** ~150k gas (DexV2 operations)

**Alice's position:**
- NFT with 1 position: ETH/USDC LP (5 ETH + 20000 USDC)
- Total value: ~10 ETH (5 ETH + 20000 USDC)
- Risk: IL + range risk

#### Why Alice might choose Type 3 over Type 1

**Scenario 1: High volume period**
- ETH/USDC volume is high → Alice earns 25% in fees
- Total return: 5% + 25% = 30% vs 5% with Type 1
- Alice accepts lower LTV for much higher yield

**Scenario 2: Low volume period**
- ETH/USDC volume is low → Alice earns 2% in fees
- Total return: 5% + 2% = 7% vs 5% with Type 1
- Alice might prefer Type 1 for simplicity and higher LTV

**Scenario 3: Volatile price**
- ETH price moves 20% → Alice's LP value changes
- With Type 1: Alice's 10 ETH stays 10 ETH
- With Type 3: Alice might have 9.5 ETH due to impermanent loss

#### Case study: Bob wants to borrow

**Bob's goal:** Borrow USDC against collateral

#### Option 1: Bob uses Type 2 (Normal Borrow)

**Bob does:**
1. Supply 10 ETH (Type 1)
2. Borrow 8000 USDC (Type 2)

```solidity
// Step 1: Supply
operate(0, 0, abi.encode(1, 1, 10 ether))

// Step 2: Borrow
operate(1, 0, abi.encode(2, 2, 8000 * 1e6, bob))
```

**Bob gets:**
- **Predictable debt:** 8000 USDC at 8% interest
- **Simple accounting:** Debt = 8000 USDC + accrued interest
- **Liquidation:** Simple: if collateral < debt * 1.2, liquidate
- **Risk:** Clear and transparent

#### Option 2: Bob uses Type 4 (D4 Smart Debt)

**Bob does:**
1. Supply 10 ETH (Type 1)
2. Create D4 position to "borrow" via LP

```solidity
// Step 1: Supply
operate(0, 0, abi.encode(1, 1, 10 ether))

// Step 2: Smart debt
operate(1, 0, abi.encode(4, CreateD3D4PositionParams({
    token0Index: 1, token1Index: 2,
    tickSpacing: 60, fee: 3000,
    controller: address(0),
    tickLower: -60720, tickUpper: 60720,
    amount0: 4 ether, amount1: 16000 * 1e6,
    amount0Min: 3.9 ether, amount1Min: 15800 * 1e6,
    to: bob
})))
```

**Bob gets:**
- **Complex debt:** 4 ETH + 16000 USDC worth of LP position
- **Fee offset:** Trading fees from LP reduce effective borrowing cost
- **Risk:** LP value can change, debt can fluctuate
- **Liquidation:** Complex: depends on LP value, fees, and collateral

**Why Bob might choose Type 4:**
- In high-volume periods, LP fees might make borrowing effectively free or negative
- Bob is sophisticated and can manage LP risk
- Bob wants to hedge or do complex strategies

**Why Bob might choose Type 2:**
- Bob wants predictable borrowing costs
- Bob doesn't want to manage LP positions
- Bob's strategy is simple: borrow and use elsewhere

#### Summary: Why all 4 types exist

| Feature | Type 1 | Type 3 | Type 2 | Type 4 |
|---------|--------|--------|--------|--------|
| **Complexity** | Low | High | Low | High |
| **Yield potential** | Base | Base + Fees | N/A | Fees offset cost |
| **Risk** | Low | IL + Range | Predictable | LP volatility |
| **LTV** | High | Lower | N/A | Varies |
| **Gas cost** | Low | High | Low | High |
| **Best for** | Passive users | Market makers | Simple borrowers | Advanced strategies |

**The key insight:** Different users have different risk tolerances and goals. The protocol provides all 4 types so each user can choose the tool that fits their strategy.

## 6. How to Run (Consolidated)

You can now run from **one file**:

### D3
```bash
echidna test/echidna/FluidProtocolEchidnaInvariants.sol \
  --contract FluidD3Echidna \
  --config test/echidna/d3_echidna.yaml
```

### D4
```bash
echidna test/echidna/FluidProtocolEchidnaInvariants.sol \
  --contract FluidD4Echidna \
  --config test/echidna/d4_echidna.yaml
```

### MoneyMarket
```bash
echidna test/echidna/FluidProtocolEchidnaInvariants.sol \
  --contract FluidMoneyMarketEchidna \
  --config test/echidna/moneymarket_echidna.yaml
```

## 7. Recommended Next Improvements

If you want *more “real protocol”* MoneyMarket invariants (not simulated), you have two paths:

1. **Keep Echidna, but restructure MoneyMarket for testing**
   - Make module implementation addresses configurable in a test-only build, or
   - Provide a “module registry” in a forkable testing variant.

2. **Use Foundry invariants for MoneyMarket realism**
   - Your Foundry MoneyMarket invariant suite already uses `vm.etch` to match production wiring.

## 8. What’s next (if you want me to extend invariants)
Tell me which direction you want:
- **Echidna realism** (requires changing deploy architecture / hardcoded addresses), or
- **More invariants on existing Echidna mocks** (fast, but still simulation), or
- **Keep Echidna for D3/D4, and Foundry for MoneyMarket** (most realistic with current codebase).
