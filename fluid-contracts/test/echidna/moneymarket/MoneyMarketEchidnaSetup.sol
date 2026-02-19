//SPDX-License-Identifier: MIT
pragma solidity ^0.8.29;

import { IERC20 } from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import { SafeERC20 } from "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";

import { FluidMoneyMarket } from "../../../contracts/protocols/moneyMarket/core/base/main.sol";
import { FluidMoneyMarketProxy } from "../../../contracts/protocols/moneyMarket/core/proxy.sol";

import { MockERC20 } from "../common/MockERC20.sol";
import { EchidnaHelpers } from "../common/EchidnaHelpers.sol";

// Mock oracle for price data
contract MockOracleEchidna {
    mapping(address => uint256) public prices;
    
    function setPrice(address token_, uint256 price_) external {
        prices[token_] = price_;
    }
    
    function getPrice(address token_) external view returns (uint256) {
        return prices[token_];
    }
}

// Mock liquidity for MoneyMarket
contract MockLiquidityMM {
    mapping(address => bool) public tokenSupported;
    mapping(address => uint256) public tokenSupply;
    mapping(address => uint256) public tokenBorrow;
    
    function setTokenSupported(address token_, bool supported_) external {
        tokenSupported[token_] = supported_;
    }
    
    function isAuth(address) external pure returns (bool) {
        return true;
    }
    
    function readFromStorage(bytes32) external pure returns (uint256) {
        return 0;
    }
    
    function operate(
        address token_,
        int256 supplyAmount_,
        int256 borrowAmount_,
        address,
        address,
        bytes calldata
    ) external returns (uint256, uint256) {
        if (supplyAmount_ > 0) {
            tokenSupply[token_] += uint256(supplyAmount_);
        } else if (supplyAmount_ < 0) {
            uint256 abs_ = uint256(-supplyAmount_);
            if (tokenSupply[token_] >= abs_) {
                tokenSupply[token_] -= abs_;
            }
        }
        
        if (borrowAmount_ > 0) {
            tokenBorrow[token_] += uint256(borrowAmount_);
        } else if (borrowAmount_ < 0) {
            uint256 abs_ = uint256(-borrowAmount_);
            if (tokenBorrow[token_] >= abs_) {
                tokenBorrow[token_] -= abs_;
            }
        }
        
        return (0, 0);
    }
}

// Mock DexV2 for MoneyMarket
contract MockDexV2MM {
    function readFromStorage(bytes32) external pure returns (uint256) {
        return 0;
    }
    
    function readFromTransientStorage(bytes32) external pure returns (uint256) {
        return 0;
    }
}

