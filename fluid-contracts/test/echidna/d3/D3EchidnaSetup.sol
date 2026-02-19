//SPDX-License-Identifier: MIT
pragma solidity ^0.8.29;

import { IERC20 } from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import { SafeERC20 } from "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";

import { FluidDexV2 } from "../../../contracts/protocols/dexV2/base/core/main.sol";
import { FluidDexV2Proxy } from "../../../contracts/protocols/dexV2/base/proxy.sol";

import { FluidDexV2D3AdminModule } from "../../../contracts/protocols/dexV2/dexTypes/d3/admin/main.sol";
import { FluidDexV2D3ControllerModule } from "../../../contracts/protocols/dexV2/dexTypes/d3/core/controllerModule.sol";
import { FluidDexV2D3SwapModule } from "../../../contracts/protocols/dexV2/dexTypes/d3/core/swapModule.sol";
import { FluidDexV2D3UserModule } from "../../../contracts/protocols/dexV2/dexTypes/d3/core/userModule.sol";

import { DexKey, InitializeParams, DepositParams, WithdrawParams, SwapInParams, SwapOutParams } from "../../../contracts/protocols/dexV2/dexTypes/d3/other/structs.sol";

import { MockLiquidity } from "./MockLiquidity.sol";
import { MockERC20 } from "../common/MockERC20.sol";
import { EchidnaHelpers } from "../common/EchidnaHelpers.sol";

