# Finding: Dynamic Fee Invariant Failure in High Minimum Fee Regimes (Floor Clipping)

### Description

The Fluid DEX V2 dynamic fee mechanism is designed to satisfy the economic security invariant:
`Fee(Consecutive Swaps) > Fee(Delayed Swaps)`
This ensures that rapid, manipulative price movements are penalized more heavily ("surge pricing") than organic, spread-out trading which allows for arbitrage and price discovery in between.

However, a **failure mode** exists where this invariant breaks down:
`Fee(Consecutive Swaps) == Fee(Delayed Swaps)`

This occurs when the configured `minFee` (static floor) is **higher** than the dynamic fee component calculated from the realized price impact of the swaps. In this regime, the dynamic fee logic is effectively bypassed (clamped), and all swaps are charged the static `minFee`, removing the intended penalty for rapid consecutive trading.

### Technical Details

The dynamic fee is calculated as:

```solidity
calculatedFee = baseDynamicFee + (netPriceImpact / priceImpactToFeeDivisionFactor)
finalFee = max(minFee, calculatedFee)
```

The invariant failure happens when:
`calculatedFee(Consecutive) < minFee` AND `calculatedFee(Delayed) < minFee`

In this case:

1. **Consecutive Swaps:**

   - Swap 1: `calculatedFee1 < minFee` → pays `minFee`
   - Swap 2 (Immediate): `calculatedFee2` increases due to accumulated `netPriceImpact`, but if `calculatedFee2` is still `< minFee` → pays `minFee`
   - **Total:** `2 * minFee`
2. **Delayed Swaps:**

   - Swap 1: `calculatedFee1 < minFee` → pays `minFee`
   - Wait (Decay): `netPriceImpact` decreases
   - Swap 2: `calculatedFee2` (lower than consecutive case) is definitely `< minFee` → pays `minFee`
   - **Total:** `2 * minFee`

**Result:** Both scenarios pay identical fees (`2 * minFee`), meaning there is **zero penalty** for the consecutive trader, despite them moving the price rapidly.

### Proof of Concept (PoC)

The behavior was reproduced in `DexV2D3Test` with the following parameters:

- **Liquidity:** 1,000,000 USDC / 1,000,000 USDT (Deep Liquidity)
- **Swap Amount:** 20,000 USDT (Small relative to liquidity, ~2% impact)
- **Config:** `minFee = 500` (0.05%), `maxDecayTime = 60`
- **Factor:** `priceImpactToFeeDivisionFactor = 1`

**Outcome:**

- **Consecutive Swaps:** Paid `19996010` (total fee)
- **Delayed Swaps:** Paid `19996010` (total fee)
- **Difference:** 0

Because the 20k swap created a price impact that mapped to a dynamic fee < 0.05%, the `minFee` floor clamped both scenarios to the same cost.

### Impact and Risk

- **Severity:** Low / Informational
- **Risk:** In pools with very deep liquidity or high `minFee` settings, the anti-manipulation protection of dynamic fees is dormant. An attacker can execute consecutive swaps without paying the "surge pricing" penalty, as long as they stay within the `minFee` envelope. This reduces the cost of manipulation for small-to-medium sized attacks.
- **Likelihood:** High in stablecoin pools or during low volatility periods.

### Recommendation

Protocol governors must be aware that the `minFee` acts as a "silence threshold" for the dynamic fee mechanism.

1. Ensure `minFee` is set low enough relative to the expected volatility and liquidity depth.
2. If `minFee` must be high, understand that the dynamic fee protection is **inactive** until volatility exceeds that floor.
3. Consider implementing a "minimum dynamic add-on" where `finalFee = minFee + dynamicComponent` instead of `max(minFee, dynamicComponent)`, ensuring that volatility *always* adds a cost, even below the floor.



```solidity

   function shouldTestDynamicFeeConsecutiveSwapsCallbackImplementation2() public returns (bytes memory returnData_) {
        // Deploy mock controller
        mockController = new MockController();

        // Initialize Pool with dynamic fee configuration
        DexKey memory dexKey_ = DexKey({
            token0: address(USDT),
            token1: address(USDC),
            fee: type(uint24).max, // Dynamic Fee Flag
            tickSpacing: 1,
            controller: address(mockController)
        });
        _initialize(dexKey_, (1 << 96));

        // Add Liquidity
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
  
        // Configure inbuilt dynamic fee: maxDecayTime=60, priceImpactToFeeDivisionFactor=1, minFee=100, maxFee=2000
        vm.warp(initialTime);
        vm.prank(address(mockController));
        dexV2.operate(
            DEX_TYPE,
            CONTROLLER_MODULE_ID,
            abi.encodeWithSelector(
                FluidDexV2D3ControllerModule.updateFeeVersion1.selector,
                dexKey_, 60, 1, 500, 2000
            )
        );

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
                dexKey_, 60, 1, 500, 2000
            )
        );
  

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

    function testDynamicFeeConsecutiveSwaps2() public {
        bytes memory data_ = abi.encodeWithSelector(this.shouldTestDynamicFeeConsecutiveSwapsCallbackImplementation2.selector);
        dexV2.startOperation(data_);
    }

    function testDynamicFeeDelayedSwaps2() public {
        bytes memory data_ = abi.encodeWithSelector(this.shouldTestDynamicFeeDelayedSwapsCallbackImplementation2.selector);
        dexV2.startOperation(data_);
    }

    function testDynamicFeeBehaviorComparison2() public {
        console2.log("=== Dynamic Fee Behavior Test ===");
        console2.log("Testing if dynamic fees properly incentivize spaced-out trading...");
  
        // Test consecutive swaps
        testDynamicFeeConsecutiveSwaps2();
  
        // Test delayed swaps  
        testDynamicFeeDelayedSwaps2();
  
        console2.log("=== Expected Behavior ===");
        console2.log("Consecutive swaps should incur higher total fees than delayed swaps");
    }
```


```markdown
Ran 1 test for test/foundry/dexV2/d3/d3Test.t.sol:DexV2D3Test
[PASS] testDynamicFeeBehaviorComparison2() (gas: 3861457)
Logs:
Running LiquidityBaseTest with mainnet resolver and modules
  === Dynamic Fee Behavior Test ===
  Testing if dynamic fees properly incentivize spaced-out trading...
  === Testing consecutive swaps without time delay ===
  First swap fee: 9999002
  Second swap fee: 9997008
  Total consecutive swaps fee: 19996010
  pendingSupply_ 1039999999999
  pendingSupply_ 960027974137
  === Testing swaps with time delay ===
  First swap fee: 9999002
  Second swap fee: 9997008
  Total delayed swaps fee: 19996010
  pendingSupply_ 1039999999999
  pendingSupply_ 960027974137
  === Expected Behavior ===
  Consecutive swaps should incur higher total fees than delayed swaps
```
