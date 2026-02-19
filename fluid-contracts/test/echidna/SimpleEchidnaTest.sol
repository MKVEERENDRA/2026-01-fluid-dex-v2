//SPDX-License-Identifier: MIT
pragma solidity ^0.8.29;

/// @title SimpleEchidnaTest - Minimal Echidna test to verify setup
/// @notice Tests that Echidna can run with this codebase
contract SimpleEchidnaTest {
    uint256 public counter;
    uint256 public maxValue;
    
    constructor() {
        counter = 0;
        maxValue = 1000;
    }
    
    /// @notice Action: increment counter
    function increment(uint256 amount_) external {
        if (amount_ > maxValue) amount_ = maxValue;
        counter += amount_;
    }
    
    /// @notice Action: decrement counter
    function decrement(uint256 amount_) external {
        if (amount_ > counter) amount_ = counter;
        counter -= amount_;
    }
    
    /// @notice Invariant: counter should not overflow
    function echidna_noOverflow() public view returns (bool) {
        return counter < type(uint256).max / 2;
    }
    
    /// @notice Invariant: always return true (sanity check)
    function echidna_alwaysTrue() public pure returns (bool) {
        return true;
    }
}
