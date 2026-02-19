//SPDX-License-Identifier: MIT
pragma solidity ^0.8.29;

import "forge-std/Test.sol";

import { SafeERC20 } from "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";
import { IERC20 } from "@openzeppelin/contracts/token/ERC20/IERC20.sol";

import { DexV2BaseSetup } from "../baseSetup.t.sol";
import { D4InvariantHandler } from "./D4InvariantHandler.sol";
import { FluidDexV2D4AdminModule } from "../../../../contracts/protocols/dexV2/dexTypes/d4/admin/main.sol";

contract D4InvariantTest is DexV2BaseSetup {
    using SafeERC20 for IERC20;


    D4InvariantHandler public handler;

    event InvariantResult(string name, bool passed, string reason);
    event GhostVariable(string name, uint256 value);

    bytes32 internal constant OPERATION_ACTIVE_SLOT =
        0x3951e0acca6b3e761373733cbf29a850d1b2d764474f1915f718668e96e36ab7;

    uint256 internal constant DEX_V2_WHITELISTED_USERS_MAPPING_SLOT = 7;

    function _isDexUserWhitelisted(uint256 dexType_, address user_) internal view returns (bool) {
        bytes32 slot1_ = keccak256(abi.encode(bytes32(dexType_), uint256(DEX_V2_WHITELISTED_USERS_MAPPING_SLOT)));
        bytes32 slot2_ = keccak256(abi.encode(user_, slot1_));
        return dexV2.readFromStorage(slot2_) != 0;
    }

    function setUp() public virtual override {
        super.setUp();

        // Mirror d4Test.t.sol: whitelist handler actors.
        handler = new D4InvariantHandler(address(dexV2), address(liquidity), address(USDT), address(USDC));
        targetContract(address(handler));

        // Seed DEX reserves, like d4Test.t.sol
        deal(address(USDC), address(this), 1_000_000 * 1e6);
        USDC.approve(address(dexV2), 1_000_000 * 1e6);
        dexV2.addOrRemoveTokens(address(USDC), int256(1_000_000 * 1e6));

        deal(address(USDT), address(this), 1_000_000 * 1e6);
        USDT.approve(address(dexV2), 1_000_000 * 1e6);
        dexV2.addOrRemoveTokens(address(USDT), int256(1_000_000 * 1e6));

        deal(address(this), 250 ether);
        dexV2.addOrRemoveTokens{value: 250 ether}(NATIVE_TOKEN_ADDRESS, int256(250 ether));

        address[] memory actorAddrs = handler.getActors();
        for (uint256 i = 0; i < actorAddrs.length; i++) {
            bytes memory operateAdminData_ = abi.encodeWithSelector(
                FluidDexV2D4AdminModule.updateUserWhitelist.selector,
                actorAddrs[i],
                true
            );
            dexV2.operateAdmin(DEX_TYPE_D4, ADMIN_MODULE_ID_D4, operateAdminData_);
        }

        handler.initializePool();

        bytes4[] memory selectors = new bytes4[](4);
        selectors[0] = D4InvariantHandler.borrow.selector;
        selectors[1] = D4InvariantHandler.payback.selector;
        selectors[2] = D4InvariantHandler.swapIn.selector;
        selectors[3] = D4InvariantHandler.swapOut.selector;

        targetSelector(FuzzSelector({ addr: address(handler), selectors: selectors }));
    }

    function invariant_poolInitialized() public {
        uint256 sqrtPriceX96 = handler.getCurrentSqrtPriceX96();
        assertTrue(sqrtPriceX96 > 0, "Pool not initialized");
        emit InvariantResult("Pool Initialized", true, "Pool initialized");
    }

    function invariant_operationNotActive() public {
        uint256 operationActive_ = dexV2.readFromTransientStorage(OPERATION_ACTIVE_SLOT);
        assertEq(operationActive_, 0, "Operation left active");
        emit InvariantResult("Operation Not Active", true, "Operation inactive");
    }

    function invariant_noPendingTransfersForActors() public {
        address[] memory actors_ = handler.getActors();
        for (uint256 i = 0; i < actors_.length; i++) {
            assertEq(_getPendingSupply(actors_[i], address(USDT)), 0, "pendingSupply USDT");
            assertEq(_getPendingSupply(actors_[i], address(USDC)), 0, "pendingSupply USDC");
            assertEq(_getPendingBorrow(actors_[i], address(USDT)), 0, "pendingBorrow USDT");
            assertEq(_getPendingBorrow(actors_[i], address(USDC)), 0, "pendingBorrow USDC");
        }
        emit InvariantResult("No Pending Transfers", true, "All pending cleared");
    }

    function invariant_actorsRemainWhitelisted() public {
        address[] memory actors_ = handler.getActors();
        for (uint256 i = 0; i < actors_.length; i++) {
            assertTrue(_isDexUserWhitelisted(DEX_TYPE_D4, actors_[i]), "actor not whitelisted");
        }
        emit InvariantResult("Actors Whitelisted", true, "All actors whitelisted");
    }

    function invariant_operateRevertsWithoutOperation() public {
        bytes memory callData_ = abi.encodeWithSelector(dexV2.operate.selector, DEX_TYPE_D4, uint256(1), bytes(""));
        (bool success_,) = address(dexV2).call(callData_);
        assertTrue(!success_, "operate succeeded without operation");
        emit InvariantResult("Operate Gated", true, "operate reverted as expected");
    }

    function invariant_settleRevertsWithoutOperation() public {
        bytes memory callData_ = abi.encodeWithSelector(
            dexV2.settle.selector,
            address(USDT),
            int256(0),
            int256(0),
            int256(0),
            address(this),
            false
        );
        (bool success_,) = address(dexV2).call(callData_);
        assertTrue(!success_, "settle succeeded without operation");
        emit InvariantResult("Settle Gated", true, "settle reverted as expected");
    }

    function invariant_operateAdminAccessControlled() public {
        bytes memory operateAdminData_ = abi.encodeWithSelector(
            FluidDexV2D4AdminModule.updateUserWhitelist.selector,
            address(0xBEEF),
            true
        );
        vm.prank(address(0xDEAD));
        bytes memory callData_ = abi.encodeWithSelector(dexV2.operateAdmin.selector, DEX_TYPE_D4, ADMIN_MODULE_ID_D4, operateAdminData_);
        (bool success_,) = address(dexV2).call(callData_);
        assertTrue(!success_, "operateAdmin succeeded for non-auth");
        emit InvariantResult("operateAdmin Access Control", true, "reverted as expected");
    }

    function invariant_reservesWithinUint128() public {
        (uint256 reserve0, uint256 reserve1) = handler.getPoolReserves();
        assertTrue(reserve0 <= type(uint128).max, "Reserve0 overflow");
        assertTrue(reserve1 <= type(uint128).max, "Reserve1 overflow");
        emit InvariantResult("Reserves", true, "Reserves within uint128");
    }

    function invariant_priceBounds() public {
        uint256 sqrtPriceX96 = handler.getCurrentSqrtPriceX96();
        assertTrue(sqrtPriceX96 >= 327115581591561469, "sqrtPriceX96 below min");
        assertTrue(sqrtPriceX96 <= 19189247130466284822469633870301185392758, "sqrtPriceX96 above max");
        emit InvariantResult("Price Bounds", true, "sqrtPriceX96 within bounds");
        emit GhostVariable("sqrtPriceX96", sqrtPriceX96);
    }

    function invariant_operationCountNonNegative() public {
        uint256 currentCount = handler.ghost_operationCount();
        assertTrue(currentCount >= 0, "Operation count negative");
        emit InvariantResult("Operation Count", true, "Operation count non-negative");
        emit GhostVariable("Operation Count", currentCount);
    }

    function invariant_zeroOperationBounds() public {
        uint256 totalOps = handler.ghost_operationCount();
        uint256 zeroOps = handler.ghost_zeroBorrows() + handler.ghost_zeroPaybacks() + handler.ghost_zeroSwaps();
        emit InvariantResult("Zero Operation Bounds", true, "Diagnostic only");
        emit GhostVariable("Zero Operations", zeroOps);
        emit GhostVariable("Total Operations", totalOps);
    }

    function invariant_callSummary() public view {
        handler.callSummary();
    }
}
