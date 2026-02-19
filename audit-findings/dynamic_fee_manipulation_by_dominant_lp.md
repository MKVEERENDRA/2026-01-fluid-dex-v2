# Finding: Dynamic Fee Manipulation by Dominant LP via Wash Trading

## Severity: Medium

## Summary

A dominant liquidity provider (≥70% of pool liquidity) can exploit the dynamic fee mechanism to extract value from subsequent traders. By executing rapid consecutive wash-trade swaps, the attacker artificially spikes the pool's `netPriceImpact` variable, which elevates the dynamic fee for all subsequent swaps. Since the attacker is the dominant LP, they recapture ~70-90% of their own wash-trade fees AND ~70-90% of the inflated fees paid by the next victim trader.

## Vulnerability Detail

### Dynamic Fee Mechanism

The Fluid DEX V2 dynamic fee system tracks `netPriceImpact` in `dexVariables2`. When swaps occur:

1. `netPriceImpact` increases based on the price displacement
2. The dynamic fee scales between `minFee` and `maxFee` based on how far the current price is from `zeroPriceImpactPrice`
3. `netPriceImpact` decays over `maxDecayTime` seconds back to zero

Relevant code: [helpers.sol — _calculateDynamicFeeVariables](file:///home/web3/projects/2026-01-fluid-dex-v2-MKVEERENDRA/fluid-contracts/contracts/protocols/dexV2/dexTypes/common/d3d4common/helpers.sol#L161-L256)

### Attack Flow

```mermaid
sequenceDiagram
    participant Alice as Alice (90% LP)
    participant Pool as DEX Pool
    participant Bob as Bob (Innocent Trader)

    Note over Pool: netPriceImpact = 0 (fresh)

    Alice->>Pool: Swap 1 (20K USDT → USDC)
    Note over Pool: Fee = $2.51 | netPriceImpact spikes
    Pool-->>Alice: 90% of fee returned as LP ($2.26)

    Alice->>Pool: Swap 2 (20K USDT → USDC)
    Note over Pool: Fee = $6.00 | netPriceImpact higher
    Pool-->>Alice: 90% of fee returned as LP ($5.40)

    Note over Alice: Alice net cost: $0.85<br/>Pool netPriceImpact is now ELEVATED

    Bob->>Pool: Swap 3 (20K USDT → USDC)
    Note over Pool: Fee = $9.98 (INFLATED!)
    Pool-->>Alice: 90% of Bob's fee ($8.98)

    Bob->>Pool: Swap 4 (20K USDT → USDC, after 30s)
    Note over Pool: Fee = $7.97 (still inflated)
    Pool-->>Alice: 90% of Bob's fee ($7.17)
```

### Economics

| Item                                    | Amount            |
| --------------------------------------- | ----------------- |
| Alice's wash-trade fees paid            | -$8.51            |
| Alice earns back from own fees (90% LP) | +$7.66            |
| **Alice's net cost**              | **-$0.85**  |
| Bob's inflated fees paid                | -$17.95           |
| Alice earns from Bob's fees (90% LP)    | **+$16.15** |
| **Alice's NET PROFIT**            | **+$15.30** |
| Bob's extra cost (vs clean pool)        | **-$9.44**  |

Without Alice's manipulation, Bob would have paid ~$8.51 (same as first-touch fee on a clean pool). Instead, Bob paid $17.95 — a **2.1× markup**.

## Impact

- **Victim traders pay 2× or more** in fees compared to a non-manipulated pool
- **Dominant LP extracts ~$9.44 profit per victim swap cycle** (in this example)
- Attack is **repeatable** — Alice can re-spike `netPriceImpact` after each decay cycle
- **Higher LP dominance = cheaper attack** — at 95% LP share, net cost drops to $0.43
- Works on any pool with dynamic fees enabled and a dominant LP

## Proof of Concept

### Test Configuration

```solidity
// Pool: 1M USDC + 1M USDT, dynamic fee
DexKey memory dexKey_ = DexKey({
    token0: address(USDT),
    token1: address(USDC),
    fee: type(uint24).max,  // Dynamic Fee Flag
    tickSpacing: 1,
    controller: address(mockController)
});

// Fee config: minFee=0.01%, maxFee=0.2%, decay=60s, sensitivity=1
FluidDexV2D3ControllerModule.updateFeeVersion1(
    dexKey_, 60, 1, 100, 2000
);
```

### Test Output

```
=== Testing consecutive swaps without time delay ===
First swap fee: 2508384       ← Alice's wash trade 1 ($2.51)
Second swap fee: 5998204      ← Alice's wash trade 2 ($6.00)
Total consecutive swaps fee: 8506588   ← Alice's total cost ($8.51)

=== Testing swaps with time delay ===
First swap fee: 9975024       ← Bob's swap 3 ($9.98) — INFLATED!
Second swap fee: 7974431      ← Bob's swap 4 after 30s ($7.97) — still inflated
Total delayed swaps fee: 17949455     ← Bob's total cost ($17.95)
```

**Fee comparison:** Bob pays **$17.95** vs Alice's **$8.51** on a clean pool → **2.1× markup**.

### Test File

Full PoC in: [d3Test.t.sol — testDynamicFeeBehaviorComparison2](file:///home/web3/projects/2026-01-fluid-dex-v2-MKVEERENDRA/fluid-contracts/test/foundry/dexV2/d3/d3Test.t.sol)

## Root Cause

The dynamic fee mechanism stores `netPriceImpact` as a **global pool variable** in `dexVariables2`. Any swap — including wash trades by the dominant LP — increases this variable. The protocol does not distinguish between:

- **Organic trading** (genuine price discovery)
- **Wash trading** (dominant LP manipulating the fee state)

Combined with the LP fee distribution model (fees go proportionally to LPs), a dominant LP effectively pays themselves most of their own wash-trade costs while poisoning the fee state for subsequent traders.

## Recommendation

1. **Add wash-trade detection:** Track per-address swap frequency and discount `netPriceImpact` updates from addresses that are also major LPs in the same pool.
2. **Cap LP fee share for swappers:** If `msg.sender` is an LP with >X% share AND is doing a swap, reduce their LP fee share on that swap to prevent self-dealing.
3. **Use TWAP-based dynamic fees:** Instead of reacting instantly to `netPriceImpact`, use a time-weighted average that smooths out short-term manipulation.
4. **Controller mitigation:** The `fetchDynamicFee` callback gives controllers the ability to override fees. Controllers should implement anti-manipulation logic that detects rapid same-direction swaps from dominant LPs.




```solidity
    function shouldTestDynamicFeeDelayedSwapsCallbackImplementation2() public returns (bytes memory returnData_) {
        // Deploy mock controller
        mockController = new MockController();

        // Initialize Pool with identical configuration
        DexKey memory dexKey_ = DexKey({
            token0: address(USDT),
            token1: address(USDC),
            fee: type(uint24).max, // Dynamic Fee Flag
            tickSpacing: 1,
            controller: address(mockController)
        });
        _initialize(dexKey_, (1 << 96));

        // Add identical liquidity
        DepositParams memory depositParams_ = DepositParams({
            dexKey: dexKey_,
            tickLower: -100,
            tickUpper: 100,
            positionSalt: bytes32("0x1"),
            amount0: 1000000 * 1e6,
            amount1: 1000000 * 1e6,
            amount0Min: 0,
            amount1Min: 0
        });
        _deposit(dexKey_, depositParams_);

        uint256 initialTime = block.timestamp;
  
        // Configure identical dynamic fee parameters
        vm.warp(initialTime);
        vm.prank(address(mockController));
        dexV2.operate(
            DEX_TYPE,
            CONTROLLER_MODULE_ID,
            abi.encodeWithSelector(
                FluidDexV2D3ControllerModule.updateFeeVersion1.selector,
                dexKey_, 60, 1, 100, 2000
            )
        );
         {
                console2.log("=== Testing consecutive swaps without time delay ===");
  
        // Execute two identical swaps consecutively
        bytes memory controllerData_ = abi.encode(false, 100, true);
        SwapInParams memory swapParams_ = SwapInParams({
            dexKey: dexKey_,
            swap0To1: true,
            amountIn: 20000 * 1e6, // 25 USDT
            amountOutMin: 0,
            controllerData: controllerData_
        });
  
        (,, uint256 firstSwapFee_) = _swapIn(dexKey_, swapParams_);
        console2.log("First swap fee:", _toString(firstSwapFee_));

        // Second swap immediately after first
        (,, uint256 secondSwapFee_) = _swapIn(dexKey_, swapParams_);
        console2.log("Second swap fee:", _toString(secondSwapFee_));
  
        uint256 totalConsecutiveFee_ = firstSwapFee_ + secondSwapFee_;
        console2.log("Total consecutive swaps fee:", _toString(totalConsecutiveFee_));

        _clearPendingSupply(address(USDT));
        _clearPendingSupply(address(USDC));
        }

        console2.log("=== Testing swaps with time delay ===");
  
        // Execute first swap
        bytes memory controllerData_ = abi.encode(false, 100, true);
        SwapInParams memory swapParams_ = SwapInParams({
            dexKey: dexKey_,
            swap0To1: true,
            amountIn: 20000 * 1e6, // 25 USDT
            amountOutMin: 0,
            controllerData: controllerData_
        });
  
        (,, uint256 firstSwapFee_) = _swapIn(dexKey_, swapParams_);
        console2.log("First swap fee:", _toString(firstSwapFee_));

        // Wait for half the decay time (30 seconds out of 60)
        vm.warp(initialTime + 30);
  
        // Execute second swap after delay
        (,, uint256 secondSwapFee_) = _swapIn(dexKey_, swapParams_);
        console2.log("Second swap fee:", _toString(secondSwapFee_));
  
        uint256 totalDelayedFee_ = firstSwapFee_ + secondSwapFee_;
        console2.log("Total delayed swaps fee:", _toString(totalDelayedFee_));

        _clearPendingSupply(address(USDT));
        _clearPendingSupply(address(USDC));
    }

```


```markdown


  === Testing consecutive swaps without time delay ===
  First swap fee: 2508384
  Second swap fee: 5998204
  Total consecutive swaps fee: 8506588
  pendingSupply_ 1039999999999
  pendingSupply_ 960016484715
  === Testing swaps with time delay ===
  First swap fee: 9975024
  Second swap fee: 7974431
  Total delayed swaps fee: 17949455
  pendingSupply_ 40000000000
  pendingSupply_ -39958122693
** Consecutive swaps should incur higher total fees than delayed swaps **
```
