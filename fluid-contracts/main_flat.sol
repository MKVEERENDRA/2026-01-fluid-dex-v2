// SPDX-License-Identifier: BUSL-1.1
pragma solidity <=0.8.29 =0.8.29 >=0.8.21 ^0.8.0;

// lib/openzeppelin-contracts/contracts/token/ERC20/IERC20.sol

// OpenZeppelin Contracts (last updated v4.6.0) (token/ERC20/IERC20.sol)

/**
 * @dev Interface of the ERC20 standard as defined in the EIP.
 */
interface IERC20 {
    /**
     * @dev Emitted when `value` tokens are moved from one account (`from`) to
     * another (`to`).
     *
     * Note that `value` may be zero.
     */
    event Transfer(address indexed from, address indexed to, uint256 value);

    /**
     * @dev Emitted when the allowance of a `spender` for an `owner` is set by
     * a call to {approve}. `value` is the new allowance.
     */
    event Approval(address indexed owner, address indexed spender, uint256 value);

    /**
     * @dev Returns the amount of tokens in existence.
     */
    function totalSupply() external view returns (uint256);

    /**
     * @dev Returns the amount of tokens owned by `account`.
     */
    function balanceOf(address account) external view returns (uint256);

    /**
     * @dev Moves `amount` tokens from the caller's account to `to`.
     *
     * Returns a boolean value indicating whether the operation succeeded.
     *
     * Emits a {Transfer} event.
     */
    function transfer(address to, uint256 amount) external returns (bool);

    /**
     * @dev Returns the remaining number of tokens that `spender` will be
     * allowed to spend on behalf of `owner` through {transferFrom}. This is
     * zero by default.
     *
     * This value changes when {approve} or {transferFrom} are called.
     */
    function allowance(address owner, address spender) external view returns (uint256);

    /**
     * @dev Sets `amount` as the allowance of `spender` over the caller's tokens.
     *
     * Returns a boolean value indicating whether the operation succeeded.
     *
     * IMPORTANT: Beware that changing an allowance with this method brings the risk
     * that someone may use both the old and the new allowance by unfortunate
     * transaction ordering. One possible solution to mitigate this race
     * condition is to first reduce the spender's allowance to 0 and set the
     * desired value afterwards:
     * https://github.com/ethereum/EIPs/issues/20#issuecomment-263524729
     *
     * Emits an {Approval} event.
     */
    function approve(address spender, uint256 amount) external returns (bool);

    /**
     * @dev Moves `amount` tokens from `from` to `to` using the
     * allowance mechanism. `amount` is then deducted from the caller's
     * allowance.
     *
     * Returns a boolean value indicating whether the operation succeeded.
     *
     * Emits a {Transfer} event.
     */
    function transferFrom(
        address from,
        address to,
        uint256 amount
    ) external returns (bool);
}

// contracts/libraries/bigMathMinified.sol

/// @title library that represents a number in BigNumber(coefficient and exponent) format to store in smaller bits.
/// @notice the number is divided into two parts: a coefficient and an exponent. This comes at a cost of losing some precision
/// at the end of the number because the exponent simply fills it with zeroes. This precision is oftentimes negligible and can
/// result in significant gas cost reduction due to storage space reduction.
/// Also note, a valid big number is as follows: if the exponent is > 0, then coefficient last bits should be occupied to have max precision.
/// @dev roundUp is more like a increase 1, which happens everytime for the same number.
/// roundDown simply sets trailing digits after coefficientSize to zero (floor), only once for the same number.
library BigMathMinified {
    /// @dev constants to use for `roundUp` input param to increase readability
    bool internal constant ROUND_DOWN = false;
    bool internal constant ROUND_UP = true;

    /// @dev converts `normal` number to BigNumber with `exponent` and `coefficient` (or precision).
    /// e.g.:
    /// 5035703444687813576399599 (normal) = (coefficient[32bits], exponent[8bits])[40bits]
    /// 5035703444687813576399599 (decimal) => 10000101010010110100000011111011110010100110100000000011100101001101001101011101111 (binary)
    ///                                     => 10000101010010110100000011111011000000000000000000000000000000000000000000000000000
    ///                                                                        ^-------------------- 51(exponent) -------------- ^
    /// coefficient = 1000,0101,0100,1011,0100,0000,1111,1011               (2236301563)
    /// exponent =                                            0011,0011     (51)
    /// bigNumber =   1000,0101,0100,1011,0100,0000,1111,1011,0011,0011     (572493200179)
    ///
    /// @param normal number which needs to be converted into Big Number
    /// @param coefficientSize at max how many bits of precision there should be (64 = uint64 (64 bits precision))
    /// @param exponentSize at max how many bits of exponent there should be (8 = uint8 (8 bits exponent))
    /// @param roundUp signals if result should be rounded down or up
    /// @return bigNumber converted bigNumber (coefficient << exponent)
    function toBigNumber(
        uint256 normal,
        uint256 coefficientSize,
        uint256 exponentSize,
        bool roundUp
    ) internal pure returns (uint256 bigNumber) {
        assembly {
            let lastBit_
            let number_ := normal
            if gt(number_, 0xFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF) {
                number_ := shr(0x80, number_)
                lastBit_ := 0x80
            }
            if gt(number_, 0xFFFFFFFFFFFFFFFF) {
                number_ := shr(0x40, number_)
                lastBit_ := add(lastBit_, 0x40)
            }
            if gt(number_, 0xFFFFFFFF) {
                number_ := shr(0x20, number_)
                lastBit_ := add(lastBit_, 0x20)
            }
            if gt(number_, 0xFFFF) {
                number_ := shr(0x10, number_)
                lastBit_ := add(lastBit_, 0x10)
            }
            if gt(number_, 0xFF) {
                number_ := shr(0x8, number_)
                lastBit_ := add(lastBit_, 0x8)
            }
            if gt(number_, 0xF) {
                number_ := shr(0x4, number_)
                lastBit_ := add(lastBit_, 0x4)
            }
            if gt(number_, 0x3) {
                number_ := shr(0x2, number_)
                lastBit_ := add(lastBit_, 0x2)
            }
            if gt(number_, 0x1) {
                lastBit_ := add(lastBit_, 1)
            }
            if gt(number_, 0) {
                lastBit_ := add(lastBit_, 1)
            }
            if lt(lastBit_, coefficientSize) {
                // for throw exception
                lastBit_ := coefficientSize
            }
            let exponent := sub(lastBit_, coefficientSize)
            let coefficient := shr(exponent, normal)
            if and(roundUp, gt(exponent, 0)) {
                // rounding up is only needed if exponent is > 0, as otherwise the coefficient fully holds the original number
                coefficient := add(coefficient, 1)
                if eq(shl(coefficientSize, 1), coefficient) {
                    // case were coefficient was e.g. 111, with adding 1 it became 1000 (in binary) and coefficientSize 3 bits
                    // final coefficient would exceed it's size. -> reduce coefficent to 100 and increase exponent by 1.
                    coefficient := shl(sub(coefficientSize, 1), 1)
                    exponent := add(exponent, 1)
                }
            }
            if iszero(lt(exponent, shl(exponentSize, 1))) {
                // if exponent is >= exponentSize, the normal number is too big to fit within
                // BigNumber with too small sizes for coefficient and exponent
                revert(0, 0)
            }
            bigNumber := shl(exponentSize, coefficient)
            bigNumber := add(bigNumber, exponent)
        }
    }

    /// @dev get `normal` number from `bigNumber`, `exponentSize` and `exponentMask`
    function fromBigNumber(
        uint256 bigNumber,
        uint256 exponentSize,
        uint256 exponentMask
    ) internal pure returns (uint256 normal) {
        assembly {
            let coefficient := shr(exponentSize, bigNumber)
            let exponent := and(bigNumber, exponentMask)
            normal := shl(exponent, coefficient)
        }
    }

    /// @dev gets the most significant bit `lastBit` of a `normal` number (length of given number of binary format).
    /// e.g.
    /// 5035703444687813576399584 = 10000101010010110100000011111011110010100110100000000011100101001101001101011100000
    /// lastBit =                   ^---------------------------------   83   ----------------------------------------^
    function mostSignificantBit(uint256 normal) internal pure returns (uint lastBit) {
        assembly {
            let number_ := normal
            if gt(normal, 0xFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF) {
                number_ := shr(0x80, number_)
                lastBit := 0x80
            }
            if gt(number_, 0xFFFFFFFFFFFFFFFF) {
                number_ := shr(0x40, number_)
                lastBit := add(lastBit, 0x40)
            }
            if gt(number_, 0xFFFFFFFF) {
                number_ := shr(0x20, number_)
                lastBit := add(lastBit, 0x20)
            }
            if gt(number_, 0xFFFF) {
                number_ := shr(0x10, number_)
                lastBit := add(lastBit, 0x10)
            }
            if gt(number_, 0xFF) {
                number_ := shr(0x8, number_)
                lastBit := add(lastBit, 0x8)
            }
            if gt(number_, 0xF) {
                number_ := shr(0x4, number_)
                lastBit := add(lastBit, 0x4)
            }
            if gt(number_, 0x3) {
                number_ := shr(0x2, number_)
                lastBit := add(lastBit, 0x2)
            }
            if gt(number_, 0x1) {
                lastBit := add(lastBit, 1)
            }
            if gt(number_, 0) {
                lastBit := add(lastBit, 1)
            }
        }
    }

    /// @dev gets the least significant bit `firstBit` of a `normal` number (position of rightmost 1 in binary format).
    /// e.g.
    /// 5035703444687813576399584 = 10000101010010110100000011111011110010100110100000000011100101001101001101011100000
    /// firstBit =                                                                                               ^-6--^
    function leastSignificantBit(uint256 normal) internal pure returns (uint firstBit) {
        assembly {
            // If number is 0, revert as there is no least significant bit
            if iszero(normal) {
                revert(0, 0)
            }

            // Find first set bit using binary search
            let number_ := normal
            firstBit := 0

            // Check if lower 128 bits are all zero
            if iszero(and(number_, 0xFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF)) {
                number_ := shr(0x80, number_)
                firstBit := 0x80
            }
            // Check if lower 64 bits are all zero
            if iszero(and(number_, 0xFFFFFFFFFFFFFFFF)) {
                number_ := shr(0x40, number_)
                firstBit := add(firstBit, 0x40)
            }
            // Check if lower 32 bits are all zero
            if iszero(and(number_, 0xFFFFFFFF)) {
                number_ := shr(0x20, number_)
                firstBit := add(firstBit, 0x20)
            }
            // Check if lower 16 bits are all zero
            if iszero(and(number_, 0xFFFF)) {
                number_ := shr(0x10, number_)
                firstBit := add(firstBit, 0x10)
            }
            // Check if lower 8 bits are all zero
            if iszero(and(number_, 0xFF)) {
                number_ := shr(0x8, number_)
                firstBit := add(firstBit, 0x8)
            }
            // Check if lower 4 bits are all zero
            if iszero(and(number_, 0xF)) {
                number_ := shr(0x4, number_)
                firstBit := add(firstBit, 0x4)
            }
            // Check if lower 2 bits are all zero
            if iszero(and(number_, 0x3)) {
                number_ := shr(0x2, number_)
                firstBit := add(firstBit, 0x2)
            }
            // Check if lowest bit is zero
            if iszero(and(number_, 0x1)) {
                firstBit := add(firstBit, 1)
            }
            // Add 1 to match the 1-based position counting
            firstBit := add(firstBit, 1)
        }
    }
}

// contracts/libraries/dexV2BaseSlotsLink.sol

/// @notice library that helps in reading / working with storage slot data of Fluid Dex V2 Base.
library DexV2BaseSlotsLink {
    /// @dev storage slot for is auth mapping
    uint256 internal constant DEX_V2_IS_AUTH_MAPPING_SLOT = 0;
    /// @dev storage slot for dex type to admin implementation mapping
    uint256 internal constant DEX_V2_DEX_TYPE_TO_ADMIN_IMPLEMENTATION_MAPPING_SLOT = 1;
    /// @dev storage slot for user stored token amount mapping
    uint256 internal constant DEX_V2_USER_STORED_TOKEN_AMOUNT_MAPPING_SLOT = 2;
    /// @dev storage slot for total auth added amount mapping
    uint256 internal constant DEX_V2_TOTAL_AUTH_ADDED_AMOUNT_MAPPING_SLOT = 3;
    /// @dev storage slot for unaccounted borrow amount mapping
    uint256 internal constant DEX_V2_UNACCOUNTED_BORROW_AMOUNT_MAPPING_SLOT = 4;

    /// @notice Calculating the slot ID for Dex contract for single mapping at `slot_` for `key_`
    function calculateMappingStorageSlot(uint256 slot_, bytes32 key_) internal pure returns (bytes32) {
        return keccak256(abi.encode(key_, slot_));
    }

    /// @notice Calculating the slot ID for Dex contract for double mapping at `slot_` for `key1_` and `key2_`
    function calculateDoubleMappingStorageSlot(
        uint256 slot_,
        bytes32 key1_,
        bytes32 key2_
    ) internal pure returns (bytes32) {
        bytes32 intermediateSlot_ = keccak256(abi.encode(key1_, slot_));
        return keccak256(abi.encode(key2_, intermediateSlot_));
    }

    /// @notice Calculating the slot ID for Dex contract for triple mapping at `slot_` for `key1_`, `key2_` and `key3_`
    function calculateTripleMappingStorageSlot(
        uint256 slot_,
        bytes32 key1_,
        bytes32 key2_,
        bytes32 key3_
    ) internal pure returns (bytes32) {
        bytes32 intermediateSlot1_ = keccak256(abi.encode(key1_, slot_));
        bytes32 intermediateSlot2_ = keccak256(abi.encode(key2_, intermediateSlot1_));
        return keccak256(abi.encode(key3_, intermediateSlot2_));
    }
}

// contracts/libraries/errorTypes.sol

library LibsErrorTypes {
    /***********************************|
    |         LiquidityCalcs            | 
    |__________________________________*/

    /// @notice thrown when supply or borrow exchange price is zero at calc token data (token not configured yet)
    uint256 internal constant LiquidityCalcs__ExchangePriceZero = 70001;

    /// @notice thrown when rate data is set to a version that is not implemented
    uint256 internal constant LiquidityCalcs__UnsupportedRateVersion = 70002;

    /// @notice thrown when the calculated borrow rate turns negative. This should never happen.
    uint256 internal constant LiquidityCalcs__BorrowRateNegative = 70003;

    /***********************************|
    |           SafeTransfer            | 
    |__________________________________*/

    /// @notice thrown when safe transfer from for an ERC20 fails
    uint256 internal constant SafeTransfer__TransferFromFailed = 71001;

    /// @notice thrown when safe transfer for an ERC20 fails
    uint256 internal constant SafeTransfer__TransferFailed = 71002;

    /***********************************|
    |           SafeApprove             | 
    |__________________________________*/

    /// @notice thrown when safe approve from for an ERC20 fails
    uint256 internal constant SafeApprove__ApproveFailed = 81001;
}

// contracts/infiniteProxy/interfaces/iProxy.sol

interface IProxy {
    function setAdmin(address newAdmin_) external;

    function setDummyImplementation(address newDummyImplementation_) external;

    function addImplementation(address implementation_, bytes4[] calldata sigs_) external;

    function removeImplementation(address implementation_) external;

    function getAdmin() external view returns (address);

    function getDummyImplementation() external view returns (address);

    function getImplementationSigs(address impl_) external view returns (bytes4[] memory);

    function getSigsImplementation(bytes4 sig_) external view returns (address);

    function readFromStorage(bytes32 slot_) external view returns (uint256 result_);
}

// contracts/libraries/liquiditySlotsLink.sol

