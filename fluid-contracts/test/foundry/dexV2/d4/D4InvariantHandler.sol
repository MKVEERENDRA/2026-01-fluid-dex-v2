//SPDX-License-Identifier: MIT
pragma solidity ^0.8.29;

import "forge-std/Test.sol";

import { SafeERC20 } from "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";
import { IERC20 } from "@openzeppelin/contracts/token/ERC20/IERC20.sol";

import { IFluidDexV2 } from "../../../../contracts/protocols/dexV2/interfaces/iDexV2.sol";
import "../../../../contracts/protocols/dexV2/dexTypes/d4/other/structs.sol";
import "../../../../contracts/protocols/dexV2/dexTypes/common/d3d4common/structs.sol";
import { DexV2D3D4CommonSlotsLink as D3DSL } from "../../../../contracts/libraries/dexV2D3D4CommonSlotsLink.sol";
import { DexV2D4FuzzingActor } from "./DexV2D4FuzzingActor.sol";

contract D4InvariantHandler is Test {
    using SafeERC20 for IERC20;

    IFluidDexV2 public immutable dexV2;
    address public immutable liquidity;
    IERC20 public immutable USDT;
    IERC20 public immutable USDC;

    uint256 internal constant MAX_BORROW = 1000 * 1e6;
    uint256 internal constant MAX_SWAP = 100 * 1e6;

    DexV2D4FuzzingActor[] internal _actors;

    DexKey public dexKey;
    bool public initialized;

    uint256 internal constant DEX_TYPE = 4;
    uint256 internal constant X72 = 0xFFFFFFFFFFFFFFFFFF;
    uint256 internal constant DEFAULT_EXPONENT_SIZE = 8;
    uint256 internal constant DEFAULT_EXPONENT_MASK = 0xFF;

    uint256 public ghost_totalBorrowsUSDT;
    uint256 public ghost_totalBorrowsUSDC;
    uint256 public ghost_totalPaybacksUSDT;
    uint256 public ghost_totalPaybacksUSDC;
    uint256 public ghost_totalSwapInUSDT;
    uint256 public ghost_totalSwapInUSDC;
    uint256 public ghost_totalSwapOutUSDT;
    uint256 public ghost_totalSwapOutUSDC;
    uint256 public ghost_totalFeesUSDT;
    uint256 public ghost_totalFeesUSDC;
    uint256 public ghost_operationCount;

    uint256 public ghost_zeroBorrows;
    uint256 public ghost_zeroPaybacks;
    uint256 public ghost_zeroSwaps;

    mapping(address => uint256) internal _actorNetBorrowsUSDT;
    mapping(address => uint256) internal _actorNetBorrowsUSDC;
    mapping(address => int24) internal _actorTickLower;
    mapping(address => int24) internal _actorTickUpper;
    mapping(address => bool) internal _actorHasPosition;

    constructor(address dexV2_, address liquidity_, address usdt_, address usdc_) {
        dexV2 = IFluidDexV2(dexV2_);
        liquidity = liquidity_;
        USDT = IERC20(usdt_);
        USDC = IERC20(usdc_);

        dexKey = DexKey({ token0: usdt_, token1: usdc_, fee: 100, tickSpacing: 1, controller: address(0) });

        for (uint256 i = 0; i < 5; i++) {
            DexV2D4FuzzingActor actor_ = new DexV2D4FuzzingActor(dexV2, liquidity_, USDT, USDC);
            _actors.push(actor_);

            deal(usdt_, address(actor_), 10_000 * 1e6);
            deal(usdc_, address(actor_), 10_000 * 1e6);
        }
    }

    function getActors() external view returns (address[] memory a_) {
        a_ = new address[](_actors.length);
        for (uint256 i = 0; i < _actors.length; i++) {
            a_[i] = address(_actors[i]);
        }
    }

    function _pickActor(uint256 seed_) internal view returns (DexV2D4FuzzingActor) {
        return _actors[bound(seed_, 0, _actors.length - 1)];
    }

    function _ensureInitialized() internal {
        if (!initialized) {
            this.initializePool();
        }
    }

    function initializePool() external {
        if (initialized) return;
        initialized = true;

        _actors[0].initialize(dexKey, (1 << 96));

        BorrowParams memory p_ = BorrowParams({
            dexKey: dexKey,
            tickLower: -100,
            tickUpper: 100,
            positionSalt: bytes32("0x1"),
            amount0: 1_000 * 1e6,
            amount1: 1_000 * 1e6,
            amount0Min: 0,
            amount1Min: 0
        });
        _actors[0].borrow(p_);

        _actorTickLower[address(_actors[0])] = -100;
        _actorTickUpper[address(_actors[0])] = 100;
        _actorHasPosition[address(_actors[0])] = true;
        _actorNetBorrowsUSDT[address(_actors[0])] += 1_000 * 1e6;
        _actorNetBorrowsUSDC[address(_actors[0])] += 1_000 * 1e6;
    }

    function borrow(uint256 amount0_, uint256 amount1_, int24 tickLower_, int24 tickUpper_, uint256 actorSeed_) external {
        _ensureInitialized();
        amount0_ = bound(amount0_, 1, MAX_BORROW);
        amount1_ = bound(amount1_, 1, MAX_BORROW);

        tickLower_ = int24(bound(int256(tickLower_), -4000, 0));
        tickUpper_ = int24(bound(int256(tickUpper_), 1, 4000));

        DexV2D4FuzzingActor actor_ = _pickActor(actorSeed_);

        BorrowParams memory p_ = BorrowParams({
            dexKey: dexKey,
            tickLower: tickLower_,
            tickUpper: tickUpper_,
            positionSalt: bytes32("0x1"),
            amount0: amount0_,
            amount1: amount1_,
            amount0Min: 0,
            amount1Min: 0
        });

        try actor_.borrow(p_) returns (uint256 a0, uint256 a1, uint256 f0, uint256 f1, uint256) {
            ghost_totalBorrowsUSDT += a0;
            ghost_totalBorrowsUSDC += a1;
            ghost_totalFeesUSDT += f0;
            ghost_totalFeesUSDC += f1;
            _actorNetBorrowsUSDT[address(actor_)] += a0;
            _actorNetBorrowsUSDC[address(actor_)] += a1;
            _actorTickLower[address(actor_)] = tickLower_;
            _actorTickUpper[address(actor_)] = tickUpper_;
            _actorHasPosition[address(actor_)] = true;
            ghost_operationCount++;
        } catch {
            ghost_zeroBorrows++;
        }
    }

    function payback(uint256 amount0_, uint256 amount1_, uint256 actorSeed_) external {
        _ensureInitialized();
        DexV2D4FuzzingActor actor_ = _pickActor(actorSeed_);

        if (!_actorHasPosition[address(actor_)]) {
            ghost_zeroPaybacks++;
            return;
        }

        int24 tickLower_ = _actorTickLower[address(actor_)];
        int24 tickUpper_ = _actorTickUpper[address(actor_)];

        uint256 net0_ = _actorNetBorrowsUSDT[address(actor_)];
        uint256 net1_ = _actorNetBorrowsUSDC[address(actor_)];
        if (net0_ == 0 && net1_ == 0) {
            ghost_zeroPaybacks++;
            return;
        }

        amount0_ = net0_ == 0 ? 0 : bound(amount0_, 1, net0_);
        amount1_ = net1_ == 0 ? 0 : bound(amount1_, 1, net1_);

        PaybackParams memory p_ = PaybackParams({
            dexKey: dexKey,
            tickLower: tickLower_,
            tickUpper: tickUpper_,
            positionSalt: bytes32("0x1"),
            amount0: amount0_,
            amount1: amount1_,
            amount0Min: 0,
            amount1Min: 0
        });

        try actor_.payback(p_) returns (uint256 a0, uint256 a1, uint256 f0, uint256 f1, uint256) {
            ghost_totalPaybacksUSDT += a0;
            ghost_totalPaybacksUSDC += a1;
            ghost_totalFeesUSDT += f0;
            ghost_totalFeesUSDC += f1;

            if (a0 >= _actorNetBorrowsUSDT[address(actor_)]) _actorNetBorrowsUSDT[address(actor_)] = 0;
            else _actorNetBorrowsUSDT[address(actor_)] -= a0;

            if (a1 >= _actorNetBorrowsUSDC[address(actor_)]) _actorNetBorrowsUSDC[address(actor_)] = 0;
            else _actorNetBorrowsUSDC[address(actor_)] -= a1;

            ghost_operationCount++;
        } catch {
            ghost_zeroPaybacks++;
        }
    }

    function swapIn(uint256 amountIn_, bool swap0To1_, uint256 actorSeed_) external {
        _ensureInitialized();
        amountIn_ = bound(amountIn_, 1, MAX_SWAP);

        DexV2D4FuzzingActor actor_ = _pickActor(actorSeed_);

        SwapInParams memory p_ = SwapInParams({
            dexKey: dexKey,
            swap0To1: swap0To1_,
            amountIn: amountIn_,
            amountOutMin: 0,
            controllerData: "0x"
        });

        try actor_.swapIn(p_) returns (uint256 amountOut, uint256 protocolFee, uint256 lpFee) {
            if (swap0To1_) {
                ghost_totalSwapInUSDT += amountIn_;
                ghost_totalSwapOutUSDC += amountOut;
                ghost_totalFeesUSDC += protocolFee + lpFee;
            } else {
                ghost_totalSwapInUSDC += amountIn_;
                ghost_totalSwapOutUSDT += amountOut;
                ghost_totalFeesUSDT += protocolFee + lpFee;
            }
            ghost_operationCount++;
        } catch {
            ghost_zeroSwaps++;
        }
    }

    function swapOut(uint256 amountOut_, bool swap0To1_, uint256 actorSeed_) external {
        _ensureInitialized();
        amountOut_ = bound(amountOut_, 1, MAX_SWAP);

        DexV2D4FuzzingActor actor_ = _pickActor(actorSeed_);

        SwapOutParams memory p_ = SwapOutParams({
            dexKey: dexKey,
            swap0To1: swap0To1_,
            amountOut: amountOut_,
            amountInMax: type(uint256).max,
            controllerData: "0x"
        });

        try actor_.swapOut(p_) returns (uint256 amountIn, uint256 protocolFee, uint256 lpFee) {
            if (swap0To1_) {
                ghost_totalSwapInUSDT += amountIn;
                ghost_totalSwapOutUSDC += amountOut_;
                ghost_totalFeesUSDT += protocolFee + lpFee;
            } else {
                ghost_totalSwapInUSDC += amountIn;
                ghost_totalSwapOutUSDT += amountOut_;
                ghost_totalFeesUSDC += protocolFee + lpFee;
            }
            ghost_operationCount++;
        } catch {
            ghost_zeroSwaps++;
        }
    }

    function getPoolReserves() external view returns (uint256 reserve0_, uint256 reserve1_) {
        bytes32 dexId_ = keccak256(abi.encode(dexKey));
        bytes32 slot_ = D3DSL.calculateDoubleMappingStorageSlot(
            D3DSL.DEX_V2_TOKEN_RESERVES_MAPPING_SLOT,
            bytes32(uint256(DEX_TYPE)),
            dexId_
        );
        uint256 packed_ = dexV2.readFromStorage(slot_);
        reserve0_ = uint256(uint128(packed_));
        reserve1_ = uint256(uint128(packed_ >> 128));
    }

    function getCurrentSqrtPriceX96() external view returns (uint256 sqrtPriceX96_) {
        bytes32 dexId_ = keccak256(abi.encode(dexKey));
        bytes32 slot_ = D3DSL.calculateDoubleMappingStorageSlot(D3DSL.DEX_V2_VARIABLES_SLOT, bytes32(uint256(DEX_TYPE)), dexId_);
        uint256 packed_ = dexV2.readFromStorage(slot_);
        uint256 temp_ = (packed_ >> D3DSL.BITS_DEX_V2_VARIABLES_CURRENT_SQRT_PRICE) & X72;
        sqrtPriceX96_ = (temp_ >> DEFAULT_EXPONENT_SIZE) << (temp_ & DEFAULT_EXPONENT_MASK);
    }

    function callSummary() external view {
        ghost_totalBorrowsUSDT;
    }
}
