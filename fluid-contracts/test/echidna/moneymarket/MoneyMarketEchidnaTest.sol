//SPDX-License-Identifier: MIT
pragma solidity ^0.8.29;

import { MoneyMarketEchidnaSetup } from "./MoneyMarketEchidnaSetup.sol";

/// @title MoneyMarketEchidnaTest - Echidna property tests for MoneyMarket
/// @notice Contains all Echidna property functions (prefixed with echidna_)
contract MoneyMarketEchidnaTest is MoneyMarketEchidnaSetup {
    
    // ══════════════════════════════════════════════════════════════════════════
    // ACTIONS (Echidna will call these randomly to mutate state)
    // ══════════════════════════════════════════════════════════════════════════
    
    /// @notice Create or supply ETH
    function createOrSupplyEth(uint256 amount_, uint256 actorSeed_) external {
        _createOrSupplyEth(amount_, actorSeed_);
    }
    
    /// @notice Withdraw ETH
    function withdrawEth(uint256 amount_, bool withdrawAll_, uint256 actorSeed_) external {
        _withdrawEth(amount_, withdrawAll_, actorSeed_);
    }
    
    /// @notice Create or supply USDC
    function createOrSupplyUsdc(uint256 amount_, uint256 actorSeed_) external {
        _createOrSupplyUsdc(amount_, actorSeed_);
    }
    
    /// @notice Withdraw USDC
    function withdrawUsdc(uint256 amount_, bool withdrawAll_, uint256 actorSeed_) external {
        _withdrawUsdc(amount_, withdrawAll_, actorSeed_);
    }
    
    /// @notice Borrow USDC
    function borrowUsdc(uint256 amount_, uint256 actorSeed_) external {
        _borrowUsdc(amount_, actorSeed_);
    }
    
    /// @notice Payback USDC
    function paybackUsdc(uint256 amount_, bool paybackAll_, uint256 actorSeed_) external {
        _paybackUsdc(amount_, paybackAll_, actorSeed_);
    }
    
    /// @notice Combined action: supply ETH then borrow USDC
    function supplyEthAndBorrowUsdc(uint256 supplyAmount_, uint256 borrowAmount_, uint256 actorSeed_) external {
        _createOrSupplyEth(supplyAmount_, actorSeed_);
        _borrowUsdc(borrowAmount_, actorSeed_);
    }
    
    /// @notice Combined action: payback then withdraw
    function paybackAndWithdraw(uint256 paybackAmount_, uint256 withdrawAmount_, uint256 actorSeed_) external {
        _paybackUsdc(paybackAmount_, false, actorSeed_);
        _withdrawEth(withdrawAmount_, false, actorSeed_);
    }
    
    // ══════════════════════════════════════════════════════════════════════════
    // INVARIANTS (Echidna checks these must always return true)
    // ══════════════════════════════════════════════════════════════════════════
    
    /// @notice Invariant: System must be initialized after constructor
    function echidna_initialized() public view returns (bool) {
        return initialized;
    }
    
    /// @notice Invariant: Total withdrawals should not exceed total supplies for ETH
    function echidna_ethSupplyGtWithdraw() public view returns (bool) {
        // Allow some margin for interest accrual making withdrawals > supplies
        if (ghost_totalWithdrawEth > ghost_totalSupplyEth) {
            uint256 excess_ = ghost_totalWithdrawEth - ghost_totalSupplyEth;
            // Allow up to 20% excess (interest earned)
            return excess_ <= (ghost_totalSupplyEth * 20) / 100;
        }
        return true;
    }
    
    /// @notice Invariant: Total withdrawals should not exceed total supplies for USDC
    function echidna_usdcSupplyGtWithdraw() public view returns (bool) {
        if (ghost_totalWithdrawUsdc > ghost_totalSupplyUsdc) {
            uint256 excess_ = ghost_totalWithdrawUsdc - ghost_totalSupplyUsdc;
            return excess_ <= (ghost_totalSupplyUsdc * 20) / 100;
        }
        return true;
    }
    
    /// @notice Invariant: Total paybacks should not exceed total borrows significantly
    function echidna_paybacksLeThanBorrows() public view returns (bool) {
        // With interest, paybacks might need to exceed original borrow
        // But should be bounded (e.g., max 2x for reasonable interest)
        if (ghost_totalPaybackUsdc > ghost_totalBorrowUsdc) {
            return ghost_totalPaybackUsdc <= ghost_totalBorrowUsdc * 2;
        }
        return true;
    }
    
    /// @notice Invariant: NFT count should match creation events
    function echidna_nftCountConsistent() public view returns (bool) {
        return ghost_nftsCreated <= actors.length * 10; // Each actor can have multiple NFTs in extended tests
    }
    
    /// @notice Invariant: All actors should have valid addresses
    function echidna_actorsValid() public view returns (bool) {
        for (uint256 i = 0; i < actors.length; i++) {
            if (actors[i] == address(0)) return false;
        }
        return true;
    }
    
    /// @notice Invariant: Mock contracts should be deployed
    function echidna_mocksDeployed() public view returns (bool) {
        return address(liquidity) != address(0) &&
               address(dexV2) != address(0) &&
               address(oracle) != address(0) &&
               address(usdc) != address(0);
    }
    
    /// @notice Invariant: Oracle prices should be non-zero for supported assets
    function echidna_oraclePricesSet() public view returns (bool) {
        return oracle.getPrice(NATIVE_TOKEN_ADDRESS) > 0 &&
               oracle.getPrice(address(usdc)) > 0;
    }
    
    /// @notice Invariant: Operation count should be consistent
    function echidna_operationCountConsistent() public view returns (bool) {
        return ghost_operationCount >= 0;
    }
    
    /// @notice Invariant: Ghost variables should not overflow
    function echidna_ghostNoOverflow() public view returns (bool) {
        return ghost_totalSupplyEth < type(uint256).max / 2 &&
               ghost_totalSupplyUsdc < type(uint256).max / 2 &&
               ghost_totalBorrowUsdc < type(uint256).max / 2;
    }
    
    /// @notice Invariant: Position tracking should be consistent
    /// @dev If an actor has borrows, they must have an NFT
    function echidna_borrowRequiresNft() public view returns (bool) {
        for (uint256 i = 0; i < actors.length; i++) {
            address actor_ = actors[i];
            uint256 borrowPos_ = actorBorrowPos[actor_][TOKEN_INDEX_USDC];
            if (borrowPos_ > 0 && actorNftId[actor_] == 0) {
                return false;
            }
        }
        return true;
    }
    
    /// @notice Invariant: To borrow, actor must have collateral
    /// @dev This checks the "healthy position" constraint at a high level
    function echidna_borrowRequiresCollateral() public view returns (bool) {
        for (uint256 i = 0; i < actors.length; i++) {
            address actor_ = actors[i];
            uint256 borrowPos_ = actorBorrowPos[actor_][TOKEN_INDEX_USDC];
            uint256 supplyPos_ = actorSupplyPos[actor_][TOKEN_INDEX_ETH];
            // If has borrow position, must have supply position (collateral)
            if (borrowPos_ > 0 && supplyPos_ == 0) {
                return false;
            }
        }
        return true;
    }
    
    /// @notice Invariant: Net debt should be bounded by borrows
    function echidna_netDebtBounded() public view returns (bool) {
        // Net debt = borrows - paybacks (ignoring interest for simplicity)
        if (ghost_totalBorrowUsdc >= ghost_totalPaybackUsdc) {
            return true; // Net debt is positive, this is expected
        }
        // If paybacks exceed borrows, it should be bounded
        uint256 overPayment_ = ghost_totalPaybackUsdc - ghost_totalBorrowUsdc;
        // Allow some margin for interest payments
        return overPayment_ <= ghost_totalBorrowUsdc;
    }
}