/// @notice library that helps in reading / working with storage slot data of Fluid Liquidity.
/// @dev as all data for Fluid Liquidity is internal, any data must be fetched directly through manual
/// slot reading through this library or, if gas usage is less important, through the FluidLiquidityResolver.
library LiquiditySlotsLink {
    /// @dev storage slot for status at Liquidity
    uint256 internal constant LIQUIDITY_STATUS_SLOT = 1;
    /// @dev storage slot for auths mapping at Liquidity
    uint256 internal constant LIQUIDITY_AUTHS_MAPPING_SLOT = 2;
    /// @dev storage slot for guardians mapping at Liquidity
    uint256 internal constant LIQUIDITY_GUARDIANS_MAPPING_SLOT = 3;
    /// @dev storage slot for user class mapping at Liquidity
    uint256 internal constant LIQUIDITY_USER_CLASS_MAPPING_SLOT = 4;
    /// @dev storage slot for exchangePricesAndConfig mapping at Liquidity
    uint256 internal constant LIQUIDITY_EXCHANGE_PRICES_MAPPING_SLOT = 5;
    /// @dev storage slot for rateData mapping at Liquidity
    uint256 internal constant LIQUIDITY_RATE_DATA_MAPPING_SLOT = 6;
    /// @dev storage slot for totalAmounts mapping at Liquidity
    uint256 internal constant LIQUIDITY_TOTAL_AMOUNTS_MAPPING_SLOT = 7;
    /// @dev storage slot for user supply double mapping at Liquidity
    uint256 internal constant LIQUIDITY_USER_SUPPLY_DOUBLE_MAPPING_SLOT = 8;
    /// @dev storage slot for user borrow double mapping at Liquidity
    uint256 internal constant LIQUIDITY_USER_BORROW_DOUBLE_MAPPING_SLOT = 9;
    /// @dev storage slot for listed tokens array at Liquidity
    uint256 internal constant LIQUIDITY_LISTED_TOKENS_ARRAY_SLOT = 10;
    /// @dev storage slot for configs2 at Liquidity
    uint256 internal constant LIQUIDITY_CONFIGS2_MAPPING_SLOT = 11;

    // --------------------------------
    // @dev stacked uint256 storage slots bits position data for each:

    // ExchangePricesAndConfig
    uint256 internal constant BITS_EXCHANGE_PRICES_BORROW_RATE = 0;
    uint256 internal constant BITS_EXCHANGE_PRICES_FEE = 16;
    uint256 internal constant BITS_EXCHANGE_PRICES_UTILIZATION = 30;
    uint256 internal constant BITS_EXCHANGE_PRICES_UPDATE_THRESHOLD = 44;
    uint256 internal constant BITS_EXCHANGE_PRICES_LAST_TIMESTAMP = 58;
    uint256 internal constant BITS_EXCHANGE_PRICES_SUPPLY_EXCHANGE_PRICE = 91;
    uint256 internal constant BITS_EXCHANGE_PRICES_BORROW_EXCHANGE_PRICE = 155;
    uint256 internal constant BITS_EXCHANGE_PRICES_SUPPLY_RATIO = 219;
    uint256 internal constant BITS_EXCHANGE_PRICES_BORROW_RATIO = 234;
    uint256 internal constant BITS_EXCHANGE_PRICES_USES_CONFIGS2 = 249;

    // RateData:
    uint256 internal constant BITS_RATE_DATA_VERSION = 0;
    // RateData: V1
    uint256 internal constant BITS_RATE_DATA_V1_RATE_AT_UTILIZATION_ZERO = 4;
    uint256 internal constant BITS_RATE_DATA_V1_UTILIZATION_AT_KINK = 20;
    uint256 internal constant BITS_RATE_DATA_V1_RATE_AT_UTILIZATION_KINK = 36;
    uint256 internal constant BITS_RATE_DATA_V1_RATE_AT_UTILIZATION_MAX = 52;
    // RateData: V2
    uint256 internal constant BITS_RATE_DATA_V2_RATE_AT_UTILIZATION_ZERO = 4;
    uint256 internal constant BITS_RATE_DATA_V2_UTILIZATION_AT_KINK1 = 20;
    uint256 internal constant BITS_RATE_DATA_V2_RATE_AT_UTILIZATION_KINK1 = 36;
    uint256 internal constant BITS_RATE_DATA_V2_UTILIZATION_AT_KINK2 = 52;
    uint256 internal constant BITS_RATE_DATA_V2_RATE_AT_UTILIZATION_KINK2 = 68;
    uint256 internal constant BITS_RATE_DATA_V2_RATE_AT_UTILIZATION_MAX = 84;

    // TotalAmounts
    uint256 internal constant BITS_TOTAL_AMOUNTS_SUPPLY_WITH_INTEREST = 0;
    uint256 internal constant BITS_TOTAL_AMOUNTS_SUPPLY_INTEREST_FREE = 64;
    uint256 internal constant BITS_TOTAL_AMOUNTS_BORROW_WITH_INTEREST = 128;
    uint256 internal constant BITS_TOTAL_AMOUNTS_BORROW_INTEREST_FREE = 192;

    // UserSupplyData
    uint256 internal constant BITS_USER_SUPPLY_MODE = 0;
    uint256 internal constant BITS_USER_SUPPLY_AMOUNT = 1;
    uint256 internal constant BITS_USER_SUPPLY_PREVIOUS_WITHDRAWAL_LIMIT = 65;
    uint256 internal constant BITS_USER_SUPPLY_LAST_UPDATE_TIMESTAMP = 129;
    uint256 internal constant BITS_USER_SUPPLY_EXPAND_PERCENT = 162;
    uint256 internal constant BITS_USER_SUPPLY_EXPAND_DURATION = 176;
    uint256 internal constant BITS_USER_SUPPLY_BASE_WITHDRAWAL_LIMIT = 200;
    uint256 internal constant BITS_USER_SUPPLY_DECAY_AMOUNT = 218;
    uint256 internal constant BITS_USER_SUPPLY_DECAY_DURATION_CHECKPOINTS = 244;
    uint256 internal constant BITS_USER_SUPPLY_IS_PAUSED = 255;

    // UserBorrowData
    uint256 internal constant BITS_USER_BORROW_MODE = 0;
    uint256 internal constant BITS_USER_BORROW_AMOUNT = 1;
    uint256 internal constant BITS_USER_BORROW_PREVIOUS_BORROW_LIMIT = 65;
    uint256 internal constant BITS_USER_BORROW_LAST_UPDATE_TIMESTAMP = 129;
    uint256 internal constant BITS_USER_BORROW_EXPAND_PERCENT = 162;
    uint256 internal constant BITS_USER_BORROW_EXPAND_DURATION = 176;
    uint256 internal constant BITS_USER_BORROW_BASE_BORROW_LIMIT = 200;
    uint256 internal constant BITS_USER_BORROW_MAX_BORROW_LIMIT = 218;
    uint256 internal constant BITS_USER_BORROW_IS_PAUSED = 255;

    // Configs2
    uint256 internal constant BITS_CONFIGS2_MAX_UTILIZATION = 0;

    // --------------------------------

    /// @notice Calculating the slot ID for Liquidity contract for single mapping at `slot_` for `key_`
    function calculateMappingStorageSlot(uint256 slot_, address key_) internal pure returns (bytes32) {
        return keccak256(abi.encode(key_, slot_));
    }

    /// @notice Calculating the slot ID for Liquidity contract for double mapping at `slot_` for `key1_` and `key2_`
    function calculateDoubleMappingStorageSlot(
        uint256 slot_,
        address key1_,
        address key2_
    ) internal pure returns (bytes32) {
        bytes32 intermediateSlot_ = keccak256(abi.encode(key1_, slot_));
        return keccak256(abi.encode(key2_, intermediateSlot_));
    }
}

// contracts/libraries/operationControl.sol

library OperationControl {
    // Slot for the Operation state in transient storage
    // bytes32(uint256(keccak256("FLUID_DEX_V2_OPERATION_ACTIVE")) - 1)
    bytes32 private constant OPERATION_ACTIVE_SLOT = 0x3951e0acca6b3e761373733cbf29a850d1b2d764474f1915f718668e96e36ab7;

    function isOperationActive() internal view returns (bool) {
        uint256 value;
        assembly {
            value := tload(OPERATION_ACTIVE_SLOT)
        }
        return value == 1;
    }

    function activateOperation() internal {
        assembly {
            if tload(OPERATION_ACTIVE_SLOT) { revert(0, 0) }
            tstore(OPERATION_ACTIVE_SLOT, 1)
        }
    }

    function deactivateOperation() internal {
        assembly {
            tstore(OPERATION_ACTIVE_SLOT, 0)
        }
    }
}

// contracts/libraries/pendingTransfers.sol

/// @notice Library for managing pending token transfers using transient storage
/// @dev These transfers are temporary and only exist within a single transaction
library PendingTransfers {
    // Custom errors
    error PendingSupplyNotCleared();
    error PendingBorrowNotCleared();
    error PendingTransfersNotCleared();

    // bytes32(uint256(keccak256("FLUID_DEX_V2_PENDING_SUPPLY")) - 1)
    bytes32 constant PENDING_SUPPLY_SLOT = 0x1f9fe0a780efbf168c8fd810da059a7db6663cde8eba217dd821a7835cf20a90;

    // bytes32(uint256(keccak256("FLUID_DEX_V2_PENDING_BORROW")) - 1)
    bytes32 constant PENDING_BORROW_SLOT = 0xc635a7f3d9cd0b7d4d1f19812847a3c1f84d9f5e2122dad3be5b18f057c49939;

    // Slot for tracking the count of tokens with pending supply
    // bytes32(uint256(keccak256("FLUID_DEX_V2_PENDING_SUPPLY_COUNT")) - 1)
    bytes32 constant PENDING_SUPPLY_COUNT_SLOT = 0x160e3eae53eb5e6bab86ba926e1fc6aa97060a9a6c4c61fefab056c4c92aee16;

    // Slot for tracking the count of tokens with pending borrow
    // bytes32(uint256(keccak256("FLUID_DEX_V2_PENDING_BORROW_COUNT")) - 1)
    bytes32 constant PENDING_BORROW_COUNT_SLOT = 0x53abf9dcada09a46758e0e7f58efc5c79e938aa3968f2844595df8b0794c5ab8;

    /// @notice Get the pending supply amount for a token and user
    /// @param token_ The token address
    /// @param user_ The user address
    /// @return amount_ The pending supply amount (can be negative)
    function getPendingSupply(address user_, address token_) internal view returns (int256 amount_) {
        bytes32 key_ = keccak256(abi.encode(PENDING_SUPPLY_SLOT, user_, token_));
        assembly ("memory-safe") {
            amount_ := tload(key_)
        }
    }

    /// @notice Get the pending borrow amount for a token and user
    /// @param token_ The token address
    /// @param user_ The user address
    /// @return amount_ The pending borrow amount (can be negative)
    function getPendingBorrow(address user_, address token_) internal view returns (int256 amount_) {
        bytes32 key_ = keccak256(abi.encode(PENDING_BORROW_SLOT, user_, token_));
        assembly ("memory-safe") {
            amount_ := tload(key_)
        }
    }

    /// @notice Set the pending supply amount for a token and user
    /// @param token_ The token address
    /// @param user_ The user address
    /// @param amount_ The amount to set
    function setPendingSupply(address user_, address token_, int256 amount_) internal {
        bytes32 key_ = keccak256(abi.encode(PENDING_SUPPLY_SLOT, user_, token_));
        int256 previousAmount_;

        assembly ("memory-safe") {
            previousAmount_ := tload(key_)
            tstore(key_, amount_)
        }

        // Update the pending tokens count
        if (previousAmount_ == 0 && amount_ != 0) {
            incrementPendingSupplyCount();
        } else if (previousAmount_ != 0 && amount_ == 0) {
            decrementPendingSupplyCount();
        }
    }

    /// @notice Set the pending borrow amount for a token and user
    /// @param token_ The token address
    /// @param user_ The user address
    /// @param amount_ The amount to set
    function setPendingBorrow(address user_, address token_, int256 amount_) internal {
        bytes32 key_ = keccak256(abi.encode(PENDING_BORROW_SLOT, user_, token_));
        int256 previousAmount_;

        assembly ("memory-safe") {
            previousAmount_ := tload(key_)
            tstore(key_, amount_)
        }

        // Update the pending tokens count
        if (previousAmount_ == 0 && amount_ != 0) {
            incrementPendingBorrowCount();
        } else if (previousAmount_ != 0 && amount_ == 0) {
            decrementPendingBorrowCount();
        }
    }

    /// @notice Update the pending supply amount for a token and user
    /// @param user_ The user address
    /// @param token_ The token address
    /// @param amount_ The amount to add (can be negative)
    function addPendingSupply(address user_, address token_, int256 amount_) internal {
        if (amount_ == 0) return;

        bytes32 key_ = keccak256(abi.encode(PENDING_SUPPLY_SLOT, user_, token_));
        int256 previousAmount_;
        assembly ("memory-safe") {
            previousAmount_ := tload(key_)
        }
        int256 newAmount_ = previousAmount_ + amount_;
        assembly ("memory-safe") {
            tstore(key_, newAmount_)
        }

        // Update the pending tokens count
        if (previousAmount_ == 0 && newAmount_ != 0) {
            incrementPendingSupplyCount();
        } else if (previousAmount_ != 0 && newAmount_ == 0) {
            decrementPendingSupplyCount();
        }
    }

    /// @notice Update the pending borrow amount for a token and user
    /// @param user_ The user address
    /// @param token_ The token address
    /// @param amount_ The amount to add (can be negative)
    function addPendingBorrow(address user_, address token_, int256 amount_) internal {
        if (amount_ == 0) return;

        bytes32 key_ = keccak256(abi.encode(PENDING_BORROW_SLOT, user_, token_));
        int256 previousAmount_;
        assembly ("memory-safe") {
            previousAmount_ := tload(key_)
        }
        int256 newAmount_ = previousAmount_ + amount_;
        assembly ("memory-safe") {
            tstore(key_, newAmount_)
        }

        // Update the pending tokens count
        if (previousAmount_ == 0 && newAmount_ != 0) {
            incrementPendingBorrowCount();
        } else if (previousAmount_ != 0 && newAmount_ == 0) {
            decrementPendingBorrowCount();
        }
    }

    /// @notice Get the count of tokens with pending supply
    /// @return count_ The number of tokens with non-zero pending supply
    function getPendingSupplyCount() internal view returns (uint256 count_) {
        assembly ("memory-safe") {
            count_ := tload(PENDING_SUPPLY_COUNT_SLOT)
        }
    }

    /// @notice Get the count of tokens with pending borrow
    /// @return count_ The number of tokens with non-zero pending borrow
    function getPendingBorrowCount() internal view returns (uint256 count_) {
        assembly ("memory-safe") {
            count_ := tload(PENDING_BORROW_COUNT_SLOT)
        }
    }

    /// @notice Increment the count of tokens with pending supply
    function incrementPendingSupplyCount() internal {
        assembly ("memory-safe") {
            tstore(PENDING_SUPPLY_COUNT_SLOT, add(tload(PENDING_SUPPLY_COUNT_SLOT), 1))
        }
    }

    /// @notice Increment the count of tokens with pending borrow
    function incrementPendingBorrowCount() internal {
        assembly ("memory-safe") {
            tstore(PENDING_BORROW_COUNT_SLOT, add(tload(PENDING_BORROW_COUNT_SLOT), 1))
        }
    }

    /// @notice Decrement the count of tokens with pending supply
    function decrementPendingSupplyCount() internal {
        assembly ("memory-safe") {
            tstore(PENDING_SUPPLY_COUNT_SLOT, sub(tload(PENDING_SUPPLY_COUNT_SLOT), 1))
        }
    }

    /// @notice Decrement the count of tokens with pending borrow
    function decrementPendingBorrowCount() internal {
        assembly ("memory-safe") {
            tstore(PENDING_BORROW_COUNT_SLOT, sub(tload(PENDING_BORROW_COUNT_SLOT), 1))
        }
    }

    /// @notice Check if all pending supply transfers have been cleared
    /// @return True if all pending supply transfers are zero
    function allPendingSupplyCleared() internal view returns (bool) {
        return getPendingSupplyCount() == 0;
    }

    /// @notice Check if all pending borrow transfers have been cleared
    /// @return True if all pending borrow transfers are zero
    function allPendingBorrowCleared() internal view returns (bool) {
        return getPendingBorrowCount() == 0;
    }

    /// @notice Check if all pending transfers (both supply and borrow) have been cleared
    /// @return True if all pending transfers are zero
    function allPendingTransfersCleared() internal view returns (bool) {
        return allPendingSupplyCleared() && allPendingBorrowCleared();
    }

    /// @notice Require that all pending supply transfers have been cleared
    function requireAllPendingSupplyCleared() internal view {
        if(!allPendingSupplyCleared()) revert PendingSupplyNotCleared();
    }

    /// @notice Require that all pending borrow transfers have been cleared
    function requireAllPendingBorrowCleared() internal view {
        if(!allPendingBorrowCleared()) revert PendingBorrowNotCleared();
    }

    /// @notice Require that all pending transfers (both supply and borrow) have been cleared
    /// @dev Call this at the end of transactions to ensure all tokens are properly settled
    function requireAllPendingTransfersCleared() internal view {
        if(!allPendingTransfersCleared()) revert PendingTransfersNotCleared();
    }
}

// contracts/libraries/reentrancyLock.sol

library ReentrancyLock {
    // bytes32(uint256(keccak256("FLUID_REENTRANCY_LOCK")) - 1)
    bytes32 constant REENTRANCY_LOCK_SLOT = 0xb9cde754d19acfff2b3ccabc66f256d3563a0bc5805da4205f01a9bda38a2df7;

    function lock() internal {
        assembly {
            if tload(REENTRANCY_LOCK_SLOT) { revert(0, 0) }
            tstore(REENTRANCY_LOCK_SLOT, 1)
        }
    }

    function unlock() internal {
        assembly { tstore(REENTRANCY_LOCK_SLOT, 0) }
    }
}

// contracts/liquidity/adminModule/structs.sol