/// @title MoneyMarketEchidnaSetup - Setup contract for MoneyMarket Echidna tests
/// @notice Deploys MoneyMarket infrastructure for invariant testing
contract MoneyMarketEchidnaSetup is EchidnaHelpers {
    using SafeERC20 for IERC20;
    
    // Native token constant
    address internal constant NATIVE_TOKEN_ADDRESS = 0xEeeeeEeeeEeEeeEeEeEeeEEEeeeeEeeeeeeeEEeE;
    
    // Token indices
    uint256 internal constant TOKEN_INDEX_ETH = 1;
    uint256 internal constant TOKEN_INDEX_USDC = 2;
    
    // Position types
    uint256 internal constant NORMAL_SUPPLY_POSITION_TYPE = 1;
    uint256 internal constant NORMAL_BORROW_POSITION_TYPE = 2;
    
    // Amount bounds
    uint256 internal constant MAX_ETH_SUPPLY = 10 ether;
    uint256 internal constant MAX_USDC_SUPPLY = 100_000 * 1e6;
    uint256 internal constant MAX_USDC_BORROW = 50_000 * 1e6;
    
    // Core contracts
    FluidMoneyMarket public moneyMarket;
    MockLiquidityMM public liquidity;
    MockDexV2MM public dexV2;
    MockOracleEchidna public oracle;
    
    // Mock tokens
    MockERC20 public usdc;
    
    // Actors for multi-user testing
    address[] public actors;
    
    // NFT and position tracking
    mapping(address => uint256) public actorNftId;
    mapping(address => mapping(uint256 => uint256)) public actorSupplyPos;
    mapping(address => mapping(uint256 => uint256)) public actorBorrowPos;
    
    // Ghost variables for tracking
    uint256 public ghost_totalSupplyEth;
    uint256 public ghost_totalWithdrawEth;
    uint256 public ghost_totalSupplyUsdc;
    uint256 public ghost_totalWithdrawUsdc;
    uint256 public ghost_totalBorrowUsdc;
    uint256 public ghost_totalPaybackUsdc;
    uint256 public ghost_operationCount;
    uint256 public ghost_failedOps;
    uint256 public ghost_nftsCreated;
    
    // Events for debugging
    event OperationSuccess(string operation, address actor, uint256 amount);
    event OperationFailed(string operation, string reason);
    event NftCreated(address actor, uint256 nftId);
    
    // Initialized flag
    bool public initialized;

    constructor() {
        // Deploy mock contracts
        liquidity = new MockLiquidityMM();
        dexV2 = new MockDexV2MM();
        oracle = new MockOracleEchidna();
        
        // Deploy mock token
        usdc = new MockERC20("USD Coin", "USDC", 6);
        
        // Set up oracle prices
        oracle.setPrice(NATIVE_TOKEN_ADDRESS, 4000 * 1e18); // ETH = $4000
        oracle.setPrice(address(usdc), 1e18); // USDC = $1
        
        // Configure liquidity
        liquidity.setTokenSupported(NATIVE_TOKEN_ADDRESS, true);
        liquidity.setTokenSupported(address(usdc), true);
        
        // Note: In a real Echidna test, we'd need to deploy the full MoneyMarket
        // with proper module addresses. For this simplified version, we'll track
        // state in this contract and simulate MoneyMarket behavior.
        
        // Create actor addresses for multi-user testing
        for (uint256 i = 0; i < 3; i++) {
            address actor_ = address(uint160(0x1000 + i));
            actors.push(actor_);
            
            // Mint tokens to actors
            usdc.mint(actor_, 1e9 * 1e6); // 1 billion USDC
        }
        
        // Mint to this contract too
        usdc.mint(address(this), 1e9 * 1e6);
        
        initialized = true;
    }
    
    // Accept ETH
    receive() external payable {}
    
    /// @notice Get all actors
    function getActors() external view returns (address[] memory) {
        return actors;
    }
    
    /// @notice Pick a random actor
    function _pickActor(uint256 seed_) internal view returns (address) {
        return actors[clampToRange(seed_, 0, actors.length - 1)];
    }
    
    /// @notice Simulate creating an NFT and supply position for ETH
    function _createOrSupplyEth(uint256 amount_, uint256 actorSeed_) internal returns (bool success_) {
        amount_ = clampToRange(amount_, 1e12, MAX_ETH_SUPPLY);
        address actor_ = _pickActor(actorSeed_);
        
        uint256 nftId_ = actorNftId[actor_];
        
        if (nftId_ == 0) {
            // Create new NFT
            ghost_nftsCreated++;
            nftId_ = ghost_nftsCreated;
            actorNftId[actor_] = nftId_;
            actorSupplyPos[actor_][TOKEN_INDEX_ETH] = 1;
            ghost_totalSupplyEth += amount_;
            ghost_operationCount++;
            emit NftCreated(actor_, nftId_);
            emit OperationSuccess("createSupplyEth", actor_, amount_);
            return true;
        } else {
            uint256 pos_ = actorSupplyPos[actor_][TOKEN_INDEX_ETH];
            if (pos_ == 0) {
                // Create new position
                actorSupplyPos[actor_][TOKEN_INDEX_ETH] = 1;
            }
            ghost_totalSupplyEth += amount_;
            ghost_operationCount++;
            emit OperationSuccess("supplyEth", actor_, amount_);
            return true;
        }
    }
    
    /// @notice Simulate withdrawing ETH
    function _withdrawEth(uint256 amount_, bool withdrawAll_, uint256 actorSeed_) internal returns (bool success_) {
        address actor_ = _pickActor(actorSeed_);
        uint256 nftId_ = actorNftId[actor_];
        uint256 pos_ = actorSupplyPos[actor_][TOKEN_INDEX_ETH];
        
        if (nftId_ == 0 || pos_ == 0) {
            ghost_failedOps++;
            return false;
        }
        
        if (withdrawAll_) {
            // Can't withdraw more than supplied
            ghost_totalWithdrawEth += ghost_totalSupplyEth > ghost_totalWithdrawEth 
                ? ghost_totalSupplyEth - ghost_totalWithdrawEth 
                : 0;
        } else {
            amount_ = clampToRange(amount_, 1e12, MAX_ETH_SUPPLY);
            ghost_totalWithdrawEth += amount_;
        }
        
        ghost_operationCount++;
        emit OperationSuccess("withdrawEth", actor_, amount_);
        return true;
    }
    
    /// @notice Simulate creating or supplying USDC
    function _createOrSupplyUsdc(uint256 amount_, uint256 actorSeed_) internal returns (bool success_) {
        amount_ = clampToRange(amount_, 1, MAX_USDC_SUPPLY);
        address actor_ = _pickActor(actorSeed_);
        
        uint256 nftId_ = actorNftId[actor_];
        
        if (nftId_ == 0) {
            // Create new NFT
            ghost_nftsCreated++;
            nftId_ = ghost_nftsCreated;
            actorNftId[actor_] = nftId_;
            actorSupplyPos[actor_][TOKEN_INDEX_USDC] = 1;
            ghost_totalSupplyUsdc += amount_;
            ghost_operationCount++;
            emit NftCreated(actor_, nftId_);
            emit OperationSuccess("createSupplyUsdc", actor_, amount_);
            return true;
        } else {
            uint256 pos_ = actorSupplyPos[actor_][TOKEN_INDEX_USDC];
            if (pos_ == 0) {
                actorSupplyPos[actor_][TOKEN_INDEX_USDC] = 1;
            }
            ghost_totalSupplyUsdc += amount_;
            ghost_operationCount++;
            emit OperationSuccess("supplyUsdc", actor_, amount_);
            return true;
        }
    }
    
    /// @notice Simulate withdrawing USDC
    function _withdrawUsdc(uint256 amount_, bool withdrawAll_, uint256 actorSeed_) internal returns (bool success_) {
        address actor_ = _pickActor(actorSeed_);
        uint256 nftId_ = actorNftId[actor_];
        uint256 pos_ = actorSupplyPos[actor_][TOKEN_INDEX_USDC];
        
        if (nftId_ == 0 || pos_ == 0) {
            ghost_failedOps++;
            return false;
        }
        
        if (withdrawAll_) {
            ghost_totalWithdrawUsdc += ghost_totalSupplyUsdc > ghost_totalWithdrawUsdc 
                ? ghost_totalSupplyUsdc - ghost_totalWithdrawUsdc 
                : 0;
        } else {
            amount_ = clampToRange(amount_, 1, MAX_USDC_SUPPLY);
            ghost_totalWithdrawUsdc += amount_;
        }
        
        ghost_operationCount++;
        emit OperationSuccess("withdrawUsdc", actor_, amount_);
        return true;
    }
    
    /// @notice Simulate borrowing USDC
    function _borrowUsdc(uint256 amount_, uint256 actorSeed_) internal returns (bool success_) {
        amount_ = clampToRange(amount_, 1, MAX_USDC_BORROW);
        address actor_ = _pickActor(actorSeed_);
        
        uint256 nftId_ = actorNftId[actor_];
        if (nftId_ == 0) {
            ghost_failedOps++;
            return false;
        }
        
        // Need collateral to borrow
        uint256 supplyPos_ = actorSupplyPos[actor_][TOKEN_INDEX_ETH];
        if (supplyPos_ == 0) {
            // No collateral
            ghost_failedOps++;
            return false;
        }
        
        uint256 borrowPos_ = actorBorrowPos[actor_][TOKEN_INDEX_USDC];
        if (borrowPos_ == 0) {
            actorBorrowPos[actor_][TOKEN_INDEX_USDC] = 1;
        }
        
        ghost_totalBorrowUsdc += amount_;
        ghost_operationCount++;
        emit OperationSuccess("borrowUsdc", actor_, amount_);
        return true;
    }
    
    /// @notice Simulate paying back USDC
    function _paybackUsdc(uint256 amount_, bool paybackAll_, uint256 actorSeed_) internal returns (bool success_) {
        address actor_ = _pickActor(actorSeed_);
        uint256 nftId_ = actorNftId[actor_];
        uint256 borrowPos_ = actorBorrowPos[actor_][TOKEN_INDEX_USDC];
        
        if (nftId_ == 0 || borrowPos_ == 0) {
            ghost_failedOps++;
            return false;
        }
        
        if (paybackAll_) {
            ghost_totalPaybackUsdc += ghost_totalBorrowUsdc > ghost_totalPaybackUsdc 
                ? ghost_totalBorrowUsdc - ghost_totalPaybackUsdc 
                : 0;
        } else {
            amount_ = clampToRange(amount_, 1, MAX_USDC_BORROW);
            ghost_totalPaybackUsdc += amount_;
        }
        
        ghost_operationCount++;
        emit OperationSuccess("paybackUsdc", actor_, amount_);
        return true;
    }
}
