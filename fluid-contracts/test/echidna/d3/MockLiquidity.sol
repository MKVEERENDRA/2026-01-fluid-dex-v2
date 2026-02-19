//SPDX-License-Identifier: MIT
pragma solidity ^0.8.29;

/// @title MockLiquidity - Simplified liquidity layer mock for Echidna tests
/// @notice Minimal implementation that accepts tokens without complex logic
contract MockLiquidity {
    mapping(address => bool) public tokenSupported;
    mapping(address => uint256) public tokenBalance;
    
    // Admin
    address public admin;
    
    event TokenDeposited(address indexed token, address indexed from, uint256 amount);
    event TokenWithdrawn(address indexed token, address indexed to, uint256 amount);
    
    constructor() {
        admin = msg.sender;
    }
    
    function setTokenSupported(address token_, bool supported_) external {
        tokenSupported[token_] = supported_;
    }
    
    /// @notice Accept token deposits
    function deposit(address token_, uint256 amount_) external {
        require(tokenSupported[token_], "token not supported");
        // In real implementation, would transfer tokens
        tokenBalance[token_] += amount_;
        emit TokenDeposited(token_, msg.sender, amount_);
    }
    
    /// @notice Process withdrawals
    function withdraw(address token_, uint256 amount_, address to_) external {
        require(tokenSupported[token_], "token not supported");
        require(tokenBalance[token_] >= amount_, "insufficient balance");
        tokenBalance[token_] -= amount_;
        emit TokenWithdrawn(token_, to_, amount_);
    }
    
    /// @notice Check if address is authorized (always true for simplicity)
    function isAuth(address) external pure returns (bool) {
        return true;
    }
    
    /// @notice Get user supply data (simplified)
    function readFromStorage(bytes32) external pure returns (uint256) {
        return 0;
    }
    
    /// @notice Operate function stub
    function operate(
        address token_,
        int256 supplyAmount_,
        int256 borrowAmount_,
        address withdrawTo_,
        address borrowTo_,
        bytes calldata
    ) external returns (uint256 memVar3_, uint256 memVar4_) {
        // Simplified implementation
        if (supplyAmount_ > 0) {
            tokenBalance[token_] += uint256(supplyAmount_);
        } else if (supplyAmount_ < 0) {
            uint256 abs_ = uint256(-supplyAmount_);
            if (tokenBalance[token_] >= abs_) {
                tokenBalance[token_] -= abs_;
            }
        }
        return (0, 0);
    }
}