abstract contract Structs {
    struct AddressBool {
        address addr;
        bool value;
    }

    struct AddressUint256 {
        address addr;
        uint256 value;
    }

    /// @notice struct to set borrow rate data for version 1
    struct RateDataV1Params {
        ///
        /// @param token for rate data
        address token;
        ///
        /// @param kink in borrow rate. in 1e2: 100% = 10_000; 1% = 100
        /// utilization below kink usually means slow increase in rate, once utilization is above kink borrow rate increases fast
        uint256 kink;
        ///
        /// @param rateAtUtilizationZero desired borrow rate when utilization is zero. in 1e2: 100% = 10_000; 1% = 100
        /// i.e. constant minimum borrow rate
        /// e.g. at utilization = 0.01% rate could still be at least 4% (rateAtUtilizationZero would be 400 then)
        uint256 rateAtUtilizationZero;
        ///
        /// @param rateAtUtilizationKink borrow rate when utilization is at kink. in 1e2: 100% = 10_000; 1% = 100
        /// e.g. when rate should be 7% at kink then rateAtUtilizationKink would be 700
        uint256 rateAtUtilizationKink;
        ///
        /// @param rateAtUtilizationMax borrow rate when utilization is maximum at 100%. in 1e2: 100% = 10_000; 1% = 100
        /// e.g. when rate should be 125% at 100% then rateAtUtilizationMax would be 12_500
        uint256 rateAtUtilizationMax;
    }

    /// @notice struct to set borrow rate data for version 2
    struct RateDataV2Params {
        ///
        /// @param token for rate data
        address token;
        ///
        /// @param kink1 first kink in borrow rate. in 1e2: 100% = 10_000; 1% = 100
        /// utilization below kink 1 usually means slow increase in rate, once utilization is above kink 1 borrow rate increases faster
        uint256 kink1;
        ///
        /// @param kink2 second kink in borrow rate. in 1e2: 100% = 10_000; 1% = 100
        /// utilization below kink 2 usually means slow / medium increase in rate, once utilization is above kink 2 borrow rate increases fast
        uint256 kink2;
        ///
        /// @param rateAtUtilizationZero desired borrow rate when utilization is zero. in 1e2: 100% = 10_000; 1% = 100
        /// i.e. constant minimum borrow rate
        /// e.g. at utilization = 0.01% rate could still be at least 4% (rateAtUtilizationZero would be 400 then)
        uint256 rateAtUtilizationZero;
        ///
        /// @param rateAtUtilizationKink1 desired borrow rate when utilization is at first kink. in 1e2: 100% = 10_000; 1% = 100
        /// e.g. when rate should be 7% at first kink then rateAtUtilizationKink would be 700
        uint256 rateAtUtilizationKink1;
        ///
        /// @param rateAtUtilizationKink2 desired borrow rate when utilization is at second kink. in 1e2: 100% = 10_000; 1% = 100
        /// e.g. when rate should be 7% at second kink then rateAtUtilizationKink would be 1_200
        uint256 rateAtUtilizationKink2;
        ///
        /// @param rateAtUtilizationMax desired borrow rate when utilization is maximum at 100%. in 1e2: 100% = 10_000; 1% = 100
        /// e.g. when rate should be 125% at 100% then rateAtUtilizationMax would be 12_500
        uint256 rateAtUtilizationMax;
    }

    /// @notice struct to set token config
    struct TokenConfig {
        ///
        /// @param token address
        address token;
        ///
        /// @param fee charges on borrower's interest. in 1e2: 100% = 10_000; 1% = 100
        uint256 fee;
        ///
        /// @param threshold on when to update the storage slot. in 1e2: 100% = 10_000; 1% = 100
        uint256 threshold;
        ///
        /// @param maxUtilization maximum allowed utilization. in 1e2: 100% = 10_000; 1% = 100
        ///                       set to 100% to disable and have default limit of 100% (avoiding SLOAD).
        uint256 maxUtilization;
    }

    /// @notice struct to set user supply & withdrawal config
    struct UserSupplyConfig {
        ///
        /// @param user address
        address user;
        ///
        /// @param token address
        address token;
        ///
        /// @param mode: 0 = without interest. 1 = with interest
        uint8 mode;
        ///
        /// @param expandPercent withdrawal limit expand percent. in 1e2: 100% = 10_000; 1% = 100
        /// Also used to calculate rate at which withdrawal limit should decrease (instant).
        uint256 expandPercent;
        ///
        /// @param expandDuration withdrawal limit expand duration in seconds.
        /// used to calculate rate together with expandPercent
        uint256 expandDuration;
        ///
        /// @param baseWithdrawalLimit base limit, below this, user can withdraw the entire amount.
        /// amount in raw (to be multiplied with exchange price) or normal depends on configured mode in user config for the token:
        /// with interest -> raw, without interest -> normal
        uint256 baseWithdrawalLimit;
    }

    /// @notice struct to set user borrow & payback config
    struct UserBorrowConfig {
        ///
        /// @param user address
        address user;
        ///
        /// @param token address
        address token;
        ///
        /// @param mode: 0 = without interest. 1 = with interest
        uint8 mode;
        ///
        /// @param expandPercent debt limit expand percent. in 1e2: 100% = 10_000; 1% = 100
        /// Also used to calculate rate at which debt limit should decrease (instant).
        uint256 expandPercent;
        ///
        /// @param expandDuration debt limit expand duration in seconds.
        /// used to calculate rate together with expandPercent
        uint256 expandDuration;
        ///
        /// @param baseDebtCeiling base borrow limit. until here, borrow limit remains as baseDebtCeiling
        /// (user can borrow until this point at once without stepped expansion). Above this, automated limit comes in place.
        /// amount in raw (to be multiplied with exchange price) or normal depends on configured mode in user config for the token:
        /// with interest -> raw, without interest -> normal
        uint256 baseDebtCeiling;
        ///
        /// @param maxDebtCeiling max borrow ceiling, maximum amount the user can borrow.
        /// amount in raw (to be multiplied with exchange price) or normal depends on configured mode in user config for the token:
        /// with interest -> raw, without interest -> normal
        uint256 maxDebtCeiling;
    }
}

// contracts/libraries/safeTransfer.sol

/// @notice provides minimalistic methods for safe transfers, e.g. ERC20 safeTransferFrom
library SafeTransfer {
    // pass max. 50k gas for native transfers. This ensures support for some realistic
    // scenarios like WETH deposits in receive() but as restrictive as possible.
    uint256 internal constant MAX_NATIVE_TRANSFER_GAS = 50000;

    error FluidSafeTransferError(uint256 errorId_);

    /// @dev Transfer `amount_` of `token_` from `from_` to `to_`, spending the approval given by `from_` to the
    /// calling contract. If `token_` returns no value, non-reverting calls are assumed to be successful.
    /// Minimally modified from Solmate SafeTransferLib (address as input param for token, Custom Error):
    /// https://github.com/transmissions11/solmate/blob/50e15bb566f98b7174da9b0066126a4c3e75e0fd/src/utils/SafeTransferLib.sol#L31-L63
    function safeTransferFrom(address token_, address from_, address to_, uint256 amount_) internal {
        bool success_;

        /// @solidity memory-safe-assembly
        assembly {
            // Get a pointer to some free memory.
            let freeMemoryPointer := mload(0x40)

            // Write the abi-encoded calldata into memory, beginning with the function selector.
            mstore(freeMemoryPointer, 0x23b872dd00000000000000000000000000000000000000000000000000000000)
            mstore(add(freeMemoryPointer, 4), and(from_, 0xffffffffffffffffffffffffffffffffffffffff)) // Append and mask the "from_" argument.
            mstore(add(freeMemoryPointer, 36), and(to_, 0xffffffffffffffffffffffffffffffffffffffff)) // Append and mask the "to_" argument.
            mstore(add(freeMemoryPointer, 68), amount_) // Append the "amount_" argument. Masking not required as it's a full 32 byte type.

            success_ := and(
                // Set success to whether the call reverted, if not we check it either
                // returned exactly 1 (can't just be non-zero data), or had no return data.
                or(and(eq(mload(0), 1), gt(returndatasize(), 31)), iszero(returndatasize())),
                // We use 100 because the length of our calldata totals up like so: 4 + 32 * 3.
                // We use 0 and 32 to copy up to 32 bytes of return data into the scratch space.
                // Counterintuitively, this call must be positioned second to the or() call in the
                // surrounding and() call or else returndatasize() will be zero during the computation.
                call(gas(), token_, 0, freeMemoryPointer, 100, 0, 32)
            )
        }

        if (!success_) {
            revert FluidSafeTransferError(LibsErrorTypes.SafeTransfer__TransferFromFailed);
        }
    }

    /// @dev Transfer `amount_` of `token_` to `to_`.
    /// If `token_` returns no value, non-reverting calls are assumed to be successful.
    /// Minimally modified from Solmate SafeTransferLib (address as input param for token, Custom Error):
    /// https://github.com/transmissions11/solmate/blob/50e15bb566f98b7174da9b0066126a4c3e75e0fd/src/utils/SafeTransferLib.sol#L65-L95
    function safeTransfer(address token_, address to_, uint256 amount_) internal {
        bool success_;

        /// @solidity memory-safe-assembly
        assembly {
            // Get a pointer to some free memory.
            let freeMemoryPointer := mload(0x40)

            // Write the abi-encoded calldata into memory, beginning with the function selector.
            mstore(freeMemoryPointer, 0xa9059cbb00000000000000000000000000000000000000000000000000000000)
            mstore(add(freeMemoryPointer, 4), and(to_, 0xffffffffffffffffffffffffffffffffffffffff)) // Append and mask the "to_" argument.
            mstore(add(freeMemoryPointer, 36), amount_) // Append the "amount_" argument. Masking not required as it's a full 32 byte type.

            success_ := and(
                // Set success to whether the call reverted, if not we check it either
                // returned exactly 1 (can't just be non-zero data), or had no return data.
                or(and(eq(mload(0), 1), gt(returndatasize(), 31)), iszero(returndatasize())),
                // We use 68 because the length of our calldata totals up like so: 4 + 32 * 2.
                // We use 0 and 32 to copy up to 32 bytes of return data into the scratch space.
                // Counterintuitively, this call must be positioned second to the or() call in the
                // surrounding and() call or else returndatasize() will be zero during the computation.
                call(gas(), token_, 0, freeMemoryPointer, 68, 0, 32)
            )
        }

        if (!success_) {
            revert FluidSafeTransferError(LibsErrorTypes.SafeTransfer__TransferFailed);
        }
    }

    /// @dev Transfer `amount_` of ` native token to `to_`.
    /// Minimally modified from Solmate SafeTransferLib (Custom Error):
    /// https://github.com/transmissions11/solmate/blob/50e15bb566f98b7174da9b0066126a4c3e75e0fd/src/utils/SafeTransferLib.sol#L15-L25
    function safeTransferNative(address to_, uint256 amount_) internal {
        bool success_;

        /// @solidity memory-safe-assembly
        assembly {
            // Transfer the ETH and store if it succeeded or not. Pass limited gas
            success_ := call(MAX_NATIVE_TRANSFER_GAS, to_, amount_, 0, 0, 0, 0)
        }

        if (!success_) {
            revert FluidSafeTransferError(LibsErrorTypes.SafeTransfer__TransferFailed);
        }
    }
}

// contracts/liquidity/interfaces/iLiquidity.sol

interface IFluidLiquidityAdmin {
    /// @notice adds/removes auths. Auths generally could be contracts which can have restricted actions defined on contract.
    ///         auths can be helpful in reducing governance overhead where it's not needed.
    /// @param authsStatus_ array of structs setting allowed status for an address.
    ///                     status true => add auth, false => remove auth
    function updateAuths(Structs.AddressBool[] calldata authsStatus_) external;

    /// @notice adds/removes guardians. Only callable by Governance.
    /// @param guardiansStatus_ array of structs setting allowed status for an address.
    ///                         status true => add guardian, false => remove guardian
    function updateGuardians(Structs.AddressBool[] calldata guardiansStatus_) external;

    /// @notice changes the revenue collector address (contract that is sent revenue). Only callable by Governance.
    /// @param revenueCollector_  new revenue collector address
    function updateRevenueCollector(address revenueCollector_) external;

    /// @notice changes current status, e.g. for pausing or unpausing all user operations. Only callable by Auths.
    /// @param newStatus_ new status
    ///        status = 2 -> pause, status = 1 -> resume.
    function changeStatus(uint256 newStatus_) external;

    /// @notice                  update tokens rate data version 1. Only callable by Auths.
    /// @param tokensRateData_   array of RateDataV1Params with rate data to set for each token
    function updateRateDataV1s(Structs.RateDataV1Params[] calldata tokensRateData_) external;

    /// @notice                  update tokens rate data version 2. Only callable by Auths.
    /// @param tokensRateData_   array of RateDataV2Params with rate data to set for each token
    function updateRateDataV2s(Structs.RateDataV2Params[] calldata tokensRateData_) external;

    /// @notice updates token configs: fee charge on borrowers interest & storage update utilization threshold.
    ///         Only callable by Auths.
    /// @param tokenConfigs_ contains token address, fee & utilization threshold
    function updateTokenConfigs(Structs.TokenConfig[] calldata tokenConfigs_) external;

    /// @notice updates user classes: 0 is for new protocols, 1 is for established protocols.
    ///         Only callable by Auths.
    /// @param userClasses_ struct array of uint256 value to assign for each user address
    function updateUserClasses(Structs.AddressUint256[] calldata userClasses_) external;

    /// @notice sets user supply configs per token basis. Eg: with interest or interest-free and automated limits.
    ///         Only callable by Auths.
    ///         Resets decay limit to 0.
    /// @param userSupplyConfigs_ struct array containing user supply config, see `UserSupplyConfig` struct for more info
    function updateUserSupplyConfigs(Structs.UserSupplyConfig[] memory userSupplyConfigs_) external;

    /// @notice sets a new withdrawal limit as the current limit for a certain user. Resets decay limit to 0
    /// @param user_ user address for which to update the withdrawal limit
    /// @param token_ token address for which to update the withdrawal limit
    /// @param newLimit_ new limit until which user supply can decrease to.
    ///                  Important: input in raw. Must account for exchange price in input param calculation.
    ///                  Note any limit that is < max expansion or > current user supply will set max expansion limit or
    ///                  current user supply as limit respectively.
    ///                  - set 0 to make maximum possible withdrawable: instant full expansion, and if that goes
    ///                  below base limit then fully down to 0.
    ///                  - set type(uint256).max to make current withdrawable 0 (sets current user supply as limit).
    function updateUserWithdrawalLimit(address user_, address token_, uint256 newLimit_) external;

    /// @notice setting user borrow configs per token basis. Eg: with interest or interest-free and automated limits.
    ///         Only callable by Auths.
    /// @param userBorrowConfigs_ struct array containing user borrow config, see `UserBorrowConfig` struct for more info
    function updateUserBorrowConfigs(Structs.UserBorrowConfig[] memory userBorrowConfigs_) external;

    /// @notice pause operations for a particular user in class 0 (class 1 users can't be paused by guardians).
    /// Only callable by Guardians.
    /// @param user_          address of user to pause operations for
    /// @param supplyTokens_  token addresses to pause withdrawals for
    /// @param borrowTokens_  token addresses to pause borrowings for
    function pauseUser(address user_, address[] calldata supplyTokens_, address[] calldata borrowTokens_) external;

    /// @notice unpause operations for a particular user in class 0 (class 1 users can't be paused by guardians).
    /// Only callable by Guardians.
    /// @param user_          address of user to unpause operations for
    /// @param supplyTokens_  token addresses to unpause withdrawals for
    /// @param borrowTokens_  token addresses to unpause borrowings for
    function unpauseUser(address user_, address[] calldata supplyTokens_, address[] calldata borrowTokens_) external;

    /// @notice         collects revenue for tokens to configured revenueCollector address.
    /// @param tokens_  array of tokens to collect revenue for
    /// @dev            Note that this can revert if token balance is < revenueAmount (utilization > 100%)
    function collectRevenue(address[] calldata tokens_) external;

    /// @notice gets the current updated exchange prices for n tokens and updates all prices, rates related data in storage.
    /// @param tokens_ tokens to update exchange prices for
    /// @return supplyExchangePrices_ new supply rates of overall system for each token
    /// @return borrowExchangePrices_ new borrow rates of overall system for each token
    function updateExchangePrices(
        address[] calldata tokens_
    ) external returns (uint256[] memory supplyExchangePrices_, uint256[] memory borrowExchangePrices_);
}

interface IFluidLiquidityLogic is IFluidLiquidityAdmin {
    /// @notice Single function which handles supply, withdraw, borrow & payback
    /// @param token_ address of token (0xEeeeeEeeeEeEeeEeEeEeeEEEeeeeEeeeeeeeEEeE for native)
    /// @param supplyAmount_ if +ve then supply, if -ve then withdraw, if 0 then nothing
    /// @param borrowAmount_ if +ve then borrow, if -ve then payback, if 0 then nothing
    /// @param withdrawTo_ if withdrawal then to which address
    /// @param borrowTo_ if borrow then to which address
    /// @param callbackData_ callback data passed to `liquidityCallback` method of protocol
    /// @return memVar3_ updated supplyExchangePrice
    /// @return memVar4_ updated borrowExchangePrice
    /// @dev to trigger skipping in / out transfers (gas optimization):
    /// -  ` callbackData_` MUST be encoded so that "from" address is the last 20 bytes in the last 32 bytes slot,
    ///     also for native token operations where liquidityCallback is not triggered!
    ///     from address must come at last position if there is more data. I.e. encode like:
    ///     abi.encode(otherVar1, otherVar2, FROM_ADDRESS). Note dynamic types used with abi.encode come at the end
    ///     so if dynamic types are needed, you must use abi.encodePacked to ensure the from address is at the end.
    /// -   this "from" address must match withdrawTo_ or borrowTo_ and must be == `msg.sender`
    /// -   `callbackData_` must in addition to the from address as described above include bytes32 SKIP_TRANSFERS
    ///     in the slot before (bytes 32 to 63)
    /// -   `msg.value` must be 0.
    /// -   Amounts must be either:
    ///     -  supply(+) == borrow(+), withdraw(-) == payback(-).
    ///     -  Liquidity must be on the winning side (deposit < borrow OR payback < withdraw).
    function operate(
        address token_,
        int256 supplyAmount_,
        int256 borrowAmount_,
        address withdrawTo_,
        address borrowTo_,
        bytes calldata callbackData_
    ) external payable returns (uint256 memVar3_, uint256 memVar4_);
}

interface IFluidLiquidity is IProxy, IFluidLiquidityLogic {}

// contracts/protocols/dexV2/base/other/interfaces.sol

/// @dev Interface for ERC-1822 UUPS compatibility check
interface IERC1822Proxiable {
    function proxiableUUID() external view returns (bytes32);
}

interface IDexV2Implementation {
    function getDexTypeAndLiquidityAddr() external view returns (uint256, address);
}

interface IDexV2Callbacks {
    function startOperationCallback(bytes calldata data_) external returns (bytes memory);

    function dexCallback(address token_, address to_, uint256 amount_) external;
}

// contracts/libraries/liquidityCalcs.sol

