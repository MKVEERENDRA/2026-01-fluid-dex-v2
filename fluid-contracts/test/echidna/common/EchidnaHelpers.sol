//SPDX-License-Identifier: MIT
pragma solidity ^0.8.29;

/// @title EchidnaHelpers - Common utilities for Echidna tests
/// @notice Helper functions for bounding values and common operations
contract EchidnaHelpers {
    /// @notice Clamp a value to a range [min, max]
    function clampToRange(uint256 value_, uint256 min_, uint256 max_) internal pure returns (uint256) {
        if (max_ <= min_) return min_;
        return min_ + (value_ % (max_ - min_ + 1));
    }
    
    /// @notice Clamp a signed value to a range [min, max]
    function clampToRangeSigned(int256 value_, int256 min_, int256 max_) internal pure returns (int256) {
        if (max_ <= min_) return min_;
        // Convert to unsigned, clamp, convert back
        uint256 range_ = uint256(max_ - min_);
        uint256 absValue_ = value_ >= 0 ? uint256(value_) : uint256(-value_);
        uint256 clampedOffset_ = absValue_ % (range_ + 1);
        return min_ + int256(clampedOffset_);
    }
    
    /// @notice Get the smaller of two values
    function min(uint256 a_, uint256 b_) internal pure returns (uint256) {
        return a_ < b_ ? a_ : b_;
    }
    
    /// @notice Get the larger of two values  
    function max(uint256 a_, uint256 b_) internal pure returns (uint256) {
        return a_ > b_ ? a_ : b_;
    }
    
    /// @notice Absolute value of signed integer
    function abs(int256 x_) internal pure returns (uint256) {
        return x_ >= 0 ? uint256(x_) : uint256(-x_);
    }
}
