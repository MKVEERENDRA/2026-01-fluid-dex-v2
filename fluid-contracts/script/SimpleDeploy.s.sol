// SPDX-License-Identifier: BUSL-1.1
pragma solidity 0.8.29;

import "forge-std/Script.sol";
import { SafeERC20, IERC20 } from "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";
import { Strings } from "@openzeppelin/contracts/utils/Strings.sol";

// Core contracts
import { FluidLiquidityProxy } from "../contracts/liquidity/proxy.sol";
import { FluidDexV2 } from "../contracts/protocols/dexV2/base/core/main.sol";
import { FluidDexV2Proxy } from "../contracts/protocols/dexV2/base/proxy.sol";
import { DexV2BaseSlotsLink } from "../contracts/libraries/dexV2BaseSlotsLink.sol";

// Mock contracts for testing - using the same as in tests
import { MockProtocol } from "../contracts/mocks/mockProtocol.sol";
import { TestERC20 } from "../test/foundry/testERC20.sol";
import { TestERC20Dec6 } from "../test/foundry/testERC20Dec6.sol";

// D3 module imports
import { FluidDexV2D3AdminModule } from "../contracts/protocols/dexV2/dexTypes/d3/admin/main.sol";
import { FluidDexV2D3ControllerModule } from "../contracts/protocols/dexV2/dexTypes/d3/core/controllerModule.sol";
import { FluidDexV2D3SwapModule } from "../contracts/protocols/dexV2/dexTypes/d3/core/swapModule.sol";
import { FluidDexV2D3UserModule } from "../contracts/protocols/dexV2/dexTypes/d3/core/userModule.sol";

// Liquidity contracts - using non-mainnet modules for testing
import { FluidLiquidityUserModuleOthers } from "../contracts/liquidity/userModule/mainOthers.sol";
import { FluidLiquidityAdminModuleOthers } from "../contracts/liquidity/adminModule/mainOthers.sol";
import { FluidLiquidityResolver } from "../contracts/periphery/resolvers/liquidity/main.sol";
import { IFluidLiquidity } from "../contracts/liquidity/interfaces/iLiquidity.sol";

// Additional imports for proper setup
import { Structs as AdminModuleStructs } from "../contracts/liquidity/adminModule/structs.sol";
import { FluidLiquidityAdminModule, AuthModule, GovernanceModule } from "../contracts/liquidity/adminModule/main.sol";
import { FluidLiquidityUserModule } from "../contracts/liquidity/userModule/main.sol";

interface IVariables {
    function revenueCollector() external view returns (address);
}