/// @notice implements calculation methods used for Fluid liquidity such as updated exchange prices,
/// borrow rate, withdrawal / borrow limits, revenue amount.
library LiquidityCalcs {
    error FluidLiquidityCalcsError(uint256 errorId_);

    /// @notice emitted if the calculated borrow rate surpassed max borrow rate (16 bits) and was capped at maximum value 65535
    event BorrowRateMaxCap();

    /// @dev constants as from Liquidity variables.sol
    uint256 internal constant EXCHANGE_PRICES_PRECISION = 1e12;

    /// @dev Ignoring leap years
    uint256 internal constant SECONDS_PER_YEAR = 365 days;
    // constants used for BigMath conversion from and to storage
    uint256 internal constant DEFAULT_EXPONENT_SIZE = 8;
    uint256 internal constant DEFAULT_EXPONENT_MASK = 0xFF;

    uint256 internal constant FOUR_DECIMALS = 1e4;
    uint256 internal constant TWELVE_DECIMALS = 1e12;
    uint256 internal constant X14 = 0x3fff;
    uint256 internal constant X15 = 0x7fff;
    uint256 internal constant X16 = 0xffff;
    uint256 internal constant X18 = 0x3ffff;
    uint256 internal constant X24 = 0xffffff;
    uint256 internal constant X33 = 0x1ffffffff;
    uint256 internal constant X64 = 0xffffffffffffffff;

    ///////////////////////////////////////////////////////////////////////////
    //////////                  CALC EXCHANGE PRICES                  /////////
    ///////////////////////////////////////////////////////////////////////////

    /// @dev calculates interest (exchange prices) for a token given its' exchangePricesAndConfig from storage.
    /// @param exchangePricesAndConfig_ exchange prices and config packed uint256 read from storage
    /// @return supplyExchangePrice_ updated supplyExchangePrice
    /// @return borrowExchangePrice_ updated borrowExchangePrice
    function calcExchangePrices(
        uint256 exchangePricesAndConfig_
    ) internal view returns (uint256 supplyExchangePrice_, uint256 borrowExchangePrice_) {
        // Extracting exchange prices
        supplyExchangePrice_ =
            (exchangePricesAndConfig_ >> LiquiditySlotsLink.BITS_EXCHANGE_PRICES_SUPPLY_EXCHANGE_PRICE) &
            X64;
        borrowExchangePrice_ =
            (exchangePricesAndConfig_ >> LiquiditySlotsLink.BITS_EXCHANGE_PRICES_BORROW_EXCHANGE_PRICE) &
            X64;

        if (supplyExchangePrice_ == 0 || borrowExchangePrice_ == 0) {
            revert FluidLiquidityCalcsError(LibsErrorTypes.LiquidityCalcs__ExchangePriceZero);
        }

        uint256 temp_ = exchangePricesAndConfig_ & X16; // temp_ = borrowRate

        unchecked {
            // last timestamp can not be > current timestamp
            uint256 secondsSinceLastUpdate_ = block.timestamp -
                ((exchangePricesAndConfig_ >> LiquiditySlotsLink.BITS_EXCHANGE_PRICES_LAST_TIMESTAMP) & X33);

            uint256 borrowRatio_ = (exchangePricesAndConfig_ >> LiquiditySlotsLink.BITS_EXCHANGE_PRICES_BORROW_RATIO) &
                X15;
            if (secondsSinceLastUpdate_ == 0 || temp_ == 0 || borrowRatio_ == 1) {
                // if no time passed, borrow rate is 0, or no raw borrowings: no exchange price update needed
                // (if borrowRatio_ == 1 means there is only borrowInterestFree, as first bit is 1 and rest is 0)
                return (supplyExchangePrice_, borrowExchangePrice_);
            }

            // calculate new borrow exchange price.
            // formula borrowExchangePriceIncrease: previous price * borrow rate * secondsSinceLastUpdate_.
            // nominator is max uint112 (uint64 * uint16 * uint32). Divisor can not be 0.
            borrowExchangePrice_ +=
                (borrowExchangePrice_ * temp_ * secondsSinceLastUpdate_) /
                (SECONDS_PER_YEAR * FOUR_DECIMALS);

            // FOR SUPPLY EXCHANGE PRICE:
            // all yield paid by borrowers (in mode with interest) goes to suppliers in mode with interest.
            // formula: previous price * supply rate * secondsSinceLastUpdate_.
            // where supply rate = (borrow rate  - revenueFee%) * ratioSupplyYield. And
            // ratioSupplyYield = utilization * supplyRatio * borrowRatio
            //
            // Example:
            // supplyRawInterest is 80, supplyInterestFree is 20. totalSupply is 100. BorrowedRawInterest is 50.
            // BorrowInterestFree is 10. TotalBorrow is 60. borrow rate 40%, revenueFee 10%.
            // yield is 10 (so half a year must have passed).
            // supplyRawInterest must become worth 89. totalSupply must become 109. BorrowedRawInterest must become 60.
            // borrowInterestFree must still be 10. supplyInterestFree still 20. totalBorrow 70.
            // supplyExchangePrice would have to go from 1 to 1,125 (+ 0.125). borrowExchangePrice from 1 to 1,2 (+0.2).
            // utilization is 60%. supplyRatio = 20 / 80 = 25% (only 80% of lenders receiving yield).
            // borrowRatio = 10 / 50 = 20% (only 83,333% of borrowers paying yield):
            // x of borrowers paying yield = 100% - (20 / (100 + 20)) = 100% - 16.6666666% = 83,333%.
            // ratioSupplyYield = 60% * 83,33333% * (100% + 25%) = 62,5%
            // supplyRate = (40% * (100% - 10%)) * 62,5% = 36% * 62,5% = 22.5%
            // increase in supplyExchangePrice, assuming 100 as previous price.
            // 100 * 22,5% * 1/2 (half a year) = 0,1125.
            // cross-check supplyRawInterest worth = 80 * 1.1125 = 89. totalSupply worth = 89 + 20.

            // -------------- 1. calculate ratioSupplyYield --------------------------------
            // step1: utilization * supplyRatio (or actually part of lenders receiving yield)

            // temp_ => supplyRatio (in 1e2: 100% = 10_000; 1% = 100 -> max value 16_383)
            // if first bit 0 then ratio is supplyInterestFree / supplyWithInterest (supplyWithInterest is bigger)
            // else ratio is supplyWithInterest / supplyInterestFree (supplyInterestFree is bigger)
            temp_ = (exchangePricesAndConfig_ >> LiquiditySlotsLink.BITS_EXCHANGE_PRICES_SUPPLY_RATIO) & X15;

            if (temp_ == 1) {
                // if no raw supply: no exchange price update needed
                // (if supplyRatio_ == 1 means there is only supplyInterestFree, as first bit is 1 and rest is 0)
                return (supplyExchangePrice_, borrowExchangePrice_);
            }

            // ratioSupplyYield precision is 1e27 as 100% for increased precision when supplyInterestFree > supplyWithInterest
            if (temp_ & 1 == 1) {
                // ratio is supplyWithInterest / supplyInterestFree (supplyInterestFree is bigger)
                temp_ = temp_ >> 1;

                // Note: case where temp_ == 0 (only supplyInterestFree, no yield) already covered by early return
                // in the if statement a little above.

                // based on above example but supplyRawInterest is 20, supplyInterestFree is 80. no fee.
                // supplyRawInterest must become worth 30. totalSupply must become 110.
                // supplyExchangePrice would have to go from 1 to 1,5. borrowExchangePrice from 1 to 1,2.
                // so ratioSupplyYield must come out as 2.5 (250%).
                // supplyRatio would be (20 * 10_000 / 80) = 2500. but must be inverted.
                temp_ = (1e27 * FOUR_DECIMALS) / temp_; // e.g. 1e31 / 2500 = 4e27. (* 1e27 for precision)
                // e.g. 5_000 * (1e27 + 4e27) / 1e27 = 25_000 (=250%).
                temp_ =
                    // utilization * (100% + 100% / supplyRatio)
                    (((exchangePricesAndConfig_ >> LiquiditySlotsLink.BITS_EXCHANGE_PRICES_UTILIZATION) & X14) *
                        (1e27 + temp_)) / // extract utilization (max 16_383 so there is no way this can overflow).
                    (FOUR_DECIMALS);
                // max possible value of temp_ here is 16383 * (1e27 + 1e31) / 1e4 = ~1.64e31
            } else {
                // ratio is supplyInterestFree / supplyWithInterest (supplyWithInterest is bigger)
                temp_ = temp_ >> 1;
                // if temp_ == 0 then only supplyWithInterest => full yield. temp_ is already 0

                // e.g. 5_000 * 10_000 + (20 * 10_000 / 80) / 10_000 = 5000 * 12500 / 10000 = 6250 (=62.5%).
                temp_ =
                    // 1e27 * utilization * (100% + supplyRatio) / 100%
                    (1e27 *
                        ((exchangePricesAndConfig_ >> LiquiditySlotsLink.BITS_EXCHANGE_PRICES_UTILIZATION) & X14) * // extract utilization (max 16_383 so there is no way this can overflow).
                        (FOUR_DECIMALS + temp_)) /
                    (FOUR_DECIMALS * FOUR_DECIMALS);
                // max possible temp_ value: 1e27 * 16383 * 2e4 / 1e8 = 3.2766e27
            }
            // from here temp_ => ratioSupplyYield (utilization * supplyRatio part) scaled by 1e27. max possible value ~1.64e31

            // step2 of ratioSupplyYield: add borrowRatio (only x% of borrowers paying yield)
            if (borrowRatio_ & 1 == 1) {
                // ratio is borrowWithInterest / borrowInterestFree (borrowInterestFree is bigger)
                borrowRatio_ = borrowRatio_ >> 1;
                // borrowRatio_ => x of total bororwers paying yield. scale to 1e27.

                // Note: case where borrowRatio_ == 0 (only borrowInterestFree, no yield) already covered
                // at the beginning of the method by early return if `borrowRatio_ == 1`.

                // based on above example but borrowRawInterest is 10, borrowInterestFree is 50. no fee. borrowRatio = 20%.
                // so only 16.66% of borrowers are paying yield. so the 100% - part of the formula is not needed.
                // x of borrowers paying yield = (borrowRatio / (100 + borrowRatio)) = 16.6666666%
                // borrowRatio_ => x of total bororwers paying yield. scale to 1e27.
                borrowRatio_ = (borrowRatio_ * 1e27) / (FOUR_DECIMALS + borrowRatio_);
                // max value here for borrowRatio_ is (1e31 / (1e4 + 1e4))= 5e26 (= 50% of borrowers paying yield).
            } else {
                // ratio is borrowInterestFree / borrowWithInterest (borrowWithInterest is bigger)
                borrowRatio_ = borrowRatio_ >> 1;

                // borrowRatio_ => x of total bororwers paying yield. scale to 1e27.
                // x of borrowers paying yield = 100% - (borrowRatio / (100 + borrowRatio)) = 100% - 16.6666666% = 83,333%.
                borrowRatio_ = (1e27 - ((borrowRatio_ * 1e27) / (FOUR_DECIMALS + borrowRatio_)));
                // borrowRatio can never be > 100%. so max subtraction can be 100% - 100% / 200%.
                // or if borrowRatio_ is 0 -> 100% - 0. or if borrowRatio_ is 1 -> 100% - 1 / 101.
                // max value here for borrowRatio_ is 1e27 - 0 = 1e27 (= 100% of borrowers paying yield).
            }

            // temp_ => ratioSupplyYield. scaled down from 1e25 = 1% each to normal percent precision 1e2 = 1%.
            // max nominator value is ~1.64e31 * 1e27 = 1.64e58. max result = 1.64e8
            temp_ = (FOUR_DECIMALS * temp_ * borrowRatio_) / 1e54;

            // 2. calculate supply rate
            // temp_ => supply rate (borrow rate  - revenueFee%) * ratioSupplyYield.
            // division part is done in next step to increase precision. (divided by 2x FOUR_DECIMALS, fee + borrowRate)
            // Note that all calculation divisions for supplyExchangePrice are rounded down.
            // Note supply rate can be bigger than the borrowRate, e.g. if there are only few lenders with interest
            // but more suppliers not earning interest.
            temp_ = ((exchangePricesAndConfig_ & X16) * // borrow rate
                temp_ * // ratioSupplyYield
                (FOUR_DECIMALS - ((exchangePricesAndConfig_ >> LiquiditySlotsLink.BITS_EXCHANGE_PRICES_FEE) & X14))); // revenueFee
            // fee can not be > 100%. max possible = 65535 * ~1.64e8 * 1e4 =~1.074774e17.

            // 3. calculate increase in supply exchange price
            supplyExchangePrice_ += ((supplyExchangePrice_ * temp_ * secondsSinceLastUpdate_) /
                (SECONDS_PER_YEAR * FOUR_DECIMALS * FOUR_DECIMALS * FOUR_DECIMALS));
            // max possible nominator = max uint 64 * 1.074774e17 * max uint32 = ~8.52e45. Denominator can not be 0.
        }
    }

    ///////////////////////////////////////////////////////////////////////////
    //////////                     CALC REVENUE                       /////////
    ///////////////////////////////////////////////////////////////////////////

    /// @dev gets the `revenueAmount_` for a token given its' totalAmounts and exchangePricesAndConfig from storage
    /// and the current balance of the Fluid liquidity contract for the token.
    /// @param totalAmounts_ total amounts packed uint256 read from storage
    /// @param exchangePricesAndConfig_ exchange prices and config packed uint256 read from storage
    /// @param liquidityTokenBalance_   current balance of Liquidity contract (IERC20(token_).balanceOf(address(this)))
    /// @return revenueAmount_ collectable revenue amount
    function calcRevenue(
        uint256 totalAmounts_,
        uint256 exchangePricesAndConfig_,
        uint256 liquidityTokenBalance_
    ) internal view returns (uint256 revenueAmount_) {
        // @dev no need to super-optimize this method as it is only used by admin

        // calculate the new exchange prices based on earned interest
        (uint256 supplyExchangePrice_, uint256 borrowExchangePrice_) = calcExchangePrices(exchangePricesAndConfig_);

        // total supply = interest free + with interest converted from raw
        uint256 totalSupply_ = getTotalSupply(totalAmounts_, supplyExchangePrice_);

        if (totalSupply_ > 0) {
            // available revenue: balanceOf(token) + totalBorrowings - totalLendings.
            revenueAmount_ = liquidityTokenBalance_ + getTotalBorrow(totalAmounts_, borrowExchangePrice_);
            // ensure there is no possible case because of rounding etc. where this would revert,
            // explicitly check if >
            revenueAmount_ = revenueAmount_ > totalSupply_ ? revenueAmount_ - totalSupply_ : 0;
            // Note: if utilization > 100% (totalSupply < totalBorrow), then all the amount above 100% utilization
            // can only be revenue.
        } else {
            // if supply is 0, then rest of balance can be withdrawn as revenue so that no amounts get stuck
            revenueAmount_ = liquidityTokenBalance_;
        }
    }

    ///////////////////////////////////////////////////////////////////////////
    //////////                      CALC LIMITS                       /////////
    ///////////////////////////////////////////////////////////////////////////

    /// @dev calculates withdrawal limit before an operate execution:
    /// amount of user supply that must stay supplied (not amount that can be withdrawn).
    /// i.e. if user has supplied 100m and can withdraw 5M, this method returns the 95M, not the withdrawable amount 5M
    /// @param userSupplyData_ user supply data packed uint256 from storage
    /// @param userSupply_ current user supply amount already extracted from `userSupplyData_` and converted from BigMath
    /// @return currentWithdrawalLimit_ current withdrawal limit updated for expansion since last interaction.
    ///         returned value is in raw for with interest mode, normal amount for interest free mode!
    function calcWithdrawalLimitBeforeOperate(
        uint256 userSupplyData_,
        uint256 userSupply_
    ) internal view returns (uint256 currentWithdrawalLimit_) {
        // @dev must support handling the case where timestamp is 0 (config is set but no interactions yet).
        // first tx where timestamp is 0 will enter `if (lastWithdrawalLimit_ == 0)` because lastWithdrawalLimit_ is not set yet.
        // returning max withdrawal allowed, which is not exactly right but doesn't matter because the first interaction must be
        // a deposit anyway. Important is that it would not revert.

        // Note the first time a deposit brings the user supply amount to above the base withdrawal limit, the active limit
        // is the fully expanded limit immediately.

        // extract last set withdrawal limit
        uint256 lastWithdrawalLimit_ = (userSupplyData_ >>
            LiquiditySlotsLink.BITS_USER_SUPPLY_PREVIOUS_WITHDRAWAL_LIMIT) & X64;
        lastWithdrawalLimit_ =
            (lastWithdrawalLimit_ >> DEFAULT_EXPONENT_SIZE) <<
            (lastWithdrawalLimit_ & DEFAULT_EXPONENT_MASK);
        if (lastWithdrawalLimit_ == 0) {
            // withdrawal limit is not activated. Max withdrawal allowed
            return 0;
        }

        uint256 maxWithdrawableLimit_;
        uint256 temp_;
        unchecked {
            // extract max withdrawable percent of user supply and
            // calculate maximum withdrawable amount expandPercentage of user supply at full expansion duration elapsed
            // e.g.: if 10% expandPercentage, meaning 10% is withdrawable after full expandDuration has elapsed.

            // userSupply_ needs to be at least 1e73 to overflow max limit of ~1e77 in uint256 (no token in existence where this is possible).
            maxWithdrawableLimit_ =
                (((userSupplyData_ >> LiquiditySlotsLink.BITS_USER_SUPPLY_EXPAND_PERCENT) & X14) * userSupply_) /
                FOUR_DECIMALS;

            // time elapsed since last withdrawal limit was set (in seconds)
            // @dev last process timestamp is guaranteed to exist for withdrawal, as a supply must have happened before.
            // last timestamp can not be > current timestamp
            temp_ =
                block.timestamp -
                ((userSupplyData_ >> LiquiditySlotsLink.BITS_USER_SUPPLY_LAST_UPDATE_TIMESTAMP) & X33);
        }
        // calculate withdrawable amount of expandPercent that is elapsed of expandDuration.
        // e.g. if 60% of expandDuration has elapsed, then user should be able to withdraw 6% of user supply, down to 94%.
        // Note: no explicit check for this needed, it is covered by setting minWithdrawalLimit_ if needed.
        temp_ =
            (maxWithdrawableLimit_ * temp_) /
            // extract expand duration: After this, decrement won't happen (user can withdraw 100% of withdraw limit)
            ((userSupplyData_ >> LiquiditySlotsLink.BITS_USER_SUPPLY_EXPAND_DURATION) & X24); // expand duration can never be 0
        // calculate expanded withdrawal limit: last withdrawal limit - withdrawable amount.
        // Note: withdrawable amount here can grow bigger than userSupply if timeElapsed is a lot bigger than expandDuration,
        // which would cause the subtraction `lastWithdrawalLimit_ - withdrawableAmount_` to revert. In that case, set 0
        // which will cause minimum (fully expanded) withdrawal limit to be set in lines below.
        unchecked {
            // underflow explicitly checked & handled
            currentWithdrawalLimit_ = lastWithdrawalLimit_ > temp_ ? lastWithdrawalLimit_ - temp_ : 0;
            // calculate minimum withdrawal limit: minimum amount of user supply that must stay supplied at full expansion.
            // subtraction can not underflow as maxWithdrawableLimit_ is a percentage amount (<=100%) of userSupply_
            temp_ = userSupply_ - maxWithdrawableLimit_;
        }
        // if withdrawal limit is decreased below minimum then set minimum
        // (e.g. when more than expandDuration time has elapsed)
        if (temp_ > currentWithdrawalLimit_) {
            currentWithdrawalLimit_ = temp_;
        }
    }

    /// @dev calculates withdrawal limit after an operate execution:
    /// amount of user supply that must stay supplied (not amount that can be withdrawn).
    /// i.e. if user has supplied 100m and can withdraw 5M, this method returns the 95M, not the withdrawable amount 5M
    /// @param userSupplyData_ user supply data packed uint256 from storage
    /// @param userSupply_ current user supply amount already extracted from `userSupplyData_` and added / subtracted with the executed operate amount
    /// @param newWithdrawalLimit_ current withdrawal limit updated for expansion since last interaction, result from `calcWithdrawalLimitBeforeOperate`
    /// @return withdrawalLimit_ updated withdrawal limit that should be written to storage. returned value is in
    ///                          raw for with interest mode, normal amount for interest free mode!
    function calcWithdrawalLimitAfterOperate(
        uint256 userSupplyData_,
        uint256 userSupply_,
        uint256 newWithdrawalLimit_
    ) internal pure returns (uint256) {
        // temp_ => base withdrawal limit. below this, maximum withdrawals are allowed
        uint256 temp_ = (userSupplyData_ >> LiquiditySlotsLink.BITS_USER_SUPPLY_BASE_WITHDRAWAL_LIMIT) & X18;
        temp_ = (temp_ >> DEFAULT_EXPONENT_SIZE) << (temp_ & DEFAULT_EXPONENT_MASK);

        // if user supply is below base limit then max withdrawals are allowed
        if (userSupply_ < temp_) {
            return 0;
        }
        // temp_ => withdrawal limit expandPercent (is in 1e2 decimals)
        temp_ = (userSupplyData_ >> LiquiditySlotsLink.BITS_USER_SUPPLY_EXPAND_PERCENT) & X14;
        unchecked {
            // temp_ => minimum withdrawal limit: userSupply - max withdrawable limit (userSupply * expandPercent))
            // userSupply_ needs to be at least 1e73 to overflow max limit of ~1e77 in uint256 (no token in existence where this is possible).
            // subtraction can not underflow as maxWithdrawableLimit_ is a percentage amount (<=100%) of userSupply_
            temp_ = userSupply_ - ((userSupply_ * temp_) / FOUR_DECIMALS);
        }
        // if new (before operation) withdrawal limit is less than minimum limit then set minimum limit.
        // e.g. can happen on new deposits. withdrawal limit is instantly fully expanded in a scenario where
        // increased deposit amount outpaces withrawals.
        if (temp_ > newWithdrawalLimit_) {
            return temp_;
        }
        return newWithdrawalLimit_;
    }

    /// @dev calculates borrow limit before an operate execution:
    /// total amount user borrow can reach (not borrowable amount in current operation).
    /// i.e. if user has borrowed 50M and can still borrow 5M, this method returns the total 55M, not the borrowable amount 5M
    /// @param userBorrowData_ user borrow data packed uint256 from storage
    /// @param userBorrow_ current user borrow amount already extracted from `userBorrowData_`
    /// @return currentBorrowLimit_ current borrow limit updated for expansion since last interaction. returned value is in
    ///                             raw for with interest mode, normal amount for interest free mode!
    function calcBorrowLimitBeforeOperate(
        uint256 userBorrowData_,
        uint256 userBorrow_
    ) internal view returns (uint256 currentBorrowLimit_) {
        // @dev must support handling the case where timestamp is 0 (config is set but no interactions yet) -> base limit.
        // first tx where timestamp is 0 will end up with maxExpansionLimit_ = 0 because userBorrow = 0, so maxExpandedBorrowLimit_ = 0,
        // so currentBorrowLimit_ = 0, so it will enter currentBorrowLimit_ < temp_ when checking against base limit as expected.

        // temp_ = extract borrow expand percent (is in 1e2 decimals)
        uint256 temp_ = (userBorrowData_ >> LiquiditySlotsLink.BITS_USER_BORROW_EXPAND_PERCENT) & X14;

        uint256 maxExpansionLimit_;
        uint256 maxExpandedBorrowLimit_;
        unchecked {
            // calculate max expansion limit: Max amount limit can expand to since last interaction
            // userBorrow_ needs to be at least 1e73 to overflow max limit of ~1e77 in uint256 (no token in existence where this is possible).
            maxExpansionLimit_ = ((userBorrow_ * temp_) / FOUR_DECIMALS);

            // calculate max borrow limit: Max point limit can increase to since last interaction
            maxExpandedBorrowLimit_ = userBorrow_ + maxExpansionLimit_;
        }

        // time elapsed since last borrow limit was set (in seconds)
        unchecked {
            // temp_ = timeElapsed_ (last timestamp can not be > current timestamp)
            temp_ =
                block.timestamp -
                ((userBorrowData_ >> LiquiditySlotsLink.BITS_USER_BORROW_LAST_UPDATE_TIMESTAMP) & X33); // extract last update timestamp
        }

        // currentBorrowLimit_ = expandedBorrowableAmount + extract last set borrow limit
        currentBorrowLimit_ =
            // calculate borrow limit expansion since last interaction for `expandPercent` that is elapsed of `expandDuration`.
            // divisor is extract expand duration (after this, full expansion to expandPercentage happened).
            ((maxExpansionLimit_ * temp_) /
                ((userBorrowData_ >> LiquiditySlotsLink.BITS_USER_BORROW_EXPAND_DURATION) & X24)) + // expand duration can never be 0
            //  extract last set borrow limit
            BigMathMinified.fromBigNumber(
                (userBorrowData_ >> LiquiditySlotsLink.BITS_USER_BORROW_PREVIOUS_BORROW_LIMIT) & X64,
                DEFAULT_EXPONENT_SIZE,
                DEFAULT_EXPONENT_MASK
            );

        // if timeElapsed is bigger than expandDuration, new borrow limit would be > max expansion,
        // so set to `maxExpandedBorrowLimit_` in that case.
        // also covers the case where last process timestamp = 0 (timeElapsed would simply be very big)
        if (currentBorrowLimit_ > maxExpandedBorrowLimit_) {
            currentBorrowLimit_ = maxExpandedBorrowLimit_;
        }

        // temp_ = extract base borrow limit, if current limit is below this, then set base limit as current limit
        temp_ = (userBorrowData_ >> LiquiditySlotsLink.BITS_USER_BORROW_BASE_BORROW_LIMIT) & X18;
        temp_ = (temp_ >> DEFAULT_EXPONENT_SIZE) << (temp_ & DEFAULT_EXPONENT_MASK);
        if (currentBorrowLimit_ < temp_) {
            return temp_;
        }

        // temp_ = extract hard max borrow limit. Above this user can never borrow (not expandable above)
        temp_ = (userBorrowData_ >> LiquiditySlotsLink.BITS_USER_BORROW_MAX_BORROW_LIMIT) & X18;
        temp_ = (temp_ >> DEFAULT_EXPONENT_SIZE) << (temp_ & DEFAULT_EXPONENT_MASK);
        if (currentBorrowLimit_ > temp_) {
            return temp_;
        }
    }

    /// @dev calculates borrow limit after an operate execution:
    /// total amount user borrow can reach (not borrowable amount in current operation).
    /// i.e. if user has borrowed 50M and can still borrow 5M, this method returns the total 55M, not the borrowable amount 5M
    /// @param userBorrowData_ user borrow data packed uint256 from storage
    /// @param userBorrow_ current user borrow amount already extracted from `userBorrowData_` and added / subtracted with the executed operate amount
    /// @param newBorrowLimit_ current borrow limit updated for expansion since last interaction, result from `calcBorrowLimitBeforeOperate`
    /// @return borrowLimit_ updated borrow limit that should be written to storage.
    ///                      returned value is in raw for with interest mode, normal amount for interest free mode!
    function calcBorrowLimitAfterOperate(
        uint256 userBorrowData_,
        uint256 userBorrow_,
        uint256 newBorrowLimit_
    ) internal pure returns (uint256 borrowLimit_) {
        // temp_ = extract borrow expand percent
        uint256 temp_ = (userBorrowData_ >> LiquiditySlotsLink.BITS_USER_BORROW_EXPAND_PERCENT) & X14; // (is in 1e2 decimals)

        unchecked {
            // borrowLimit_ = calculate maximum borrow limit at full expansion.
            // userBorrow_ needs to be at least 1e73 to overflow max limit of ~1e77 in uint256 (no token in existence where this is possible).
            borrowLimit_ = userBorrow_ + ((userBorrow_ * temp_) / FOUR_DECIMALS);
        }

        // temp_ = extract base borrow limit
        temp_ = (userBorrowData_ >> LiquiditySlotsLink.BITS_USER_BORROW_BASE_BORROW_LIMIT) & X18;
        temp_ = (temp_ >> DEFAULT_EXPONENT_SIZE) << (temp_ & DEFAULT_EXPONENT_MASK);

        if (borrowLimit_ < temp_) {
            // below base limit, borrow limit is always base limit
            return temp_;
        }
        // temp_ = extract hard max borrow limit. Above this user can never borrow (not expandable above)
        temp_ = (userBorrowData_ >> LiquiditySlotsLink.BITS_USER_BORROW_MAX_BORROW_LIMIT) & X18;
        temp_ = (temp_ >> DEFAULT_EXPONENT_SIZE) << (temp_ & DEFAULT_EXPONENT_MASK);

        // make sure fully expanded borrow limit is not above hard max borrow limit
        if (borrowLimit_ > temp_) {
            borrowLimit_ = temp_;
        }
        // if new borrow limit (from before operate) is > max borrow limit, set max borrow limit.
        // (e.g. on a repay shrinking instantly to fully expanded borrow limit from new borrow amount. shrinking is instant)
        if (newBorrowLimit_ > borrowLimit_) {
            return borrowLimit_;
        }
        return newBorrowLimit_;
    }

    ///////////////////////////////////////////////////////////////////////////
    //////////                      CALC RATES                        /////////
    ///////////////////////////////////////////////////////////////////////////

    /// @dev Calculates new borrow rate from utilization for a token
    /// @param rateData_ rate data packed uint256 from storage for the token
    /// @param utilization_ totalBorrow / totalSupply. 1e4 = 100% utilization
    /// @return rate_ rate for that particular token in 1e2 precision (e.g. 5% rate = 500)
    function calcBorrowRateFromUtilization(uint256 rateData_, uint256 utilization_) internal returns (uint256 rate_) {
        // extract rate version: 4 bits (0xF) starting from bit 0
        uint256 rateVersion_ = (rateData_ & 0xF);

        if (rateVersion_ == 1) {
            rate_ = calcRateV1(rateData_, utilization_);
        } else if (rateVersion_ == 2) {
            rate_ = calcRateV2(rateData_, utilization_);
        } else {
            revert FluidLiquidityCalcsError(LibsErrorTypes.LiquidityCalcs__UnsupportedRateVersion);
        }

        if (rate_ > X16) {
            // hard cap for borrow rate at maximum value 16 bits (65535) to make sure it does not overflow storage space.
            // this is unlikely to ever happen if configs stay within expected levels.
            rate_ = X16;
            // emit event to more easily become aware
            emit BorrowRateMaxCap();
        }
    }

    /// @dev calculates the borrow rate based on utilization for rate data version 1 (with one kink) in 1e2 precision
    /// @param rateData_ rate data packed uint256 from storage for the token
    /// @param utilization_  in 1e2 (100% = 1e4)
    /// @return rate_ rate in 1e2 precision
    function calcRateV1(uint256 rateData_, uint256 utilization_) internal pure returns (uint256 rate_) {
        /// For rate v1 (one kink) ------------------------------------------------------
        /// Next 16  bits =>  4 - 19 => Rate at utilization 0% (in 1e2: 100% = 10_000; 1% = 100 -> max value 65535)
        /// Next 16  bits =>  20- 35 => Utilization at kink1 (in 1e2: 100% = 10_000; 1% = 100 -> max value 65535)
        /// Next 16  bits =>  36- 51 => Rate at utilization kink1 (in 1e2: 100% = 10_000; 1% = 100 -> max value 65535)
        /// Next 16  bits =>  52- 67 => Rate at utilization 100% (in 1e2: 100% = 10_000; 1% = 100 -> max value 65535)
        /// Last 188 bits =>  68-255 => blank, might come in use in future

        // y = mx + c.
        // y is borrow rate
        // x is utilization
        // m = slope (m can also be negative for declining rates)
        // c is constant (c can be negative)

        uint256 y1_;
        uint256 y2_;
        uint256 x1_;
        uint256 x2_;

        // extract kink1: 16 bits (0xFFFF) starting from bit 20
        // kink is in 1e2, same as utilization, so no conversion needed for direct comparison of the two
        uint256 kink1_ = (rateData_ >> LiquiditySlotsLink.BITS_RATE_DATA_V1_UTILIZATION_AT_KINK) & X16;
        if (utilization_ < kink1_) {
            // if utilization is less than kink
            y1_ = (rateData_ >> LiquiditySlotsLink.BITS_RATE_DATA_V1_RATE_AT_UTILIZATION_ZERO) & X16;
            y2_ = (rateData_ >> LiquiditySlotsLink.BITS_RATE_DATA_V1_RATE_AT_UTILIZATION_KINK) & X16;
            x1_ = 0; // 0%
            x2_ = kink1_;
        } else {
            // else utilization is greater than kink
            y1_ = (rateData_ >> LiquiditySlotsLink.BITS_RATE_DATA_V1_RATE_AT_UTILIZATION_KINK) & X16;
            y2_ = (rateData_ >> LiquiditySlotsLink.BITS_RATE_DATA_V1_RATE_AT_UTILIZATION_MAX) & X16;
            x1_ = kink1_;
            x2_ = FOUR_DECIMALS; // 100%
        }

        int256 constant_;
        int256 slope_;
        unchecked {
            // calculating slope with twelve decimal precision. m = (y2 - y1) / (x2 - x1).
            // utilization of x2 can not be <= utilization of x1 (so no underflow or 0 divisor)
            // y is in 1e2 so can not overflow when multiplied with TWELVE_DECIMALS
            slope_ = ((int256(y2_) - int256(y1_)) * int256(TWELVE_DECIMALS)) / int256((x2_ - x1_));

            // calculating constant at 12 decimal precision. slope is already in 12 decimal hence only multiple with y1. c = y - mx.
            // maximum y1_ value is 65535. 65535 * 1e12 can not overflow int256
            // maximum slope is 65535 - 0 * TWELVE_DECIMALS / 1 = 65535 * 1e12;
            // maximum x1_ is 100% (9_999 actually) => slope_ * x1_ can not overflow int256
            // subtraction most extreme case would be  0 - max value slope_ * x1_ => can not underflow int256
            constant_ = int256(y1_ * TWELVE_DECIMALS) - (slope_ * int256(x1_));

            // calculating new borrow rate
            // - slope_ max value is 65535 * 1e12,
            // - utilization max value is let's say 500% (extreme case where borrow rate increases borrow amount without new supply)
            // - constant max value is 65535 * 1e12
            // so max values are 65535 * 1e12 * 50_000 + 65535 * 1e12 -> 3.2768*10^21, which easily fits int256
            // divisor TWELVE_DECIMALS can not be 0
            slope_ = (slope_ * int256(utilization_)) + constant_; // reusing `slope_` as variable for gas savings
            if (slope_ < 0) {
                revert FluidLiquidityCalcsError(LibsErrorTypes.LiquidityCalcs__BorrowRateNegative);
            }
            rate_ = uint256(slope_) / TWELVE_DECIMALS;
        }
    }

    /// @dev calculates the borrow rate based on utilization for rate data version 2 (with two kinks) in 1e4 precision
    /// @param rateData_ rate data packed uint256 from storage for the token
    /// @param utilization_  in 1e2 (100% = 1e4)
    /// @return rate_ rate in 1e4 precision
    function calcRateV2(uint256 rateData_, uint256 utilization_) internal pure returns (uint256 rate_) {
        /// For rate v2 (two kinks) -----------------------------------------------------
        /// Next 16  bits =>  4 - 19 => Rate at utilization 0% (in 1e2: 100% = 10_000; 1% = 100 -> max value 65535)
        /// Next 16  bits =>  20- 35 => Utilization at kink1 (in 1e2: 100% = 10_000; 1% = 100 -> max value 65535)
        /// Next 16  bits =>  36- 51 => Rate at utilization kink1 (in 1e2: 100% = 10_000; 1% = 100 -> max value 65535)
        /// Next 16  bits =>  52- 67 => Utilization at kink2 (in 1e2: 100% = 10_000; 1% = 100 -> max value 65535)
        /// Next 16  bits =>  68- 83 => Rate at utilization kink2 (in 1e2: 100% = 10_000; 1% = 100 -> max value 65535)
        /// Next 16  bits =>  84- 99 => Rate at utilization 100% (in 1e2: 100% = 10_000; 1% = 100 -> max value 65535)
        /// Last 156 bits => 100-255 => blank, might come in use in future

        // y = mx + c.
        // y is borrow rate
        // x is utilization
        // m = slope (m can also be negative for declining rates)
        // c is constant (c can be negative)

        uint256 y1_;
        uint256 y2_;
        uint256 x1_;
        uint256 x2_;

        // extract kink1: 16 bits (0xFFFF) starting from bit 20
        // kink is in 1e2, same as utilization, so no conversion needed for direct comparison of the two
        uint256 kink1_ = (rateData_ >> LiquiditySlotsLink.BITS_RATE_DATA_V2_UTILIZATION_AT_KINK1) & X16;
        if (utilization_ < kink1_) {
            // if utilization is less than kink1
            y1_ = (rateData_ >> LiquiditySlotsLink.BITS_RATE_DATA_V2_RATE_AT_UTILIZATION_ZERO) & X16;
            y2_ = (rateData_ >> LiquiditySlotsLink.BITS_RATE_DATA_V2_RATE_AT_UTILIZATION_KINK1) & X16;
            x1_ = 0; // 0%
            x2_ = kink1_;
        } else {
            // extract kink2: 16 bits (0xFFFF) starting from bit 52
            uint256 kink2_ = (rateData_ >> LiquiditySlotsLink.BITS_RATE_DATA_V2_UTILIZATION_AT_KINK2) & X16;
            if (utilization_ < kink2_) {
                // if utilization is less than kink2
                y1_ = (rateData_ >> LiquiditySlotsLink.BITS_RATE_DATA_V2_RATE_AT_UTILIZATION_KINK1) & X16;
                y2_ = (rateData_ >> LiquiditySlotsLink.BITS_RATE_DATA_V2_RATE_AT_UTILIZATION_KINK2) & X16;
                x1_ = kink1_;
                x2_ = kink2_;
            } else {
                // else utilization is greater than kink2
                y1_ = (rateData_ >> LiquiditySlotsLink.BITS_RATE_DATA_V2_RATE_AT_UTILIZATION_KINK2) & X16;
                y2_ = (rateData_ >> LiquiditySlotsLink.BITS_RATE_DATA_V2_RATE_AT_UTILIZATION_MAX) & X16;
                x1_ = kink2_;
                x2_ = FOUR_DECIMALS;
            }
        }

        int256 constant_;
        int256 slope_;
        unchecked {
            // calculating slope with twelve decimal precision. m = (y2 - y1) / (x2 - x1).
            // utilization of x2 can not be <= utilization of x1 (so no underflow or 0 divisor)
            // y is in 1e2 so can not overflow when multiplied with TWELVE_DECIMALS
            slope_ = ((int256(y2_) - int256(y1_)) * int256(TWELVE_DECIMALS)) / int256((x2_ - x1_));

            // calculating constant at 12 decimal precision. slope is already in 12 decimal hence only multiple with y1. c = y - mx.
            // maximum y1_ value is 65535. 65535 * 1e12 can not overflow int256
            // maximum slope is 65535 - 0 * TWELVE_DECIMALS / 1 = 65535 * 1e12;
            // maximum x1_ is 100% (9_999 actually) => slope_ * x1_ can not overflow int256
            // subtraction most extreme case would be  0 - max value slope_ * x1_ => can not underflow int256
            constant_ = int256(y1_ * TWELVE_DECIMALS) - (slope_ * int256(x1_));

            // calculating new borrow rate
            // - slope_ max value is 65535 * 1e12,
            // - utilization max value is let's say 500% (extreme case where borrow rate increases borrow amount without new supply)
            // - constant max value is 65535 * 1e12
            // so max values are 65535 * 1e12 * 50_000 + 65535 * 1e12 -> 3.2768*10^21, which easily fits int256
            // divisor TWELVE_DECIMALS can not be 0
            slope_ = (slope_ * int256(utilization_)) + constant_; // reusing `slope_` as variable for gas savings
            if (slope_ < 0) {
                revert FluidLiquidityCalcsError(LibsErrorTypes.LiquidityCalcs__BorrowRateNegative);
            }
            rate_ = uint256(slope_) / TWELVE_DECIMALS;
        }
    }

    /// @dev reads the total supply out of Liquidity packed storage `totalAmounts_` for `supplyExchangePrice_`
    function getTotalSupply(
        uint256 totalAmounts_,
        uint256 supplyExchangePrice_
    ) internal pure returns (uint256 totalSupply_) {
        // totalSupply_ => supplyInterestFree
        totalSupply_ = (totalAmounts_ >> LiquiditySlotsLink.BITS_TOTAL_AMOUNTS_SUPPLY_INTEREST_FREE) & X64;
        totalSupply_ = (totalSupply_ >> DEFAULT_EXPONENT_SIZE) << (totalSupply_ & DEFAULT_EXPONENT_MASK);

        uint256 totalSupplyRaw_ = totalAmounts_ & X64; // no shifting as supplyRaw is first 64 bits
        totalSupplyRaw_ = (totalSupplyRaw_ >> DEFAULT_EXPONENT_SIZE) << (totalSupplyRaw_ & DEFAULT_EXPONENT_MASK);

        // totalSupply = supplyInterestFree + supplyRawInterest normalized from raw
        totalSupply_ += ((totalSupplyRaw_ * supplyExchangePrice_) / EXCHANGE_PRICES_PRECISION);
    }

    /// @dev reads the total borrow out of Liquidity packed storage `totalAmounts_` for `borrowExchangePrice_`
    function getTotalBorrow(
        uint256 totalAmounts_,
        uint256 borrowExchangePrice_
    ) internal pure returns (uint256 totalBorrow_) {
        // totalBorrow_ => borrowInterestFree
        // no & mask needed for borrow interest free as it occupies the last bits in the storage slot
        totalBorrow_ = (totalAmounts_ >> LiquiditySlotsLink.BITS_TOTAL_AMOUNTS_BORROW_INTEREST_FREE);
        totalBorrow_ = (totalBorrow_ >> DEFAULT_EXPONENT_SIZE) << (totalBorrow_ & DEFAULT_EXPONENT_MASK);

        uint256 totalBorrowRaw_ = (totalAmounts_ >> LiquiditySlotsLink.BITS_TOTAL_AMOUNTS_BORROW_WITH_INTEREST) & X64;
        totalBorrowRaw_ = (totalBorrowRaw_ >> DEFAULT_EXPONENT_SIZE) << (totalBorrowRaw_ & DEFAULT_EXPONENT_MASK);

        // totalBorrow = borrowInterestFree + borrowRawInterest normalized from raw
        totalBorrow_ += ((totalBorrowRaw_ * borrowExchangePrice_) / EXCHANGE_PRICES_PRECISION);
    }
}

