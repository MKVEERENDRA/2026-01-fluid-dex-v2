# Echidna Invariant Testing Guide for Fluid DEX V2

> Comprehensive guide for running and extending Echidna property-based tests for D3 (smart collateral), D4 (smart debt), and MoneyMarket components.

---

## Table of Contents
- [Overview](#overview)
- [Quick Start](#quick-start)
- [D3 Invariants](#d3-invariants)
- [D4 Invariants](#d4-invariants)
- [MoneyMarket Invariants](#moneymarket-invariants)
- [Running Tests](#running-tests)
- [Adding New Invariants](#adding-new-invariants)
- [Debugging Failed Properties](#debugging-failed-properties)
- [Architecture](#architecture)

---

## Overview

### What is Echidna?
Echidna is a property-based fuzzing tool for Ethereum smart contracts. Unlike unit tests that check specific scenarios, Echidna automatically generates random transaction sequences to find property violations.

### Echidna vs Foundry Invariant Tests
| Feature | Echidna | Foundry Invariants |
|---------|---------|-------------------|
| Cheatcodes | HEVM (limited) | Full vm.* suite |
| Setup | Constructor-based | setUp() function |
| Property prefix | `echidna_` | `invariant_` |
| State management | Self-contained | External handlers |

### File Structure
```
test/echidna/
├── common/
│   ├── MockERC20.sol          # Simple ERC20 mock
│   └── EchidnaHelpers.sol     # Utility functions
├── d3/
│   ├── D3EchidnaTest.sol      # D3 invariant tests
│   ├── D3EchidnaSetup.sol     # D3 setup and helpers
│   └── MockLiquidity.sol      # Liquidity layer mock
├── d4/
│   ├── D4EchidnaTest.sol      # D4 invariant tests
│   ├── D4EchidnaSetup.sol     # D4 setup and helpers
│   └── MockLiquidity.sol      # Liquidity mock with borrow
├── moneymarket/
│   ├── MoneyMarketEchidnaTest.sol   # MM invariant tests
│   └── MoneyMarketEchidnaSetup.sol  # MM setup
├── d3_echidna.yaml            # D3 config
├── d4_echidna.yaml            # D4 config
├── moneymarket_echidna.yaml   # MM config
└── run_all_echidna.sh         # Run script
```

---

## Quick Start

### Prerequisites
```bash
# Install Echidna
pip3 install crytic-compile slither-analyzer
# Download Echidna binary from: https://github.com/crytic/echidna/releases
```

### Run All Tests
```bash
cd /home/web3/projects/2026-01-fluid-dex-v2-MKVEERENDRA/fluid-contracts
chmod +x test/echidna/run_all_echidna.sh
./test/echidna/run_all_echidna.sh
```

### Run Individual Tests
```bash
# D3 (Smart Collateral)
echidna test/echidna/d3/D3EchidnaTest.sol \
    --contract D3EchidnaTest \
    --config test/echidna/d3_echidna.yaml

# D4 (Smart Debt)
echidna test/echidna/d4/D4EchidnaTest.sol \
    --contract D4EchidnaTest \
    --config test/echidna/d4_echidna.yaml

# MoneyMarket
echidna test/echidna/moneymarket/MoneyMarketEchidnaTest.sol \
    --contract MoneyMarketEchidnaTest \
    --config test/echidna/moneymarket_echidna.yaml
```

---

## D3 Invariants

D3 is the "smart collateral" DEX type that allows concentrated liquidity provision.

### Properties Tested

| Property | Description | Justification |
|----------|-------------|---------------|
| `echidna_poolInitialized` | Pool is initialized after constructor | Core functionality |
| `echidna_tokenBalancesNonNegative` | Token balances never underflow | Prevents balance exploits |
| `echidna_depositsGeWithdraws` | Withdrawals bounded by deposits | No free money |
| `echidna_dexV2Deployed` | DexV2 contract has code | Deployment integrity |
| `echidna_d3ModulesDeployed` | All D3 modules deployed | Module integrity |
| `echidna_tokensDeployed` | Mock tokens deployed | Test infrastructure |
| `echidna_tokenSupplyIntegrity` | Token supply matches minting | No unexpected minting |
| `echidna_dexKeyIntegrity` | DexKey parameters unchanged | Config stability |
| `echidna_ghostVariablesMonotonic` | Ghost vars only increase | Accounting sanity |
| `echidna_swapBoundedByLiquidity` | Swaps require liquidity | Liquidity check |
| `echidna_failureTracking` | Failed ops counted | Test coverage |

### Actions Available
- `deposit(amount0, amount1)` - Add liquidity
- `withdraw(amount0, amount1)` - Remove liquidity
- `swapIn(swap0To1, amountIn)` - Exact input swap
- `swapOut(swap0To1, amountOut)` - Exact output swap
- `depositAndSwap(...)` - Combined action

---

## D4 Invariants

D4 is the "smart debt" DEX type that enables borrowing against concentrated liquidity positions.

### Properties Tested

| Property | Description | Justification |
|----------|-------------|---------------|
| `echidna_poolInitialized` | Pool initialized | Core functionality |
| `echidna_netBorrowConsistent` | Net borrow ≤ total borrowed | No phantom borrows |
| `echidna_paybacksLeThanBorrows` | Paybacks ≤ borrows | Can't overpay |
| `echidna_tokenBalancesNonNegative` | No underflows | Balance safety |
| `echidna_dexV2Deployed` | DexV2 has code | Deployment |
| `echidna_d4ModulesDeployed` | D4 modules deployed | Module integrity |
| `echidna_positionStateConsistent` | Position state accurate | State consistency |
| `echidna_dexKeyIntegrity` | DexKey unchanged | Config stability |
| `echidna_netDebtAccounting` | Debt accounting correct | Financial integrity |
| `echidna_swapCountsBounded` | Swap counters bounded | Overflow prevention |

### Actions Available
- `borrow(amount0, amount1)` - Create debt position
- `payback(amount0, amount1)` - Repay debt
- `swapIn(swap0To1, amountIn)` - Exact input swap
- `swapOut(swap0To1, amountOut)` - Exact output swap
- `borrowAndSwap(...)` - Combined action
- `borrowThenPayback(...)` - Borrow and partial repay

---

## MoneyMarket Invariants

MoneyMarket is the lending protocol that integrates with D3/D4 positions.

### Properties Tested

| Property | Description | Justification |
|----------|-------------|---------------|
| `echidna_initialized` | System initialized | Core functionality |
| `echidna_ethSupplyGtWithdraw` | ETH withdrawals bounded | No free ETH |
| `echidna_usdcSupplyGtWithdraw` | USDC withdrawals bounded | No free USDC |
| `echidna_paybacksLeThanBorrows` | Paybacks bounded by borrows | Debt accounting |
| `echidna_nftCountConsistent` | NFT count matches creations | NFT tracking |
| `echidna_actorsValid` | All actors non-zero | Test infrastructure |
| `echidna_mocksDeployed` | Mock contracts deployed | Test infrastructure |
| `echidna_oraclePricesSet` | Oracle prices set | Price data available |
| `echidna_borrowRequiresNft` | Borrow requires NFT | Position tracking |
| `echidna_borrowRequiresCollateral` | Borrow requires collateral | Health factor |
| `echidna_netDebtBounded` | Net debt reasonable | Financial bounds |

### Actions Available
- `createOrSupplyEth(amount, actorSeed)` - Supply ETH collateral
- `withdrawEth(amount, withdrawAll, actorSeed)` - Withdraw ETH
- `createOrSupplyUsdc(amount, actorSeed)` - Supply USDC
- `withdrawUsdc(amount, withdrawAll, actorSeed)` - Withdraw USDC
- `borrowUsdc(amount, actorSeed)` - Borrow USDC
- `paybackUsdc(amount, paybackAll, actorSeed)` - Repay USDC
- `supplyEthAndBorrowUsdc(...)` - Combined action

---

## Running Tests

### Basic Run
```bash
echidna <contract_file> --contract <ContractName> --config <config.yaml>
```

### With Custom Limits
```bash
# Quick test (1000 iterations)
echidna test/echidna/d3/D3EchidnaTest.sol --contract D3EchidnaTest --test-limit 1000

# Extended test (100000 iterations)
echidna test/echidna/d3/D3EchidnaTest.sol --contract D3EchidnaTest --test-limit 100000
```

### Environment Variable Limits
```bash
D3_LIMIT=50000 D4_LIMIT=50000 MM_LIMIT=50000 ./test/echidna/run_all_echidna.sh
```

### Coverage Mode
```bash
echidna test/echidna/d3/D3EchidnaTest.sol --contract D3EchidnaTest --coverage
```

---

## Adding New Invariants

### Step 1: Define the Property
Add a new `echidna_*` function to the test contract:

```solidity
/// @notice Invariant: Description of what this checks
function echidna_newProperty() public view returns (bool) {
    // Property logic - must return true when valid
    return someCondition;
}
```

### Step 2: Add Supporting Actions (if needed)
If the invariant requires new state mutations:

```solidity
// In *EchidnaSetup.sol
function _newAction(uint256 param_) internal returns (bool success_) {
    param_ = clampToRange(param_, MIN, MAX);
    // Action logic
    ghost_newActionCount++;
    return true;
}

// In *EchidnaTest.sol
function newAction(uint256 param_) external {
    _newAction(param_);
}
```

### Step 3: Add Ghost Variables (optional)
Track cumulative state for accounting invariants:

```solidity
// In *EchidnaSetup.sol
uint256 public ghost_newMetric;

// Update in action functions
ghost_newMetric += amount_;
```

---

## Debugging Failed Properties

### Understanding Output
```
echidna_propertyName: FAILED
  Call sequence:
    action1(123, true)
    action2(456)
    action1(789, false)
```

### Common Issues

1. **False positive from rounding**: Add tolerance to comparisons
   ```solidity
   // Instead of: return a == b;
   return a >= b || (b - a) <= tolerance;
   ```

2. **State not properly initialized**: Check constructor logic
3. **Ghost variable mismatch**: Verify all update paths

### Enable Verbose Output
```bash
echidna <contract> --verbosity 3
```

### Check Corpus for Insights
```bash
ls test/echidna/corpus/d3/
# Contains transaction sequences that triggered interesting behavior
```

---

## Architecture

### Setup Contract Pattern
Each test inherits from a setup contract that:
1. Deploys mock dependencies in constructor
2. Initializes protocol state
3. Provides internal action helpers with `try/catch`
4. Tracks ghost variables for accounting

### Ghost Variables
Cumulative counters that track:
- Total deposits/withdraws
- Total borrows/paybacks
- Operation counts
- Failed operation counts

### Input Clamping
All fuzz inputs are bounded using `clampToRange()`:
```solidity
amount_ = clampToRange(amount_, 1e3, 1e9 * 1e6);
```

### Mock Contracts
Simplified versions of:
- **MockLiquidity**: Accepts tokens, tracks supply/borrow
- **MockERC20**: Minimal ERC20 with mint/burn
- **MockOracle**: Static price feeds

---

## Best Practices

1. **Keep properties simple**: Each `echidna_*` should test one thing
2. **Use ghost variables**: Track cumulative state for accounting checks
3. **Bound inputs aggressively**: Reduces reverts, improves coverage
4. **Emit events for debugging**: Helps trace failed runs
5. **Start with low test limits**: 1000-10000 for development
6. **Use coverage mode**: Identify untested code paths
7. **Check corpus regularly**: Learn what Echidna finds interesting

---

## References

- [Echidna Documentation](https://github.com/crytic/echidna)
- [Building Secure Contracts Tutorial](https://github.com/crytic/building-secure-contracts)
- [Fluid DEX V2 Foundry Invariant Guide](../foundry/INVARIANT_HARNESS_GUIDE.md)
