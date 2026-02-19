//SPDX-License-Identifier: MIT
pragma solidity ^0.8.29;

import { SafeERC20 } from "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";
import { IERC20 } from "@openzeppelin/contracts/token/ERC20/IERC20.sol";

import { IDexV2Callbacks } from "../../../../contracts/protocols/dexV2/base/other/interfaces.sol";
import { IFluidDexV2 } from "../../../../contracts/protocols/dexV2/interfaces/iDexV2.sol";
import { FluidDexV2D4UserModule } from "../../../../contracts/protocols/dexV2/dexTypes/d4/core/userModule.sol";
import { FluidDexV2D4SwapModule } from "../../../../contracts/protocols/dexV2/dexTypes/d4/core/swapModule.sol";
import "../../../../contracts/protocols/dexV2/dexTypes/d4/other/structs.sol";
import "../../../../contracts/protocols/dexV2/dexTypes/common/d3d4common/structs.sol";

contract DexV2D4FuzzingActor is IDexV2Callbacks {
    using SafeERC20 for IERC20;

    address internal constant NATIVE_TOKEN_ADDRESS = 0xEeeeeEeeeEeEeeEeEeEeeEEEeeeeEeeeeeeeEEeE;

    bytes32 internal constant PENDING_SUPPLY_SLOT =
        0x1f9fe0a780efbf168c8fd810da059a7db6663cde8eba217dd821a7835cf20a90;

    bytes32 internal constant PENDING_BORROW_SLOT =
        0xc635a7f3d9cd0b7d4d1f19812847a3c1f84d9f5e2122dad3be5b18f057c49939;

    uint256 internal constant DEX_TYPE = 4;
    uint256 internal constant SWAP_MODULE_ID = 1;
    uint256 internal constant USER_MODULE_ID = 2;

    IFluidDexV2 public immutable dexV2;
    address public immutable liquidity;
    IERC20 public immutable USDT;
    IERC20 public immutable USDC;

    constructor(IFluidDexV2 dexV2_, address liquidity_, IERC20 usdt_, IERC20 usdc_) {
        dexV2 = dexV2_;
        liquidity = liquidity_;
        USDT = usdt_;
        USDC = usdc_;

        USDT.approve(liquidity_, type(uint256).max);
        USDC.approve(liquidity_, type(uint256).max);
    }

    function startOperationCallback(bytes calldata data_) external returns (bytes memory) {
        (bool success, bytes memory result) = address(this).call(data_);
        require(success, "Callback call failed");
        return result;
    }

    function dexCallback(address token_, address to_, uint256 amount_) external {
        IERC20(token_).safeTransfer(to_, amount_);
    }

    function initialize(DexKey memory dexKey_, uint256 sqrtPriceX96_) external {
        bytes memory data_ = abi.encodeWithSelector(this._initializeCallback.selector, dexKey_, sqrtPriceX96_);
        dexV2.startOperation(data_);
    }

    function _initializeCallback(DexKey memory dexKey_, uint256 sqrtPriceX96_) external returns (bytes memory) {
        InitializeParams memory params_ = InitializeParams({ dexKey: dexKey_, sqrtPriceX96: sqrtPriceX96_ });
        bytes memory operateData_ = abi.encodeWithSelector(FluidDexV2D4UserModule.initialize.selector, params_);
        return dexV2.operate(DEX_TYPE, USER_MODULE_ID, operateData_);
    }

    function borrow(BorrowParams memory params_)
        external
        returns (uint256 amount0_, uint256 amount1_, uint256 feeAccruedToken0_, uint256 feeAccruedToken1_, uint256 liquidityIncreaseRaw_)
    {
        bytes memory data_ = abi.encodeWithSelector(this._borrowCallback.selector, params_);
        bytes memory returnData_ = dexV2.startOperation(data_);
        (amount0_, amount1_, feeAccruedToken0_, feeAccruedToken1_, liquidityIncreaseRaw_) = abi.decode(
            returnData_,
            (uint256, uint256, uint256, uint256, uint256)
        );
    }

    function _borrowCallback(BorrowParams memory params_) external returns (bytes memory returnData_) {
        bytes memory operateData_ = abi.encodeWithSelector(FluidDexV2D4UserModule.borrow.selector, params_);
        returnData_ = dexV2.operate(DEX_TYPE, USER_MODULE_ID, operateData_);
        _clearPendingTransfers(address(USDT));
        _clearPendingTransfers(address(USDC));
    }

    function payback(PaybackParams memory params_)
        external
        returns (uint256 amount0_, uint256 amount1_, uint256 feeAccruedToken0_, uint256 feeAccruedToken1_, uint256 liquidityDecreaseRaw_)
    {
        bytes memory data_ = abi.encodeWithSelector(this._paybackCallback.selector, params_);
        bytes memory returnData_ = dexV2.startOperation(data_);
        (amount0_, amount1_, feeAccruedToken0_, feeAccruedToken1_, liquidityDecreaseRaw_) = abi.decode(
            returnData_,
            (uint256, uint256, uint256, uint256, uint256)
        );
    }

    function _paybackCallback(PaybackParams memory params_) external returns (bytes memory returnData_) {
        bytes memory operateData_ = abi.encodeWithSelector(FluidDexV2D4UserModule.payback.selector, params_);
        returnData_ = dexV2.operate(DEX_TYPE, USER_MODULE_ID, operateData_);
        _clearPendingTransfers(address(USDT));
        _clearPendingTransfers(address(USDC));
    }

    function swapIn(SwapInParams memory params_) external returns (uint256 amountOut_, uint256 protocolFeeCharged_, uint256 lpFeeCharged_) {
        bytes memory data_ = abi.encodeWithSelector(this._swapInCallback.selector, params_);
        bytes memory returnData_ = dexV2.startOperation(data_);
        (amountOut_, protocolFeeCharged_, lpFeeCharged_) = abi.decode(returnData_, (uint256, uint256, uint256));
    }

    function _swapInCallback(SwapInParams memory params_) external returns (bytes memory returnData_) {
        bytes memory operateData_ = abi.encodeWithSelector(FluidDexV2D4SwapModule.swapIn.selector, params_);
        returnData_ = dexV2.operate(DEX_TYPE, SWAP_MODULE_ID, operateData_);
        _clearPendingTransfers(address(USDT));
        _clearPendingTransfers(address(USDC));
    }

    function swapOut(SwapOutParams memory params_)
        external
        returns (uint256 amountIn_, uint256 protocolFeeCharged_, uint256 lpFeeCharged_)
    {
        bytes memory data_ = abi.encodeWithSelector(this._swapOutCallback.selector, params_);
        bytes memory returnData_ = dexV2.startOperation(data_);
        (amountIn_, protocolFeeCharged_, lpFeeCharged_) = abi.decode(returnData_, (uint256, uint256, uint256));
    }

    function _swapOutCallback(SwapOutParams memory params_) external returns (bytes memory returnData_) {
        bytes memory operateData_ = abi.encodeWithSelector(FluidDexV2D4SwapModule.swapOut.selector, params_);
        returnData_ = dexV2.operate(DEX_TYPE, SWAP_MODULE_ID, operateData_);
        _clearPendingTransfers(address(USDT));
        _clearPendingTransfers(address(USDC));
    }

    function _getPendingSupply(address token_) internal view returns (int256) {
        return int256(dexV2.readFromTransientStorage(keccak256(abi.encode(PENDING_SUPPLY_SLOT, address(this), token_))));
    }

    function _getPendingBorrow(address token_) internal view returns (int256) {
        return int256(dexV2.readFromTransientStorage(keccak256(abi.encode(PENDING_BORROW_SLOT, address(this), token_))));
    }

    function _clearPendingTransfers(address token_) internal {
        int256 pendingSupply_ = _getPendingSupply(token_);
        int256 pendingBorrow_ = _getPendingBorrow(token_);

        uint256 amountToSend_;
        if (pendingSupply_ > 0) amountToSend_ += uint256(pendingSupply_);
        if (pendingBorrow_ < 0) amountToSend_ += uint256(-pendingBorrow_);

        if (token_ != NATIVE_TOKEN_ADDRESS && amountToSend_ > 0) {
            IERC20(token_).approve(liquidity, amountToSend_);
        }

        if (pendingSupply_ != 0 || pendingBorrow_ != 0) {
            if (token_ == NATIVE_TOKEN_ADDRESS) {
                dexV2.settle{value: amountToSend_}(token_, pendingSupply_, pendingBorrow_, 0, address(this), true);
            } else {
                dexV2.settle(token_, pendingSupply_, pendingBorrow_, 0, address(this), true);
            }
        }
    }

    receive() external payable {}
}