// contracts/protocols/dexV2/base/other/events.sol

/***********************************|
|          Admin Module Events      | 
|__________________________________*/

/// @notice emitted when an auth is updated
event LogUpdateAuth(address indexed auth, bool indexed isAuth);

/// @notice emitted when the implementation is upgraded
event LogUpgraded(address indexed implementation);

/// @notice emitted when a dex type to admin implementation mapping is updated
event LogUpdateDexTypeToAdminImplementation(
    uint256 indexed dexType,
    uint256 indexed adminImplementationId,
    address indexed adminImplementation
);

/// @notice emitted when tokens are added or removed by admin
event LogAddOrRemoveTokens(address indexed token, int256 amount);

/// @notice emitted when rebalance is called for a token
event LogRebalance(
    address indexed token,
    int256 supplyAmount,
    int256 borrowAmount
);

/***********************************|
|           Main Module Events      | 
|__________________________________*/

/// @notice emitted when operate is called on a dex implementation
event LogOperate(
    address user,
    uint256 dexType,
    uint256 implementationId
);

/// @notice emitted when operateAdmin is called
event LogOperateAdmin(
    address indexed user,
    uint256 indexed dexType,
    uint256 indexed implementationId
);

/// @notice emitted when settle is called
event LogSettle(
    address user,
    address token,
    int256 supplyAmount,
    int256 borrowAmount,
    int256 storeAmount,
    address to
);

