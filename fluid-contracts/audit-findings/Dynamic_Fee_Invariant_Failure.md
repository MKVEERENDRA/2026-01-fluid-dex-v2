# Finding: Dynamic Fee Invariant Failure in High Minimum Fee Regimes (Floor Clipping)

## Severity: Low / Informational

## Summary

The Fluid DEX V2 dynamic fee mechanism is designed to satisfy the economic security invariant:
`Fee(Consecutive Swaps) > Fee(Delayed Swaps)`

This ensures that rapid, manipulative price movements are penalized more heavily ("surge pricing") than organic, spread-out trading which allows for arbitrage and price discovery in between.

However, a failure mode exists where this invariant breaks down:
`Fee(Consecutive Swaps) == Fee(Delayed Swaps)`

This occurs when the configured `minFee` (static floor) is higher than the dynamic fee component calculated from the realized price impact of the swaps. In this regime, the dynamic fee logic is effectively bypassed (clamped), and all swaps are charged the static `minFee`, removing the intended penalty for rapid consecutive trading.

## Vulnerability Detail

### Dynamic Fee Mechanism

The dynamic fee is calculated as:

```solidity
calculatedFee = baseDynamicFee + (netPriceImpact / priceImpactToFeeDivisionFactor)
finalFee = max(minFee, calculatedFee)
```

The invariant failure happens when:
`calculatedFee(Consecutive) < minFee` AND `calculatedFee(Delayed) < minFee`

In this case:

**Consecutive Swaps:**
1. **Swap 1:** `calculatedFee1 < minFee` → pays `minFee`
2. **Swap 2 (Immediate):** `calculatedFee2` increases due to accumulated `netPriceImpact`, but if `calculatedFee2` is still `< minFee` → pays `minFee`
   - **Total:** `2 * minFee`

**Delayed Swaps:**
1. **Swap 1:** `calculatedFee1 < minFee` → pays `minFee`
2. **Wait (Decay):** `netPriceImpact` decreases
3. **Swap 2:** `calculatedFee2` (lower than consecutive case) is definitely `< minFee` → pays `minFee`
   - **Total:** `2 * minFee`

**Result:** Both scenarios pay identical fees (`2 * minFee`), meaning there is zero penalty for the consecutive trader, despite them moving the price rapidly.

### Internal Pre-conditions

1. `minFee` must be configured high enough relative to the pool's liquidity and typical swap size to exceed the dynamic fee component (e.g., `minFee = 500` vs. dynamic calculation causing < 0.05% fee).
2. `priceImpactToFeeDivisionFactor` and other dynamic fee params must result in `calculatedFee < minFee` for the sequence of swaps.

### External Pre-conditions

1. None specific.

### Impact and Risk

- **Risk:** In pools with very deep liquidity or high `minFee` settings, the anti-manipulation protection of dynamic fees is dormant. An attacker can execute consecutive swaps without paying the "surge pricing" penalty, as long as they stay within the `minFee` envelope. This reduces the cost of manipulation for small-to-medium sized attacks.
- **Likelihood:** High in stablecoin pools or during low volatility periods.

## Proof of Concept

### Test Configuration

The behavior was reproduced in `DexV2D3Test` with the following parameters:

- **Liquidity:** 1,000,000 USDC / 1,000,000 USDT (Deep Liquidity)
- **Swap Amount:** 20,000 USDT (Small relative to liquidity, ~2% impact)
- **Config:** `minFee = 500` (0.05%), `maxDecayTime = 60`
- **Factor:** `priceImpactToFeeDivisionFactor = 1`

### Test Output

```
=== Testing consecutive swaps without time delay ===
First swap fee: 9999002       (minFee floor hit)
Second swap fee: 9997008      (minFee floor hit)
Total consecutive swaps fee: 19996010

=== Testing swaps with time delay ===
First swap fee: 9999002       (minFee floor hit)
Second swap fee: 9997008      (minFee floor hit)
Total delayed swaps fee: 19996010
```

**Outcome:**
- Consecutive Swaps Total: 19,996,010
- Delayed Swaps Total: 19,996,010
- **Difference: 0**

### Test File

Full PoC in: [d3Test.t.sol — testDynamicFeeBehaviorComparison2](file:///home/web3/projects/2026-01-fluid-dex-v2-MKVEERENDRA/fluid-contracts/test/foundry/dexV2/d3/d3Test.t.sol)

## Recommendation

Protocol governors must be aware that the `minFee` acts as a "silence threshold" for the dynamic fee mechanism.

1. **Ensure `minFee` is set low enough** relative to the expected volatility and liquidity depth.
2. **If `minFee` must be high**, understand that the dynamic fee protection is inactive until volatility exceeds that floor.
3. **Consider implementing a "minimum dynamic add-on"** where `finalFee = minFee + dynamicComponent` instead of `max(minFee, dynamicComponent)`, ensuring that volatility always adds a cost, even below the floor.