/// @title D3EchidnaSetup - Setup contract for D3 Echidna tests
/// @notice Deploys all required infrastructure and provides action helpers
contract D3EchidnaSetup is EchidnaHelpers {
    using SafeERC20 for IERC20;

    // Transient storage slots
    bytes32 constant PENDING_SUPPLY_SLOT = 0x1f9fe0a780efbf168c8fd810da059a7db6663cde8eba217dd821a7835cf20a90;
    
    // D3 constants
    uint256 internal constant DEX_TYPE_D3 = 3;
    uint256 internal constant SWAP_MODULE_ID = 1;
    uint256 internal constant USER_MODULE_ID = 2;
    uint256 internal constant CONTROLLER_MODULE_ID = 3;
    uint256 internal constant ADMIN_MODULE_ID = 1;
    
    // Tick constants
    int24 internal constant MIN_TICK = -524287;
    int24 internal constant MAX_TICK = 524287;
    int24 internal constant DEFAULT_TICK_LOWER = -100;
    int24 internal constant DEFAULT_TICK_UPPER = 100;
    
    // Core contracts
    FluidDexV2 public dexV2;
    MockLiquidity public liquidity;
    
    // D3 modules
    FluidDexV2D3AdminModule public d3AdminModule;
    FluidDexV2D3ControllerModule public d3ControllerModule;
    FluidDexV2D3SwapModule public d3SwapModule;
    FluidDexV2D3UserModule public d3UserModule;
    
    // Mock tokens
    MockERC20 public token0; // USDT-like (6 decimals)
    MockERC20 public token1; // USDC-like (6 decimals)
    
    // Default DexKey for testing
    DexKey public defaultDexKey;
    
    // Ghost variables for tracking
    uint256 public ghost_totalDeposits;
    uint256 public ghost_totalWithdraws;
    uint256 public ghost_totalSwapIns;
    uint256 public ghost_totalSwapOuts;
    uint256 public ghost_operationCount;
    uint256 public ghost_failedOps;
    
    // Pool state tracking
    bool public poolInitialized;
    bool public hasLiquidity;
    
    // Events for debugging
    event OperationSuccess(string operation, uint256 amount0, uint256 amount1);
    event OperationFailed(string operation, string reason);
    event InvariantCheck(string name, bool passed);

    constructor() {
        // Deploy mock liquidity layer
        liquidity = new MockLiquidity();
        
        // Deploy mock tokens
        token0 = new MockERC20("Tether USD", "USDT", 6);
        token1 = new MockERC20("USD Coin", "USDC", 6);
        
        // Mint initial tokens to this contract
        token0.mint(address(this), 1e12 * 1e6); // 1 trillion USDT
        token1.mint(address(this), 1e12 * 1e6); // 1 trillion USDC
        
        // Deploy DexV2 with proxy
        FluidDexV2 dexV2Implementation = new FluidDexV2(address(liquidity));
        FluidDexV2Proxy dexV2Proxy = new FluidDexV2Proxy(address(dexV2Implementation), "");
        dexV2 = FluidDexV2(payable(address(dexV2Proxy)));
        
        // Deploy D3 modules
        d3SwapModule = new FluidDexV2D3SwapModule(address(liquidity));
        d3UserModule = new FluidDexV2D3UserModule(address(liquidity));
        d3ControllerModule = new FluidDexV2D3ControllerModule(address(liquidity));
        d3AdminModule = new FluidDexV2D3AdminModule(address(liquidity));
        
        // Register D3 admin module
        dexV2.updateAuth(address(this), true);
        dexV2.updateDexTypeToAdminImplementation(DEX_TYPE_D3, ADMIN_MODULE_ID, address(d3AdminModule));
        
        // Whitelist this contract for D3 operations
        _whitelistUser(address(this), true);
        
        // Set up token approvals
        IERC20(address(token0)).approve(address(liquidity), type(uint256).max);
        IERC20(address(token1)).approve(address(liquidity), type(uint256).max);
        IERC20(address(token0)).approve(address(dexV2), type(uint256).max);
        IERC20(address(token1)).approve(address(dexV2), type(uint256).max);
        
        // Configure mock liquidity to accept these tokens
        liquidity.setTokenSupported(address(token0), true);
        liquidity.setTokenSupported(address(token1), true);
        
        // Create default DexKey
        defaultDexKey = DexKey({
            token0: address(token0),
            token1: address(token1),
            fee: 100, // 0.01%
            tickSpacing: 1,
            controller: address(0)
        });
        
        // Initialize the pool
        _initializePool();
    }
    
    // Accept ETH
    receive() external payable {}
    
    /// @notice Callback for DexV2 startOperation
    function startOperationCallback(bytes calldata data_) external returns (bytes memory) {
        (bool success, bytes memory result) = address(this).call(data_);
        require(success, "Callback call failed");
        return result;
    }
    
    /// @notice Callback for token transfers during settlement
    function dexCallback(address token_, address to_, uint256 amount_) external {
        IERC20(token_).safeTransfer(to_, amount_);
    }
    
    function _whitelistUser(address user_, bool isWhitelisted_) internal {
        bytes memory operateAdminData_ = abi.encodeWithSelector(
            FluidDexV2D3AdminModule.updateUserWhitelist.selector,
            user_,
            isWhitelisted_
        );
        dexV2.operateAdmin(DEX_TYPE_D3, ADMIN_MODULE_ID, operateAdminData_);
    }
    
    function _initializePool() internal {
        InitializeParams memory params_ = InitializeParams({
            dexKey: defaultDexKey,
            sqrtPriceX96: uint160(1 << 96) // Price = 1
        });
        
        bytes memory operateData_ = abi.encodeWithSelector(
            FluidDexV2D3UserModule.initialize.selector,
            params_
        );
        
        bytes memory callbackData_ = abi.encodeWithSelector(
            this._initializeCallback.selector,
            operateData_
        );
        
        try dexV2.startOperation(callbackData_) {
            poolInitialized = true;
        } catch {
            // Pool may already be initialized
        }
    }
    
    function _initializeCallback(bytes memory operateData_) external returns (bytes memory) {
        return dexV2.operate(DEX_TYPE_D3, USER_MODULE_ID, operateData_);
    }
    
    /// @notice Clear pending supply for a token
    function _clearPendingSupply(address token_) internal {
        int256 pendingSupply_ = _getPendingSupply(address(this), token_);
        
        if (pendingSupply_ != 0) {
            if (pendingSupply_ > 0) {
                // We owe tokens to the DEX
                dexV2.settle(token_, pendingSupply_, 0, 0, address(this), true);
            } else {
                // DEX owes us tokens
                dexV2.settle(token_, pendingSupply_, 0, 0, address(this), true);
            }
        }
    }
    
    function _getPendingSupply(address user_, address token_) internal view returns (int256) {
        return int256(dexV2.readFromTransientStorage(keccak256(abi.encode(PENDING_SUPPLY_SLOT, user_, token_))));
    }
    
    /// @notice Deposit liquidity to the pool
    function _deposit(uint256 amount0_, uint256 amount1_) internal returns (bool success_) {
        if (!poolInitialized) return false;
        
        amount0_ = clampToRange(amount0_, 1e3, 1e9 * 1e6); // 0.001 to 1B
        amount1_ = clampToRange(amount1_, 1e3, 1e9 * 1e6);
        
        DepositParams memory params_ = DepositParams({
            dexKey: defaultDexKey,
            tickLower: DEFAULT_TICK_LOWER,
            tickUpper: DEFAULT_TICK_UPPER,
            positionSalt: bytes32("0x1"),
            amount0: amount0_,
            amount1: amount1_,
            amount0Min: 0,
            amount1Min: 0
        });
        
        bytes memory callbackData_ = abi.encodeWithSelector(
            this._depositCallback.selector,
            params_
        );
        
        try dexV2.startOperation(callbackData_) {
            ghost_totalDeposits += amount0_ + amount1_;
            ghost_operationCount++;
            hasLiquidity = true;
            emit OperationSuccess("deposit", amount0_, amount1_);
            return true;
        } catch Error(string memory reason) {
            ghost_failedOps++;
            emit OperationFailed("deposit", reason);
            return false;
        } catch {
            ghost_failedOps++;
            emit OperationFailed("deposit", "unknown");
            return false;
        }
    }
    
    function _depositCallback(DepositParams memory params_) external returns (bytes memory) {
        bytes memory operateData_ = abi.encodeWithSelector(
            FluidDexV2D3UserModule.deposit.selector,
            params_
        );
        bytes memory result_ = dexV2.operate(DEX_TYPE_D3, USER_MODULE_ID, operateData_);
        _clearPendingSupply(address(token0));
        _clearPendingSupply(address(token1));
        return result_;
    }
    
    /// @notice Withdraw liquidity from the pool
    function _withdraw(uint256 amount0_, uint256 amount1_) internal returns (bool success_) {
        if (!poolInitialized || !hasLiquidity) return false;
        
        amount0_ = clampToRange(amount0_, 1e3, 1e8 * 1e6);
        amount1_ = clampToRange(amount1_, 1e3, 1e8 * 1e6);
        
        WithdrawParams memory params_ = WithdrawParams({
            dexKey: defaultDexKey,
            tickLower: DEFAULT_TICK_LOWER,
            tickUpper: DEFAULT_TICK_UPPER,
            positionSalt: bytes32("0x1"),
            amount0: amount0_,
            amount1: amount1_,
            amount0Min: 0,
            amount1Min: 0
        });
        
        bytes memory callbackData_ = abi.encodeWithSelector(
            this._withdrawCallback.selector,
            params_
        );
        
        try dexV2.startOperation(callbackData_) {
            ghost_totalWithdraws += amount0_ + amount1_;
            ghost_operationCount++;
            emit OperationSuccess("withdraw", amount0_, amount1_);
            return true;
        } catch Error(string memory reason) {
            ghost_failedOps++;
            emit OperationFailed("withdraw", reason);
            return false;
        } catch {
            ghost_failedOps++;
            emit OperationFailed("withdraw", "unknown");
            return false;
        }
    }
    
    function _withdrawCallback(WithdrawParams memory params_) external returns (bytes memory) {
        bytes memory operateData_ = abi.encodeWithSelector(
            FluidDexV2D3UserModule.withdraw.selector,
            params_
        );
        bytes memory result_ = dexV2.operate(DEX_TYPE_D3, USER_MODULE_ID, operateData_);
        _clearPendingSupply(address(token0));
        _clearPendingSupply(address(token1));
        return result_;
    }
    
    /// @notice Execute swap in
    function _swapIn(bool swap0To1_, uint256 amountIn_) internal returns (bool success_) {
        if (!poolInitialized || !hasLiquidity) return false;
        
        amountIn_ = clampToRange(amountIn_, 1e3, 1e7 * 1e6); // Max 10M
        
        SwapInParams memory params_ = SwapInParams({
            dexKey: defaultDexKey,
            swap0To1: swap0To1_,
            amountIn: amountIn_,
            amountOutMin: 0,
            controllerData: ""
        });
        
        bytes memory callbackData_ = abi.encodeWithSelector(
            this._swapInCallback.selector,
            params_
        );
        
        try dexV2.startOperation(callbackData_) {
            ghost_totalSwapIns++;
            ghost_operationCount++;
            emit OperationSuccess("swapIn", amountIn_, 0);
            return true;
        } catch Error(string memory reason) {
            ghost_failedOps++;
            emit OperationFailed("swapIn", reason);
            return false;
        } catch {
            ghost_failedOps++;
            emit OperationFailed("swapIn", "unknown");
            return false;
        }
    }
    
    function _swapInCallback(SwapInParams memory params_) external returns (bytes memory) {
        bytes memory operateData_ = abi.encodeWithSelector(
            FluidDexV2D3SwapModule.swapIn.selector,
            params_
        );
        bytes memory result_ = dexV2.operate(DEX_TYPE_D3, SWAP_MODULE_ID, operateData_);
        _clearPendingSupply(address(token0));
        _clearPendingSupply(address(token1));
        return result_;
    }
    
    /// @notice Execute swap out
    function _swapOut(bool swap0To1_, uint256 amountOut_) internal returns (bool success_) {
        if (!poolInitialized || !hasLiquidity) return false;
        
        amountOut_ = clampToRange(amountOut_, 1e3, 1e6 * 1e6); // Max 1M
        
        SwapOutParams memory params_ = SwapOutParams({
            dexKey: defaultDexKey,
            swap0To1: swap0To1_,
            amountOut: amountOut_,
            amountInMax: type(uint256).max,
            controllerData: ""
        });
        
        bytes memory callbackData_ = abi.encodeWithSelector(
            this._swapOutCallback.selector,
            params_
        );
        
        try dexV2.startOperation(callbackData_) {
            ghost_totalSwapOuts++;
            ghost_operationCount++;
            emit OperationSuccess("swapOut", 0, amountOut_);
            return true;
        } catch Error(string memory reason) {
            ghost_failedOps++;
            emit OperationFailed("swapOut", reason);
            return false;
        } catch {
            ghost_failedOps++;
            emit OperationFailed("swapOut", "unknown");
            return false;
        }
    }
    
    function _swapOutCallback(SwapOutParams memory params_) external returns (bytes memory) {
        bytes memory operateData_ = abi.encodeWithSelector(
            FluidDexV2D3SwapModule.swapOut.selector,
            params_
        );
        bytes memory result_ = dexV2.operate(DEX_TYPE_D3, SWAP_MODULE_ID, operateData_);
        _clearPendingSupply(address(token0));
        _clearPendingSupply(address(token1));
        return result_;
    }
}