// contracts/protocols/dexV2/base/other/errorTypes.sol

library ErrorTypes {
    /***********************************|
    |          Admin Module             | 
    |__________________________________*/

    /// @notice thrown when msg.sender is not auth or governance
    uint256 internal constant DexV2AdminModule__Unauthorized = 200001;

    /// @notice thrown when new implementation is not a contract
    uint256 internal constant DexV2AdminModule__NewImplementationNotAContract = 200002;

    /// @notice thrown when new implementation doesn't support proxiableUUID
    uint256 internal constant DexV2AdminModule__UnsupportedProxiableUUID = 200003;

    /// @notice thrown when new implementation is not UUPS compatible
    uint256 internal constant DexV2AdminModule__NotUUPSCompatible = 200004;

    /// @notice thrown when upgrade call to new implementation fails
    uint256 internal constant DexV2AdminModule__UpgradeCallFailed = 200005;

    /// @notice thrown when trying to set an implementation that is already set
    uint256 internal constant DexV2AdminModule__ImplementationAlreadySet = 200006;

    /// @notice thrown when implementation has different dex type than expected
    uint256 internal constant DexV2AdminModule__ImplementationDexTypeMismatch = 200007;

    /// @notice thrown when implementation has different liquidity address than expected
    uint256 internal constant DexV2AdminModule__ImplementationLiquidityMismatch = 200008;

    /// @notice thrown when msg.value is sent for non-native token operation
    uint256 internal constant DexV2AdminModule__MsgValueForNonNativeToken = 200009;

    /// @notice thrown when msg.value doesn't match the required amount
    uint256 internal constant DexV2AdminModule__MsgValueMismatch = 200010;

    /***********************************|
    |            Main Module            | 
    |__________________________________*/

    /// @notice thrown when invalid dex type or implementation ID is provided
    uint256 internal constant DexV2Main__InvalidDexTypeOrImplementationId = 201001;

    /// @notice thrown when all operate amounts (supply, borrow, store) are zero
    uint256 internal constant DexV2Main__OperateAmountsZero = 201002;

    /// @notice thrown when operate amount is out of int128 bounds
    uint256 internal constant DexV2Main__OperateAmountOutOfBounds = 201003;

    /// @notice thrown when msg.value is sent for non-native token operation
    uint256 internal constant DexV2Main__MsgValueForNonNativeToken = 201004;

    /// @notice thrown when msg.value doesn't match the required amount
    uint256 internal constant DexV2Main__MsgValueMismatch = 201005;

    /// @notice thrown when balance check after callback fails
    uint256 internal constant DexV2Main__BalanceCheckFailed = 201006;

    /// @notice thrown when admin implementation is not set
    uint256 internal constant DexV2Main__AdminImplementationNotSet = 201007;

    /// @notice thrown when liquidityCallback is not called by Liquidity contract
    uint256 internal constant DexV2Main__UnauthorizedLiquidityCallback = 201008;

    /// @notice thrown when dex identifier doesn't match expected value
    uint256 internal constant DexV2Main__InvalidDexIdentifier = 201009;

    /// @notice thrown when amount to send is less than required amount in callback
    uint256 internal constant DexV2Main__AmountToSendInsufficient = 201010;

    /// @notice thrown when native token tries to use callback instead of msg.value
    uint256 internal constant DexV2Main__NativeTokenRequiresMsgValue = 201011;

    /// @notice thrown when action identifier doesn't match any known action
    uint256 internal constant DexV2Main__InvalidActionIdentifier = 201012;

    /***********************************|
    |           Helpers Module          | 
    |__________________________________*/

    /// @notice thrown when operation is not active
    uint256 internal constant DexV2Helpers__OperationNotActive = 202001;

    /// @notice thrown when stored token amount becomes negative
    uint256 internal constant DexV2Helpers__StoredTokenAmountNegative = 202002;

    /// @notice thrown when msg.value doesn't match required amount for native token
    uint256 internal constant DexV2Helpers__MsgValueMismatch = 202003;

    /// @notice thrown when invalid parameters are provided
    uint256 internal constant DexV2Helpers__InvalidParams = 202004;
}

// contracts/protocols/dexV2/base/other/error.sol

error FluidDexV2Error(uint256 errorId_);

// contracts/protocols/dexV2/base/other/variables.sol

abstract contract ConstantVariables {
    /*//////////////////////////////////////////////////////////////
                          CONSTANTS
    //////////////////////////////////////////////////////////////*/

    /// @dev EIP-1967 implementation storage slot
    /// This is bytes32(uint256(keccak256('eip1967.proxy.implementation')) - 1)
    bytes32 internal constant IMPLEMENTATION_SLOT = 0x360894a13ba1a3210667c828492db98dca3e2076cc3735a920a3ca505d382bbc;

    /// bytes32(uint256(keccak256("FLUID_DEX_V2_BASE")) - 1)
    bytes32 internal constant BASE_SLOT = 0x7336ba09d90d0a79967e434a915d72dfb7e2f59fd8575a830210387fd4c1ab7c;

    /// This is the keccak-256 hash of "eip1967.proxy.admin" subtracted by 1
    /// The exact slot which stored the admin address in infinite proxy of liquidity contracts
    bytes32 internal constant LIQUIDITY_GOVERNANCE_SLOT = 0xb53127684a568b3173ae13b9f8a6016e243e63b6e8ee1178d6a717850b5d6103;

    address internal constant NATIVE_TOKEN = 0xEeeeeEeeeEeEeeEeEeEeeEEEeeeeEeeeeeeeEEeE;

    /// To skip transfers in liquidity layer if token in & out is same and liquidity layer is on the winning side
    bytes32 internal constant SKIP_TRANSFERS = keccak256(bytes("SKIP_TRANSFERS"));
    /// @dev if this bytes32 is set in the calldata, then token transfers are only done for net input - output.
    bytes32 internal constant NET_TRANSFERS = keccak256(bytes("NET_TRANSFERS"));

    // protocol identifier for dexV2
    bytes32 internal constant DEXV2_IDENTIFIER = keccak256(bytes("DEXV2"));
    // action identifier for settle
    bytes32 internal constant SETTLE_ACTION_IDENTIFIER = keccak256(bytes("SETTLE"));
    // action identifier for rebalance
    bytes32 internal constant REBALANCE_ACTION_IDENTIFIER = keccak256(bytes("REBALANCE"));

    uint256 internal constant D3_SWAP_MODULE_IMPLEMENTATION_ID = 1;
    address internal constant D3_SWAP_MODULE_IMPLEMENTATION = 0x3D7Ebc40AF7092E3F1C81F2e996cbA5Cae2090d7; // TODO: Update before deployment

    uint256 internal constant D3_USER_MODULE_IMPLEMENTATION_ID = 2;
    address internal constant D3_USER_MODULE_IMPLEMENTATION = 0xD16d567549A2a2a2005aEACf7fB193851603dd70; // TODO: Update before deployment

    uint256 internal constant D3_CONTROLLER_MODULE_IMPLEMENTATION_ID = 3;
    address internal constant D3_CONTROLLER_MODULE_IMPLEMENTATION = 0x96d3F6c20EEd2697647F543fE6C08bC2Fbf39758; // TODO: Update before deployment

    uint256 internal constant D4_SWAP_MODULE_IMPLEMENTATION_ID = 1;
    address internal constant D4_SWAP_MODULE_IMPLEMENTATION = 0xDB25A7b768311dE128BBDa7B8426c3f9C74f3240; // TODO: Update before deployment

    uint256 internal constant D4_USER_MODULE_IMPLEMENTATION_ID = 2;
    address internal constant D4_USER_MODULE_IMPLEMENTATION = 0x3381cD18e2Fb4dB236BF0525938AB6E43Db0440f; // TODO: Update before deployment

    uint256 internal constant D4_CONTROLLER_MODULE_IMPLEMENTATION_ID = 3;
    address internal constant D4_CONTROLLER_MODULE_IMPLEMENTATION = 0x756e0562323ADcDA4430d6cb456d9151f605290B; // TODO: Update before deployment 
}

abstract contract ImmutableVariables is ConstantVariables {
    /*//////////////////////////////////////////////////////////////
                          IMMUTABLES
    //////////////////////////////////////////////////////////////*/

    /// @dev Address of liquidity contract
    IFluidLiquidity internal immutable LIQUIDITY;
}

abstract contract Variables is ImmutableVariables {
    /*//////////////////////////////////////////////////////////////
                          STORAGE VARIABLES
    //////////////////////////////////////////////////////////////*/

    /// Governance can add/remove auths
    /// Governance is auth by default
    /// base slot => address => is auth
    mapping(bytes32 => mapping(address => uint256)) internal _isAuth;

    /// base slot => dex type => admin implementation id => admin implementation address
    mapping(bytes32 => mapping(uint256 => mapping(uint256 => address))) internal _dexTypeToAdminImplementation;

    /// base slot => user => token => stored token amount
    /// @dev this is so the users can skip token transfers by keeping their assets in the dex itself
    mapping(bytes32 => mapping(address => mapping(address => uint256))) internal _userStoredTokenAmount;

    /// base slot => token => total amount added by auth
    /// @dev auth seeds the dex with some tokens so liquidity interactions can be skipped for smaller amounts
    mapping(bytes32 => mapping(address => uint256)) internal _totalAuthAddedAmount;

    /// base slot => token => unaccounted borrow amount
    /// @dev this is so liquidity interactions can be skipped and the record for borrow side is maintained in this variable
    mapping(bytes32 => mapping(address => int256)) internal _unaccountedBorrowAmount;
}

// contracts/protocols/dexV2/base/other/commonImport.sol

abstract contract CommonImport is Variables {}

// contracts/protocols/dexV2/base/core/helpers.sol