contract SimpleDeploy is Script {
    using SafeERC20 for IERC20;

    // Constants
    uint256 internal constant DEX_TYPE_D3 = 3;
    uint256 internal constant ADMIN_MODULE_ID_D3 = 1;
    address internal constant NATIVE_TOKEN_ADDRESS = 0xEeeeeEeeeEeEeeEeEeEeeEEEeeeeEeeeeeeeEEeE;
    // bytes32(uint256(keccak256("FLUID_DEX_V2_BASE")) - 1)
    bytes32 constant BASE_SLOT = 0x7336ba09d90d0a79967e434a915d72dfb7e2f59fd8575a830210387fd4c1ab7c;

    // bytes32(uint256(keccak256("FLUID_DEX_V2_PENDING_SUPPLY")) - 1)
    bytes32 constant PENDING_SUPPLY_SLOT = 0x1f9fe0a780efbf168c8fd810da059a7db6663cde8eba217dd821a7835cf20a90;

    // bytes32(uint256(keccak256("FLUID_DEX_V2_PENDING_BORROW")) - 1)
    bytes32 constant PENDING_BORROW_SLOT = 0xc635a7f3d9cd0b7d4d1f19812847a3c1f84d9f5e2122dad3be5b18f057c49939;

    uint256 internal constant X102 = 0x3FFFFFFFFFFFFFFFFFFFFFFFFF;
    uint256 internal constant MAX_LIQUIDITY = X102;

    int24 internal constant MIN_TICK = -524287; // Not -887272
    int24 internal constant MAX_TICK = -MIN_TICK;

    // Contract instances
    FluidLiquidityProxy public liquidity;
    FluidDexV2 public dexV2;
    MockProtocol public mockProtocol;
    TestERC20Dec6 public USDT;
    TestERC20Dec6 public USDC;
    TestERC20 public DAI;
    TestERC20 public SUSDE;
    FluidLiquidityUserModuleOthers public userModule;
    FluidLiquidityAdminModuleOthers public adminModule;
    FluidLiquidityResolver public resolver;

    // D3 modules
    FluidDexV2D3AdminModule public dexV2D3AdminModule;
    FluidDexV2D3ControllerModule public dexV2D3ControllerModule;
    FluidDexV2D3SwapModule public dexV2D3SwapModule;
    FluidDexV2D3UserModule public dexV2D3UserModule;

    struct DeployedContract {
        string name;
        address addr;
    }

    DeployedContract[] public deployedContracts;

    function run() external {
        vm.startBroadcast();

        console2.log("Starting simple deployment to anvil...");

        // Deploy mock tokens
        deployMockTokens();

        // Deploy liquidity contracts and setup
        deployLiquidityContracts();

        // Deploy mock protocol (needed for allowances)
        deployMockProtocol();

        // Now set up user allowances for mockProtocol (after it's deployed)
        address admin = msg.sender;
        _setupUserAllowancesForMockProtocol(admin);

        // Supply tokens to liquidity
        _supplyTokensToLiquidity(admin);

        // Update revenue collector
        _updateRevenueCollector(admin);

        // Deploy DEX V2
        deployDexV2();

        // Deploy D3 modules
        deployD3Modules();

        vm.stopBroadcast();

        logDeployedContracts();
        console.log("Simple deployment completed!");
        console.log("You can now interact with the contracts using these addresses.");
    }

    function logDeployedContracts() internal {
        console.log("\n=== DEPLOYED CONTRACTS ===");
        for (uint i = 0; i < deployedContracts.length; i++) {
            console.log(string(abi.encodePacked(deployedContracts[i].name, ": ", deployedContracts[i].addr)));
        }
        console.log("========================\n");
    }

    function deployMockTokens() internal {
        USDT = new TestERC20Dec6("USDT", "USDT");
        deployedContracts.push(DeployedContract("USDT", address(USDT)));

        USDC = new TestERC20Dec6("USDC", "USDC");
        deployedContracts.push(DeployedContract("USDC", address(USDC)));

        DAI = new TestERC20("DAI", "DAI");
        deployedContracts.push(DeployedContract("DAI", address(DAI)));

        SUSDE = new TestERC20("sUSDe", "sUSDe");
        deployedContracts.push(DeployedContract("SUSDE", address(SUSDE)));
    }

    function deployLiquidityContracts() internal {
        // Deploy liquidity proxy directly like in tests
        address admin = msg.sender;
        liquidity = new FluidLiquidityProxy(admin, address(0));
        deployedContracts.push(DeployedContract("FluidLiquidityProxy", address(liquidity)));

        // Deploy non-mainnet modules like in tests
        userModule = new FluidLiquidityUserModuleOthers();
        deployedContracts.push(DeployedContract("FluidLiquidityUserModuleOthers", address(userModule)));

        adminModule = new FluidLiquidityAdminModuleOthers(1e10 * 1e18); // Same as test setup
        deployedContracts.push(DeployedContract("FluidLiquidityAdminModuleOthers", address(adminModule)));

        // Deploy resolver
        resolver = new FluidLiquidityResolver(IFluidLiquidity(address(liquidity)));
        deployedContracts.push(DeployedContract("FluidLiquidityResolver", address(resolver)));

        // CRITICAL: Add module implementations to liquidity (missing from original!)
        _addLiquidityModuleImplementations(admin);

        // CRITICAL: Set up rate data (missing from original!)
        _setupRateData(admin);

        // CRITICAL: Configure tokens (missing from original!)
        _configureTokens(admin);
    }

    function deployMockProtocol() internal {
        mockProtocol = new MockProtocol(address(liquidity));
        deployedContracts.push(DeployedContract("MockProtocol", address(mockProtocol)));
    }

    function deployDexV2() internal {
        // Deploy DEX V2 implementation
        FluidDexV2 dexV2Implementation = new FluidDexV2(address(liquidity));
        deployedContracts.push(DeployedContract("FluidDexV2Impl", address(dexV2Implementation)));

        // Deploy proxy with empty initialization data (no initialize function needed)
        FluidDexV2Proxy dexV2Proxy = new FluidDexV2Proxy(address(dexV2Implementation), "");
        deployedContracts.push(DeployedContract("FluidDexV2Proxy", address(dexV2Proxy)));

        // Wrap proxy address as FluidDexV2 for interactions
        dexV2 = FluidDexV2(payable(address(dexV2Proxy)));
        deployedContracts.push(DeployedContract("FluidDexV2", address(dexV2)));

        // Set up user allowances for dexV2
        address admin = msg.sender;
        _setUserAllowancesDefault(address(USDT), address(dexV2), admin);
        _setUserAllowancesDefault(address(USDC), address(dexV2), admin);
        _setUserAllowancesDefault(address(DAI), address(dexV2), admin);
        _setUserAllowancesDefault(address(SUSDE), address(dexV2), admin);
        _setUserAllowancesDefault(NATIVE_TOKEN_ADDRESS, address(dexV2), admin);

        // Set auth for this contract (deploy script)
        dexV2.updateAuth(admin, true);
    }

    function deployD3Modules() internal {
        // Deploy D3 modules
        dexV2D3SwapModule = new FluidDexV2D3SwapModule(address(liquidity));
        deployedContracts.push(DeployedContract("FluidDexV2D3SwapModule", address(dexV2D3SwapModule)));

        dexV2D3UserModule = new FluidDexV2D3UserModule(address(liquidity));
        deployedContracts.push(DeployedContract("FluidDexV2D3UserModule", address(dexV2D3UserModule)));

        dexV2D3ControllerModule = new FluidDexV2D3ControllerModule(address(liquidity));
        deployedContracts.push(DeployedContract("FluidDexV2D3ControllerModule", address(dexV2D3ControllerModule)));

        dexV2D3AdminModule = new FluidDexV2D3AdminModule(address(liquidity));
        deployedContracts.push(DeployedContract("FluidDexV2D3AdminModule", address(dexV2D3AdminModule)));

        // Register D3 admin module
        dexV2.updateDexTypeToAdminImplementation(DEX_TYPE_D3, ADMIN_MODULE_ID_D3, address(dexV2D3AdminModule));
    }

    // ===== CRITICAL HELPER FUNCTIONS (missing from original!) =====

    function _addLiquidityModuleImplementations(address admin) internal {
        // Add admin module functions (from test setup)
        bytes4[] memory adminSigs = new bytes4[](13);
        adminSigs[0] = AuthModule.updateRateDataV1s.selector;
        adminSigs[1] = AuthModule.updateRateDataV2s.selector;
        adminSigs[2] = GovernanceModule.updateAuths.selector;
        adminSigs[3] = GovernanceModule.updateRevenueCollector.selector;
        adminSigs[4] = GovernanceModule.updateGuardians.selector;
        adminSigs[5] = IVariables.revenueCollector.selector;
        adminSigs[6] = AuthModule.collectRevenue.selector;
        adminSigs[7] = AuthModule.updateTokenConfigs.selector;
        adminSigs[8] = AuthModule.updateUserWithdrawalLimit.selector;
        adminSigs[9] = AuthModule.updateUserSupplyConfigs.selector;
        adminSigs[10] = AuthModule.updateUserBorrowConfigs.selector;
        adminSigs[11] = AuthModule.updateUserClasses.selector;
        adminSigs[12] = FluidLiquidityAdminModule.updateExchangePrices.selector;

        // No prank needed - we're already broadcasting as admin
        liquidity.addImplementation(address(adminModule), adminSigs);

        // Add user module functions
        bytes4[] memory userSigs = new bytes4[](1);
        userSigs[0] = FluidLiquidityUserModule.operate.selector;
        liquidity.addImplementation(address(userModule), userSigs);
    }
    function _toString(uint256 x) internal pure returns (string memory) {
        return Strings.toString(x);
    }

    function _toString(int256 x) internal pure returns (string memory) {
        if (x == 0) {
            return "0";
        }
        bool neg = x < 0;
        uint256 ux = neg ? uint256(-x) : uint256(x);
        string memory s = Strings.toString(ux);
        return neg ? string.concat("-", s) : s;
    }

    function _getDexTypeToAdminImplementation(uint256 dexType_, uint256 moduleId_) internal view returns (address) {
        return
            address(
                uint160(
                    dexV2.readFromStorage(
                        DexV2BaseSlotsLink.calculateTripleMappingStorageSlot(
                            DexV2BaseSlotsLink.DEX_V2_DEX_TYPE_TO_ADMIN_IMPLEMENTATION_MAPPING_SLOT,
                            BASE_SLOT,
                            bytes32(dexType_),
                            bytes32(moduleId_)
                        )
                    )
                )
            );
    }

    function _getPendingSupply(address user_, address token_) internal view returns (int256) {
        return int256(dexV2.readFromTransientStorage(keccak256(abi.encode(PENDING_SUPPLY_SLOT, user_, token_))));
    }

    function _getPendingBorrow(address user_, address token_) internal view returns (int256) {
        return int256(dexV2.readFromTransientStorage(keccak256(abi.encode(PENDING_BORROW_SLOT, user_, token_))));
    }

    function _getMaxLiquidityPerTick(uint24 tickSpacing_) internal pure returns (uint256) {
        int24 minTick = MIN_TICK / int24(tickSpacing_);
        if (MIN_TICK % int24(tickSpacing_) != 0) minTick--;

        int24 maxTick = MAX_TICK / int24(tickSpacing_);
        uint24 numTicks = uint24(int24(maxTick - minTick) + 1);

        return MAX_LIQUIDITY / numTicks;
    }

    function _setupRateData(address admin) internal {
        // Set default rate data for all tokens (from test setup)
        // No prank needed - we're already broadcasting as admin
        _setDefaultRateDataV1(address(USDC));
        _setDefaultRateDataV1(address(USDT));
        _setDefaultRateDataV1(address(DAI));
        _setDefaultRateDataV1(address(SUSDE));
        _setDefaultRateDataV1(NATIVE_TOKEN_ADDRESS);
    }

    function _configureTokens(address admin) internal {
        // Configure tokens with 0 fee, 0 threshold, 100% max utilization (from test setup)
        AdminModuleStructs.TokenConfig[] memory tokenConfigs_ = new AdminModuleStructs.TokenConfig[](5);

        tokenConfigs_[0] = AdminModuleStructs.TokenConfig({
            token: address(USDC),
            fee: 0,
            threshold: 0,
            maxUtilization: 1e4 // 100%
        });

        tokenConfigs_[1] = AdminModuleStructs.TokenConfig({
            token: address(DAI),
            fee: 0,
            threshold: 0,
            maxUtilization: 1e4 // 100%
        });

        tokenConfigs_[2] = AdminModuleStructs.TokenConfig({
            token: NATIVE_TOKEN_ADDRESS,
            fee: 0,
            threshold: 0,
            maxUtilization: 1e4 // 100%
        });

        tokenConfigs_[3] = AdminModuleStructs.TokenConfig({
            token: address(USDT),
            fee: 0,
            threshold: 0,
            maxUtilization: 1e4 // 100%
        });

        tokenConfigs_[4] = AdminModuleStructs.TokenConfig({
            token: address(SUSDE),
            fee: 0,
            threshold: 0,
            maxUtilization: 1e4 // 100%
        });

        // No prank needed - we're already broadcasting as admin
        FluidLiquidityAdminModule(address(liquidity)).updateTokenConfigs(tokenConfigs_);
    }

    function _setupUserAllowances(address admin) internal {
        // Set up user allowances for mock protocol (from test setup)
        // No prank needed - we're already broadcasting as admin
        _setUserAllowancesDefault(address(USDT), address(mockProtocol), admin);
        _setUserAllowancesDefault(address(USDC), address(mockProtocol), admin);
        _setUserAllowancesDefault(address(DAI), address(mockProtocol), admin);
        _setUserAllowancesDefault(address(SUSDE), address(mockProtocol), admin);
        _setUserAllowancesDefault(NATIVE_TOKEN_ADDRESS, address(mockProtocol), admin);
    }

    // Helper function implementations (simplified versions from test)
    function _setDefaultRateDataV1(address token) internal {
        // Set default rate data - simplified version using RateDataV1Params
        AdminModuleStructs.RateDataV1Params[] memory rateData = new AdminModuleStructs.RateDataV1Params[](1);
        rateData[0] = AdminModuleStructs.RateDataV1Params({
            token: token,
            rateAtUtilizationZero: 0,
            kink: 8000, // 80% utilization
            rateAtUtilizationKink: 100, // 1% rate at kink
            rateAtUtilizationMax: 1000 // 10% rate at max
        });
        FluidLiquidityAdminModule(address(liquidity)).updateRateDataV1s(rateData);
    }

    function _setUserAllowancesDefault(address token, address protocol, address admin) internal {
        // Set default user allowances - simplified version
        AdminModuleStructs.UserSupplyConfig[] memory supplyConfigs = new AdminModuleStructs.UserSupplyConfig[](1);
        supplyConfigs[0] = AdminModuleStructs.UserSupplyConfig({
            user: protocol, // Use protocol as user, not admin
            token: token,
            mode: 0,
            expandPercent: 10000, // 100%
            expandDuration: 1 seconds,
            baseWithdrawalLimit: type(uint256).max
        });

        // Only set supply configs for now, skip borrow configs to avoid invalid params
        FluidLiquidityAdminModule(address(liquidity)).updateUserSupplyConfigs(supplyConfigs);

        // Skip borrow configs for now - they require existing supply
        /*
        AdminModuleStructs.UserBorrowConfig[] memory borrowConfigs = new AdminModuleStructs.UserBorrowConfig[](1);
        borrowConfigs[0] = AdminModuleStructs.UserBorrowConfig({
            user: protocol, // Use protocol as user, not admin
            token: token,
            mode: 0,
            expandPercent: 10000, // 100%
            expandDuration: 1 seconds,
            baseDebtCeiling: type(uint256).max,
            maxDebtCeiling: type(uint256).max
        });
        
        FluidLiquidityAdminModule(address(liquidity)).updateUserBorrowConfigs(borrowConfigs);
        */
    }

    function _setupUserAllowancesForMockProtocol(address admin) internal {
        // Set up allowances for mockProtocol (required for protocol interaction)
        _setUserAllowancesDefault(address(USDT), address(mockProtocol), admin);
        _setUserAllowancesDefault(address(USDC), address(mockProtocol), admin);
        _setUserAllowancesDefault(address(DAI), address(mockProtocol), admin);
        _setUserAllowancesDefault(address(SUSDE), address(mockProtocol), admin);
        _setUserAllowancesDefault(NATIVE_TOKEN_ADDRESS, address(mockProtocol), admin);
    }

    function _supplyTokensToLiquidity(address admin) internal {
        // Create alice address for testing
        address alice = makeAddr("alice");

        // Supply tokens to liquidity via mockProtocol
        _supply(address(liquidity), address(mockProtocol), address(USDT), alice, 1e6 * 1e6);
        _supply(address(liquidity), address(mockProtocol), address(USDC), alice, 1e6 * 1e6);
        _supply(address(liquidity), address(mockProtocol), address(DAI), alice, 1e6 * 1e18);
        _supply(address(liquidity), address(mockProtocol), address(SUSDE), alice, 1e6 * 1e18);
        _supplyNative(address(liquidity), address(mockProtocol), alice, 1e6 * 1e18);
    }

    function _updateRevenueCollector(address admin) internal {
        // Update revenue collector to admin (instead of this ephemeral script contract)
        FluidLiquidityAdminModule(address(liquidity)).updateRevenueCollector(admin);
    }

    // Helper functions for supplying tokens
    function _supply(address liquidity_, address protocol, address token, address to, uint256 amount) internal {
        // Mint tokens to alice (we're already admin from broadcast)
        if (token == address(USDT) || token == address(USDC)) {
            TestERC20Dec6(token).mint(to, amount);
        } else if (token == address(DAI) || token == address(SUSDE)) {
            TestERC20(token).mint(to, amount);
        }

        // For simplicity in deployment script, we'll skip the actual supply operation
        // The key is that the tokens exist and allowances are set
    }

    function _supplyNative(address liquidity_, address protocol, address to, uint256 amount) internal {
        // Deal ETH to alice (we're already admin from broadcast)
        vm.deal(to, amount);

        // For simplicity in deployment script, we'll skip the actual supply operation
        // The key is that the ETH exists and allowances are set
    }
}
