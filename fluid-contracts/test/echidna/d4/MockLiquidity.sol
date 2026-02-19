//SPDX-License-Identifier: MIT
pragma solidity ^0.8.29;

/// @title MockLiquidity - Simplified liquidity layer mock for Echidna D4 tests
/// @notice Supports both supply and borrow operations
contract MockLiquidity {
    mapping(address => bool) public tokenSupported;
    mapping(address => uint256) public tokenSupply;
    mapping(address => uint256) public tokenBorrow;
    
    // Admin
    address public admin;
    
    event TokenSupplied(address indexed token, address indexed from, uint256 amount);
    event TokenBorrowed(address indexed token, address indexed to, uint256 amount);
    event TokenRepaid(address indexed token, address indexed from, uint256 amount);
    
    constructor() {
        admin = msg.sender;
    }
    
    function setTokenSupported(address token_, bool supported_) external {
        tokenSupported[token_] = supported_;
    }
    
    /// @notice Accept token deposits
    function supply(address token_, uint256 amount_) external {
        require(tokenSupported[token_], "token not supported");
        tokenSupply[token_] += amount_;
        emit TokenSupplied(token_, msg.sender, amount_);
    }
    
    /// @notice Process borrows
    function borrow(address token_, uint256 amount_, address to_) external {
        require(tokenSupported[token_], "token not supported");
        tokenBorrow[token_] += amount_;
        emit TokenBorrowed(token_, to_, amount_);
    }
    
    /// @notice Process repayments
    function repay(address token_, uint256 amount_) external {
        require(tokenSupported[token_], "token not supported");
        if (tokenBorrow[token_] >= amount_) {
            tokenBorrow[token_] -= amount_;
        }
        emit TokenRepaid(token_, msg.sender, amount_);
    }
    
    /// @notice Check if address is authorized
    function isAuth(address) external pure returns (bool) {
        return true;
    }
    
    /// @notice Get user supply data
    function readFromStorage(bytes32) external pure returns (uint256) {
        return 0;
    }
    
    /// @notice Get net supply for a token
    function getNetSupply(address token_) external view returns (uint256) {
        if (tokenSupply[token_] >= tokenBorrow[token_]) {
            return tokenSupply[token_] - tokenBorrow[token_];
        }
        return 0;
    }
    
    /// @notice Operate function stub
    function operate(
        address token_,
        int256 supplyAmount_,
        int256 borrowAmount_,
        address,
        address,
        bytes calldata
    ) external returns (uint256 memVar3_, uint256 memVar4_) {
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