abstract contract Helpers is CommonImport {
    /// @notice Modifier to ensure function is called only after operation has started
    /// @dev Reverts if operation is not active
    modifier _onlyAfterOperationStarted() {
        if (!OperationControl.isOperationActive()) {
            revert FluidDexV2Error(ErrorTypes.DexV2Helpers__OperationNotActive);
        }
        _;
    }

    /// @notice Modifier to ensure function enforces reentrancy lock
    /// @dev Reverts if reentrancy occurs
    modifier _reentrancyLock() {
        ReentrancyLock.lock();
        _;
        ReentrancyLock.unlock();
    }

    /// @dev            do any arbitrary call
    /// @param target_  Address to which the call needs to be delegated
    /// @param data_    Data to execute at the delegated address
    function _spell(address target_, bytes memory data_) internal returns (bytes memory response_) {
        assembly {
            let succeeded := delegatecall(gas(), target_, add(data_, 0x20), mload(data_), 0, 0)
            let size := returndatasize()

            response_ := mload(0x40)
            mstore(0x40, add(response_, and(add(add(size, 0x20), 0x1f), not(0x1f))))
            mstore(response_, size)
            returndatacopy(add(response_, 0x20), 0, size)

            if iszero(succeeded) {
                // throw if delegatecall failed
                returndatacopy(0x00, 0x00, size)
                revert(0x00, size)
            }
        }
    }

    function _getGovernanceAddr() internal view returns (address governance_) {
        governance_ = address(uint160(LIQUIDITY.readFromStorage(LIQUIDITY_GOVERNANCE_SLOT)));
    }
    
    function _updateSettledAmountsOnStorage(address token_, int256 supplyAmount_, int256 borrowAmount_, int256 storeAmount_) internal {
        if (supplyAmount_ != 0) PendingTransfers.addPendingSupply(msg.sender, token_, -supplyAmount_);
        if (borrowAmount_ != 0) PendingTransfers.addPendingBorrow(msg.sender, token_, -borrowAmount_);
        if (storeAmount_ != 0) {
            // update user stored token amount
            int256 storedTokenAmount_ = int256(_userStoredTokenAmount[BASE_SLOT][msg.sender][token_]) + storeAmount_;
            if (storedTokenAmount_ < 0) {
                revert FluidDexV2Error(ErrorTypes.DexV2Helpers__StoredTokenAmountNegative);
            }
            _userStoredTokenAmount[BASE_SLOT][msg.sender][token_] = uint256(storedTokenAmount_);
        }
    }

    function _callLiquidityLayer(address token_, int256 supplyAmount_, int256 borrowAmount_, address to_, bool isCallback_) internal returns (bool success_) {
        if (supplyAmount_ == borrowAmount_) {
            // Supply and Borrow are cancelling each other out, hence we can skip transfers
            if (msg.value > 0) SafeTransfer.safeTransferNative(msg.sender, msg.value);
            try LIQUIDITY.operate(
                token_,
                supplyAmount_,
                borrowAmount_,
                address(this),
                address(this),
                abi.encode(DEXV2_IDENTIFIER, SETTLE_ACTION_IDENTIFIER, SKIP_TRANSFERS, address(this))
            ) { success_ = true; } catch { success_ = false; }
        } else if (borrowAmount_ == 0) {
            // Only Supply or Withdraw
            if (supplyAmount_ > 0) { 
                // Supply
                unchecked {
                    if (token_ == NATIVE_TOKEN) {
                        if (msg.value > uint256(supplyAmount_)) SafeTransfer.safeTransferNative(msg.sender, msg.value - uint256(supplyAmount_));
                        else if (msg.value < uint256(supplyAmount_)) {
                            revert FluidDexV2Error(ErrorTypes.DexV2Helpers__MsgValueMismatch);
                        }
                        try LIQUIDITY.operate{value: uint256(supplyAmount_)}(
                            token_,
                            supplyAmount_,
                            0,
                            address(0),
                            address(0),
                            abi.encode(DEXV2_IDENTIFIER, SETTLE_ACTION_IDENTIFIER)
                        ) { success_ = true; } catch { success_ = false; }
                    } else {
                        try LIQUIDITY.operate(
                            token_, 
                            supplyAmount_, 
                            0, 
                            address(0), 
                            address(0), 
                            abi.encode(DEXV2_IDENTIFIER, SETTLE_ACTION_IDENTIFIER, uint256(supplyAmount_), isCallback_, msg.sender)
                        ) { success_ = true; } catch { success_ = false; }
                    }
                }
            } else {
                // Withdraw
                if (msg.value > 0) SafeTransfer.safeTransferNative(msg.sender, msg.value);
                try LIQUIDITY.operate(
                    token_, 
                    supplyAmount_, 
                    0, 
                    to_, 
                    address(0), 
                    abi.encode(DEXV2_IDENTIFIER, SETTLE_ACTION_IDENTIFIER)
                ) { success_ = true; } catch { success_ = false; }
            }
        } else if (supplyAmount_ == 0) {
            // Only Borrow or Payback
            if (borrowAmount_ > 0) {
                // Borrow
                if (msg.value > 0) SafeTransfer.safeTransferNative(msg.sender, msg.value);
                try LIQUIDITY.operate(
                    token_, 
                    0, 
                    borrowAmount_, 
                    address(0), 
                    to_, 
                    abi.encode(DEXV2_IDENTIFIER, SETTLE_ACTION_IDENTIFIER)
                ) { success_ = true; } catch { success_ = false; }
            } else {
                // Payback
                unchecked {
                    if (token_ == NATIVE_TOKEN) {
                        if (msg.value > uint256(-borrowAmount_)) SafeTransfer.safeTransferNative(msg.sender, msg.value - uint256(-borrowAmount_));
                        else if (msg.value < uint256(-borrowAmount_)) {
                            revert FluidDexV2Error(ErrorTypes.DexV2Helpers__MsgValueMismatch);
                        }
                        try LIQUIDITY.operate{value: uint256(-borrowAmount_)}(
                            token_, 
                            0, 
                            borrowAmount_, 
                            address(0), 
                            address(0), 
                            abi.encode(DEXV2_IDENTIFIER, SETTLE_ACTION_IDENTIFIER)
                        ) { success_ = true; } catch { success_ = false; }
                    } else {
                        try LIQUIDITY.operate(
                            token_, 
                            0, 
                            borrowAmount_, 
                            address(0),
                            address(0), 
                            abi.encode(DEXV2_IDENTIFIER, SETTLE_ACTION_IDENTIFIER, uint256(-borrowAmount_), isCallback_, msg.sender)
                        ) { success_ = true; } catch { success_ = false; }
                    }
                }
            }
        } else if (supplyAmount_ > 0 && borrowAmount_ < 0) {
            // User is only paying (supply and payback)
            uint256 totalAmountIn_ = uint256(supplyAmount_ - borrowAmount_);
            if (token_ == NATIVE_TOKEN) {
                unchecked {
                    if (msg.value > totalAmountIn_) SafeTransfer.safeTransferNative(msg.sender, msg.value - totalAmountIn_);
                    else if (msg.value < totalAmountIn_) {
                        revert FluidDexV2Error(ErrorTypes.DexV2Helpers__MsgValueMismatch);
                    }
                }
                try LIQUIDITY.operate{value: totalAmountIn_}(
                    token_, 
                    supplyAmount_, 
                    borrowAmount_, 
                    address(0), 
                    address(0), 
                    abi.encode(DEXV2_IDENTIFIER, SETTLE_ACTION_IDENTIFIER)
                ) { success_ = true; } catch { success_ = false; }
            } else {
                // msg.value cannot be greater than zero because it would have already reverted earlier
                try LIQUIDITY.operate(
                    token_, 
                    supplyAmount_, 
                    borrowAmount_, 
                    address(0), 
                    address(0), 
                    abi.encode(DEXV2_IDENTIFIER, SETTLE_ACTION_IDENTIFIER, totalAmountIn_, isCallback_, msg.sender)
                ) { success_ = true; } catch { success_ = false; }
            }
        } else if (supplyAmount_ < 0 && borrowAmount_ > 0) {
            // User is only getting paid (withdraw and borrow)
            if (msg.value > 0) SafeTransfer.safeTransferNative(msg.sender, msg.value);
            try LIQUIDITY.operate(
                token_, 
                supplyAmount_, 
                borrowAmount_, 
                to_, 
                to_, 
                abi.encode(DEXV2_IDENTIFIER, SETTLE_ACTION_IDENTIFIER)
            ) { success_ = true; } catch { success_ = false; }
        } else {
            // NET TRANSFERS CASE: deposit & borrow or withdraw & payback (supplyAmount and borrowAmount are of the same sign in each case)
            if (supplyAmount_ > borrowAmount_) {
                // Net tokens in from user
                address withdrawTo_;
                address borrowTo_;
                if (supplyAmount_ < 0) {
                    withdrawTo_ = msg.sender; // using msg.sender instead of to_ here because it has to be equal to inFrom_ address passed, and inFrom_ is where callback will go so it has to msg.sender
                    borrowTo_ = address(0);
                } else {
                    withdrawTo_ = address(0);
                    borrowTo_ = msg.sender; // using msg.sender instead of to_ here because it has to be equal to inFrom_ address passed, and inFrom_ is where callback will go so it has to msg.sender
                }
                // can use unchecked here because both supplyAmount_ and borrowAmount_ have the same sign, so the absolute difference will be withing bounds of int256, and also we have already checked that supplyAmount_ > borrowAmount_
                uint256 netTokenInAmount_;
                unchecked {
                    netTokenInAmount_ = uint256(supplyAmount_ - borrowAmount_);
                }
                if (token_ == NATIVE_TOKEN) {
                    unchecked {
                        if (msg.value > netTokenInAmount_) SafeTransfer.safeTransferNative(msg.sender, msg.value - netTokenInAmount_);
                        else if (msg.value < netTokenInAmount_) {
                            revert FluidDexV2Error(ErrorTypes.DexV2Helpers__InvalidParams);
                        }
                    }
                    try LIQUIDITY.operate{value: netTokenInAmount_}(
                        token_,
                        supplyAmount_,
                        borrowAmount_,
                        withdrawTo_,
                        borrowTo_,
                        abi.encode(DEXV2_IDENTIFIER, SETTLE_ACTION_IDENTIFIER, NET_TRANSFERS, msg.sender)
                    ) { success_ = true; } catch { success_ = false; }
                } else {
                    // msg.value cannot be greater than zero because it would have already reverted earlier
                    try LIQUIDITY.operate(
                        token_,
                        supplyAmount_,
                        borrowAmount_,
                        withdrawTo_,
                        borrowTo_,
                        abi.encode(
                            DEXV2_IDENTIFIER,
                            SETTLE_ACTION_IDENTIFIER,
                            netTokenInAmount_,
                            isCallback_,
                            msg.sender,
                            NET_TRANSFERS,
                            msg.sender
                        )
                    ) { success_ = true; } catch { success_ = false; }
                }
            } else {
                // Net tokens out to user
                address withdrawTo_;
                address borrowTo_;
                if (supplyAmount_ < 0) {
                    withdrawTo_ = to_;
                } else {
                    borrowTo_ = to_;
                }

                if (token_ == NATIVE_TOKEN && msg.value > 0) {
                    SafeTransfer.safeTransferNative(msg.sender, msg.value);
                }
                try LIQUIDITY.operate(
                    token_,
                    supplyAmount_,
                    borrowAmount_,
                    withdrawTo_,
                    borrowTo_,
                    abi.encode(DEXV2_IDENTIFIER, SETTLE_ACTION_IDENTIFIER, NET_TRANSFERS, to_)
                ) { success_ = true; } catch { success_ = false; }
            }
        }
    }
}

// contracts/protocols/dexV2/base/core/adminModule.sol

/// @title DexV2AdminModule
/// @notice Admin module for DexV2 governance and configuration
/// @dev Handles auth management, UUPS upgrades, admin implementation routing, token management, and rebalancing
abstract contract DexV2AdminModule is Helpers {
    /// @notice Modifier to ensure function is called only by governance
    modifier onlyGovernance() {
        if (_getGovernanceAddr() != msg.sender) {
            revert FluidDexV2Error(ErrorTypes.DexV2AdminModule__Unauthorized);
        }
        _;
    }

    /// @notice Modifier to ensure function is called only by an auth
    modifier onlyAuths() {
        if (_isAuth[BASE_SLOT][msg.sender] == 0 && _getGovernanceAddr() != msg.sender) {
            revert FluidDexV2Error(ErrorTypes.DexV2AdminModule__Unauthorized);
        }
        _;
    }

    /// @notice Updates the authorization status for an address
    /// @dev Only callable by governance
    /// @param auth_ The address to update authorization for
    /// @param isAuth_ True to grant auth, false to revoke
    function updateAuth(address auth_, bool isAuth_) external onlyGovernance {
        _isAuth[BASE_SLOT][auth_] = isAuth_ ? 1 : 0;
        emit LogUpdateAuth(auth_, isAuth_);
    }

    /// @dev Internal function to upgrade implementation with UUPS safety checks
    function _authorizeAndUpgrade(address newImplementation_, bytes memory data_) private {
        // Verify new implementation is a contract
        uint256 size_;
        assembly {
            size_ := extcodesize(newImplementation_)
        }
        if (size_ == 0) {
            revert FluidDexV2Error(ErrorTypes.DexV2AdminModule__NewImplementationNotAContract);
        }

        // UUPS safety check: verify new implementation supports proxiableUUID
        try IERC1822Proxiable(newImplementation_).proxiableUUID() returns (bytes32 slot) {
            if (slot != IMPLEMENTATION_SLOT) {
                revert FluidDexV2Error(ErrorTypes.DexV2AdminModule__UnsupportedProxiableUUID);
            }
        } catch {
            revert FluidDexV2Error(ErrorTypes.DexV2AdminModule__NotUUPSCompatible);
        }

        // Store new implementation address in EIP-1967 slot
        assembly {
            sstore(IMPLEMENTATION_SLOT, newImplementation_)
        }
        emit LogUpgraded(newImplementation_);

        // Call initialization function if data provided
        if (data_.length > 0) {
            (bool success_, bytes memory returndata_) = newImplementation_.delegatecall(data_);
            if (!success_) {
                if (returndata_.length > 0) {
                    assembly {
                        revert(add(returndata_, 32), mload(returndata_))
                    }
                } else {
                    revert FluidDexV2Error(ErrorTypes.DexV2AdminModule__UpgradeCallFailed);
                }
            }
        }
    }

    /// @notice Upgrades the proxy to a new implementation
    /// @param newImplementation_ Address of the new implementation contract
    function upgradeTo(address newImplementation_) external onlyGovernance {
        _authorizeAndUpgrade(newImplementation_, "");
    }

    /// @notice Upgrades the proxy to a new implementation and calls a function on it
    /// @param newImplementation_ Address of the new implementation contract
    /// @param data_ Data to pass to the new implementation via delegatecall
    function upgradeToAndCall(address newImplementation_, bytes calldata data_) external payable onlyGovernance {
        _authorizeAndUpgrade(newImplementation_, data_);
    }

    /// @dev Returns the proxiableUUID for UUPS compatibility
    /// @return The EIP-1967 implementation slot
    function proxiableUUID() external pure returns (bytes32) {
        return IMPLEMENTATION_SLOT;
    }

    /// @notice Registers or updates an admin implementation for a DEX type
    /// @dev Validates that the implementation's DEX type and Liquidity address match
    /// @param dexType_ The DEX type (e.g., 3 for D3, 4 for D4)
    /// @param adminImplementationId_ The admin module implementation ID
    /// @param adminImplementation_ The admin implementation contract address (address(0) to remove)
    function updateDexTypeToAdminImplementation(uint256 dexType_, uint256 adminImplementationId_, address adminImplementation_) external onlyGovernance {
        address exisitingImplementation_ = _dexTypeToAdminImplementation[BASE_SLOT][dexType_][adminImplementationId_];
        if (exisitingImplementation_ == adminImplementation_) {
            revert FluidDexV2Error(ErrorTypes.DexV2AdminModule__ImplementationAlreadySet);
        }

        if (adminImplementation_ != address(0)) {
            (uint256 dexTypeFetched_, address liquidityAddrFetched_) = IDexV2Implementation(adminImplementation_).getDexTypeAndLiquidityAddr();
            if (dexTypeFetched_ != dexType_) {
                revert FluidDexV2Error(ErrorTypes.DexV2AdminModule__ImplementationDexTypeMismatch);
            }
            if (liquidityAddrFetched_ != address(LIQUIDITY)) {
                revert FluidDexV2Error(ErrorTypes.DexV2AdminModule__ImplementationLiquidityMismatch);
            }
        }

        _dexTypeToAdminImplementation[BASE_SLOT][dexType_][adminImplementationId_] = adminImplementation_;
        emit LogUpdateDexTypeToAdminImplementation(dexType_, adminImplementationId_, adminImplementation_);
    }

    /// @notice Adds or removes tokens from the DexV2 contract balance
    /// @dev Only callable by authorized addresses. Used to seed initial liquidity or withdraw excess.
    /// @param token_ The token address (use NATIVE_TOKEN constant for ETH)
    /// @param amount_ Positive to add tokens, negative to remove tokens
    function addOrRemoveTokens(address token_, int256 amount_) external payable onlyAuths {
        // there should not be msg.value if the token is not the native token
        if (token_ != NATIVE_TOKEN && msg.value > 0) {
            revert FluidDexV2Error(ErrorTypes.DexV2AdminModule__MsgValueForNonNativeToken);
        }
        
        if (amount_ > 0) {
            if (token_ == NATIVE_TOKEN) {
                if (msg.value > uint256(amount_)) SafeTransfer.safeTransferNative(msg.sender, msg.value - uint256(amount_));
                else if (msg.value < uint256(amount_)) {
                    revert FluidDexV2Error(ErrorTypes.DexV2AdminModule__MsgValueMismatch);
                }
            } else {
                SafeTransfer.safeTransferFrom(token_, msg.sender, address(this), uint256(amount_));
            }
            _totalAuthAddedAmount[BASE_SLOT][token_] += uint256(amount_);
        } else {
            _totalAuthAddedAmount[BASE_SLOT][token_] -= uint256(-amount_);
            if (token_ == NATIVE_TOKEN) {
                SafeTransfer.safeTransferNative(msg.sender, uint256(-amount_) + msg.value);
            } else {
                SafeTransfer.safeTransfer(token_, msg.sender, uint256(-amount_));
            }
        }
        
        emit LogAddOrRemoveTokens(token_, amount_);
    }

    /// @notice Rebalances a token's supply/borrow positions with the Liquidity layer
    /// @dev Syncs unaccounted borrow amounts and contract balance with Liquidity layer.
    ///      Called periodically to maintain accurate accounting between DexV2 and Liquidity.
    /// @param token_ The token address to rebalance
    function rebalance(address token_) external onlyAuths {
        uint256 totalAuthAddedAmount_ = _totalAuthAddedAmount[BASE_SLOT][token_];
        int256 unaccountedBorrowAmount_ = _unaccountedBorrowAmount[BASE_SLOT][token_];

        uint256 tokenBalance_ = token_ == NATIVE_TOKEN ? address(this).balance : IERC20(token_).balanceOf(address(this));

        int256 supplyAmount_ = int256(tokenBalance_) + unaccountedBorrowAmount_ - int256(totalAuthAddedAmount_);
        int256 borrowAmount_ = unaccountedBorrowAmount_;

        uint256 ethToSend_;
        if (token_ == NATIVE_TOKEN) {
            if (supplyAmount_ > 0) ethToSend_ += uint256(supplyAmount_);
            if (borrowAmount_ < 0) ethToSend_ += uint256(-borrowAmount_);
        }
        LIQUIDITY.operate{value: ethToSend_}(
            token_,
            supplyAmount_,
            borrowAmount_,
            address(this),
            address(this),
            abi.encode(DEXV2_IDENTIFIER, REBALANCE_ACTION_IDENTIFIER)
        );
        
        delete _unaccountedBorrowAmount[BASE_SLOT][token_];
        
        emit LogRebalance(token_, supplyAmount_, borrowAmount_);
    }
}

// contracts/protocols/dexV2/base/core/main.sol

/// @title FluidDexV2
/// @notice Main entry point for Fluid DexV2 protocol operations
/// @dev Supports D3 (smart collateral) and D4 (smart debt) DEX types with concentrated liquidity positions.
///      Operations must be wrapped in startOperation/callback pattern for atomic multi-step transactions.
contract FluidDexV2 is DexV2AdminModule {
    /// @notice Initializes the DexV2 with Liquidity contract address
    /// @param liquidity_ The FluidLiquidity contract address for token operations
    constructor(address liquidity_) {
        LIQUIDITY = IFluidLiquidity(liquidity_);
    }

    /// @notice Starts an operation
    /// @param data_ The data to pass to the callback
    /// @return result_ The result of the operation
    function startOperation(bytes calldata data_) external returns (bytes memory result_) {
        // Activate the operation (also checks if operation is already active, reverts if it is)
        OperationControl.activateOperation();

        // Call the callback on the sender to perform operations
        result_ = IDexV2Callbacks(msg.sender).startOperationCallback(data_);

        // Ensure all pending transfers are cleared before completing
        PendingTransfers.requireAllPendingTransfersCleared();

        // Deactivate the operation
        OperationControl.deactivateOperation();

        return result_;
    }

    /// @notice Routes an operation to a specific DEX type implementation module
    /// @dev Only callable after startOperation. Routes to D3/D4 swap, user, or controller modules.
    /// @param dexType_ The DEX type (3 = D3 smart collateral, 4 = D4 smart debt)
    /// @param implementationId_ The module ID within the DEX type (1=swap, 2=user, 3=controller)
    /// @param data_ Encoded function call data for the target module
    /// @return returnData_ The result from the module execution
    function operate(uint256 dexType_, uint256 implementationId_, bytes memory data_) external _onlyAfterOperationStarted returns (bytes memory returnData_) {
        address dexImplementationAddress_;
        if (dexType_ == 3) {
            if (implementationId_ == D3_SWAP_MODULE_IMPLEMENTATION_ID) dexImplementationAddress_ = D3_SWAP_MODULE_IMPLEMENTATION;
            else if (implementationId_ == D3_USER_MODULE_IMPLEMENTATION_ID) dexImplementationAddress_ = D3_USER_MODULE_IMPLEMENTATION;
            else if (implementationId_ == D3_CONTROLLER_MODULE_IMPLEMENTATION_ID) dexImplementationAddress_ = D3_CONTROLLER_MODULE_IMPLEMENTATION;
            else revert FluidDexV2Error(ErrorTypes.DexV2Main__InvalidDexTypeOrImplementationId);
        } else if (dexType_ == 4) {
            if (implementationId_ == D4_SWAP_MODULE_IMPLEMENTATION_ID) dexImplementationAddress_ = D4_SWAP_MODULE_IMPLEMENTATION;
            else if (implementationId_ == D4_USER_MODULE_IMPLEMENTATION_ID) dexImplementationAddress_ = D4_USER_MODULE_IMPLEMENTATION;
            else if (implementationId_ == D4_CONTROLLER_MODULE_IMPLEMENTATION_ID) dexImplementationAddress_ = D4_CONTROLLER_MODULE_IMPLEMENTATION;
            else revert FluidDexV2Error(ErrorTypes.DexV2Main__InvalidDexTypeOrImplementationId);
        } else {
            revert FluidDexV2Error(ErrorTypes.DexV2Main__InvalidDexTypeOrImplementationId);
        }

        returnData_ = _spell(dexImplementationAddress_, data_);

        emit LogOperate(msg.sender, dexType_, implementationId_);
    }

    /// @notice Settles pending token transfers between user and protocol
    /// @dev Only callable after startOperation. Handles supply, borrow, and stored amounts.
    ///      Use type(int128).max/min to clear entire pending supply/borrow.
    ///      Optimizes by skipping Liquidity layer when possible (if contract has sufficient balance).
    /// @param token_ The token address to settle
    /// @param supplyAmount_ Net supply amount (positive = deposit, negative = withdraw)
    /// @param borrowAmount_ Net borrow amount (positive = borrow, negative = payback)
    /// @param storeAmount_ Amount to store/unstore in contract
    /// @param to_ Recipient for outgoing tokens (defaults to msg.sender if zero)
    /// @param isCallback_ If true, uses dexCallback for token transfers instead of transferFrom
    function settle(
        address token_,
        int256 supplyAmount_,
        int256 borrowAmount_,
        int256 storeAmount_,
        address to_,
        bool isCallback_
    ) external payable _onlyAfterOperationStarted _reentrancyLock {
        if ((supplyAmount_) == 0 && (borrowAmount_ == 0) && (storeAmount_ == 0)) {
            revert FluidDexV2Error(ErrorTypes.DexV2Main__OperateAmountsZero);
        }
        if (
            supplyAmount_ < type(int128).min ||
            supplyAmount_ > type(int128).max ||
            borrowAmount_ < type(int128).min ||
            borrowAmount_ > type(int128).max ||
            storeAmount_ < type(int128).min ||
            storeAmount_ > type(int128).max
        ) {
            revert FluidDexV2Error(ErrorTypes.DexV2Main__OperateAmountOutOfBounds);
        }

        // If the supply amount is passed as type(int128).max or type(int128).min, then that means they user wants to clear entire pending supply
        if (supplyAmount_ == type(int128).max || supplyAmount_ == type(int128).min) {
            supplyAmount_ = PendingTransfers.getPendingSupply(msg.sender, token_);
        }
        // If the borrow amount is passed as type(int128).max or type(int128).min, then that means they user wants to clear entire pending borrow
        if (borrowAmount_ == type(int128).max || borrowAmount_ == type(int128).min) {
            borrowAmount_ = PendingTransfers.getPendingBorrow(msg.sender, token_);
        }
        // If the store amount is passed as type(int128).max or type(int128).min, then that means the user wants to use the stored amount to handle things and hence skip any token transfers
        if (storeAmount_ == type(int128).max || storeAmount_ == type(int128).min) {
            storeAmount_ = borrowAmount_ - supplyAmount_;
        }
        // If the to_ address is not set, then set it to the msg.sender
        if (to_ == address(0)) {
            to_ = msg.sender;
        }

        // there should not be msg.value if the token is not the native token
        if (token_ != NATIVE_TOKEN && msg.value > 0) {
            revert FluidDexV2Error(ErrorTypes.DexV2Main__MsgValueForNonNativeToken);
        }

        int256 netSupplyAmount_ = supplyAmount_ + storeAmount_; // amount is stored as supply on liquidity
        int256 netAmount_ = netSupplyAmount_ - borrowAmount_; // positive means user is paying tokens in net, negative means user is receiving tokens in net

        // if protocol is paying tokens in net, then we need to update our accounting before paying the user
        // this is done to mitigate any risks of reentrancy attacks
        if (netAmount_ <= 0) _updateSettledAmountsOnStorage(token_, supplyAmount_, borrowAmount_, storeAmount_);

        uint256 tokenBalance_ = token_ == NATIVE_TOKEN ? (address(this).balance - msg.value) : IERC20(token_).balanceOf(address(this));

        if (netAmount_ > 0 && uint256(netAmount_) < tokenBalance_) {
            // Net tokens coming in from user and they are less than the token balance hence we can skip liquidity layer interactions
            // We only skip the liquidity layer interactions if the amount coming in is not going to make the amount in the contract more than double of what it is right now
            // One can call settle in parts to bypass this condition but that will cause more gas as transfers will happen twice or more
            if (token_ == NATIVE_TOKEN) {
                unchecked {
                    if (msg.value > uint256(netAmount_)) SafeTransfer.safeTransferNative(msg.sender, msg.value - uint256(netAmount_));
                    else if (msg.value < uint256(netAmount_)) {
                        revert FluidDexV2Error(ErrorTypes.DexV2Main__MsgValueMismatch);
                    }
                }
            } else {
                if (isCallback_) {
                    IDexV2Callbacks(msg.sender).dexCallback(token_, address(this), uint256(netAmount_));
                    if ((IERC20(token_).balanceOf(address(this)) - tokenBalance_) < uint256(netAmount_)) {
                        revert FluidDexV2Error(ErrorTypes.DexV2Main__BalanceCheckFailed);
                    }
                } else SafeTransfer.safeTransferFrom(token_, msg.sender, address(this), uint256(netAmount_));
            }

            // Net amount > 0; net tokens coming in from the user, hence we do any storage updates after the money comes in
            if (borrowAmount_ != 0) _unaccountedBorrowAmount[BASE_SLOT][token_] += borrowAmount_;
        } else if (netAmount_ < 0 && uint256(-netAmount_) < tokenBalance_) {
            // Net amount < 0; net tokens going out to the user, hence we do any storage updates before the money goes out
            if (borrowAmount_ != 0) _unaccountedBorrowAmount[BASE_SLOT][token_] += borrowAmount_;

            // Net tokens going out to user and they are less than the token balance hence we can skip liquidity layer interactions
            if (msg.value > 0) SafeTransfer.safeTransferNative(msg.sender, msg.value);
            unchecked {
                if (token_ == NATIVE_TOKEN) SafeTransfer.safeTransferNative(to_, uint256(-netAmount_));
                else SafeTransfer.safeTransfer(token_, to_, uint256(-netAmount_));
            }
        } else if (!(netSupplyAmount_ == 0 && borrowAmount_ == 0)) {
            if (!_callLiquidityLayer(token_, netSupplyAmount_, borrowAmount_, to_, isCallback_)) {
                // Fallback when liquidity layer fails
                if (netAmount_ > 0) {
                    // Net tokens coming in from user - take funds directly into dex
                    if (token_ == NATIVE_TOKEN) {
                        // NOTE: This must have already happened in _callLiquidityLayer function
                        // unchecked {
                        //     if (msg.value > uint256(netAmount_)) SafeTransfer.safeTransferNative(msg.sender, msg.value - uint256(netAmount_));
                        //     else if (msg.value < uint256(netAmount_)) {
                        //         revert FluidDexV2Error(ErrorTypes.DexV2Main__MsgValueMismatch);
                        //     }
                        // }
                    } else {
                        if (isCallback_) {
                            IDexV2Callbacks(msg.sender).dexCallback(token_, address(this), uint256(netAmount_));
                            if ((IERC20(token_).balanceOf(address(this)) - tokenBalance_) < uint256(netAmount_)) {
                                revert FluidDexV2Error(ErrorTypes.DexV2Main__BalanceCheckFailed);
                            }
                        } else SafeTransfer.safeTransferFrom(token_, msg.sender, address(this), uint256(netAmount_));
                    }
                    // Update borrow accounting
                    if (borrowAmount_ != 0) _unaccountedBorrowAmount[BASE_SLOT][token_] += borrowAmount_;
                } else if (netAmount_ < 0) {
                    // Net tokens going out to user - skip the transfer
                    if (borrowAmount_ != 0) _unaccountedBorrowAmount[BASE_SLOT][token_] += borrowAmount_;

                    // NOTE: This must have already happened in _callLiquidityLayer function
                    // if (msg.value > 0) SafeTransfer.safeTransferNative(msg.sender, msg.value);

                    // Since the call is failing we'll skip the transfer and store the amount in the contract so the user can withdraw later
                    _userStoredTokenAmount[BASE_SLOT][to_][token_] += uint256(-netAmount_);

                    // emitting event so any backend tracking to calculate interest revenue works fine
                    // using address(0) as msg.sender to differentiate this specific case
                    emit LogSettle(address(0), token_, 0, 0, -netAmount_, to_);
                } else {
                    // netAmount_ == 0: No net token flow - just update accounting
                    if (borrowAmount_ != 0) _unaccountedBorrowAmount[BASE_SLOT][token_] += borrowAmount_;

                    // NOTE: This must have already happened in _callLiquidityLayer function
                    // if (msg.value > 0) SafeTransfer.safeTransferNative(msg.sender, msg.value);
                }
            }
        }

        // if protocol is receiving tokens in net, then we need to update our accounting after receiving tokens from the user
        // this is done to mitigate any risks of reentrancy attacks
        if (netAmount_ > 0) _updateSettledAmountsOnStorage(token_, supplyAmount_, borrowAmount_, storeAmount_);

        emit LogSettle(msg.sender, token_, supplyAmount_, borrowAmount_, storeAmount_, to_);
    }

    /// @dev THE BELOW FUNCTIONS DONT HAVE _onlyAfterOperationStarted MODIFIER

    /// @notice Routes an admin operation to a specific DEX type admin implementation
    /// @dev Only callable by authorized addresses. Does NOT require startOperation wrapper.
    /// @param dexType_ The DEX type (3 = D3, 4 = D4)
    /// @param implementationId_ The admin module implementation ID
    /// @param data_ Encoded function call data for the admin module
    /// @return returnData_ The result from the admin module execution
    function operateAdmin(uint256 dexType_, uint256 implementationId_, bytes memory data_) external onlyAuths returns (bytes memory returnData_) {
        address dexAdminImplementationAddress_ = _dexTypeToAdminImplementation[BASE_SLOT][dexType_][implementationId_];

        if (dexAdminImplementationAddress_ == address(0)) {
            revert FluidDexV2Error(ErrorTypes.DexV2Main__AdminImplementationNotSet);
        }
        bool success_;
        (success_, returnData_) = dexAdminImplementationAddress_.delegatecall(data_);
        if (!success_) {
            assembly {
                revert(add(returnData_, 32), mload(returnData_))
            }
        }

        emit LogOperateAdmin(msg.sender, dexType_, implementationId_);
    }

    /// @notice Callback from Liquidity layer for token transfers during settle/rebalance
    /// @dev Only callable by the LIQUIDITY contract. Handles SETTLE and REBALANCE action types.
    /// @param token_ The token address being transferred
    /// @param amount_ The minimum amount required by Liquidity
    /// @param data_ Encoded (dexIdentifier, actionIdentifier, ...) with action-specific params
    function liquidityCallback(address token_, uint amount_, bytes calldata data_) external {
        if (msg.sender != address(LIQUIDITY)) {
            revert FluidDexV2Error(ErrorTypes.DexV2Main__UnauthorizedLiquidityCallback);
        }

        (
            bytes32 dexIdentifier_,
            bytes32 actionIdentifier_
        ) = abi.decode(data_, (bytes32, bytes32));

        if (dexIdentifier_ != DEXV2_IDENTIFIER) {
            revert FluidDexV2Error(ErrorTypes.DexV2Main__InvalidDexIdentifier);
        }

        if (actionIdentifier_ == SETTLE_ACTION_IDENTIFIER) {
            (,, uint256 amountToSend_, bool isCallback_, address from_) = abi.decode(data_, (bytes32, bytes32, uint256, bool, address));
            if (amountToSend_ < amount_) {
                revert FluidDexV2Error(ErrorTypes.DexV2Main__AmountToSendInsufficient);
            }

            if (isCallback_) IDexV2Callbacks(from_).dexCallback(token_, address(LIQUIDITY), amountToSend_);
            else SafeTransfer.safeTransferFrom(token_, from_, address(LIQUIDITY), amountToSend_);
        } else if (actionIdentifier_ == REBALANCE_ACTION_IDENTIFIER) {
            if (token_ == NATIVE_TOKEN) {
                // this case should be impossible from LL side, but revert just to be sure
                revert FluidDexV2Error(ErrorTypes.DexV2Main__NativeTokenRequiresMsgValue);
            } else SafeTransfer.safeTransfer(token_, address(LIQUIDITY), amount_);
        } else {
            revert FluidDexV2Error(ErrorTypes.DexV2Main__InvalidActionIdentifier);
        }
    }

    /// @notice Reads a uint256 value from a specific storage slot
    /// @param slot_ The storage slot to read from
    /// @return result_ The value stored at the specified slot
    function readFromStorage(bytes32 slot_) public view returns (uint256 result_) {
        assembly {
            result_ := sload(slot_) // read value from the storage slot
        }
    }

    /// @notice Reads a uint256 value from a specific transient storage slot
    /// @param slot_ The transient storage slot to read from
    /// @return result_ The value stored at the specified transient slot
    function readFromTransientStorage(bytes32 slot_) public view returns (uint256 result_) {
        assembly {
            result_ := tload(slot_) // read value from the transient storage slot
        }
    }

    /// @notice Receive function to accept native token transfers
    receive() external payable {}
}

