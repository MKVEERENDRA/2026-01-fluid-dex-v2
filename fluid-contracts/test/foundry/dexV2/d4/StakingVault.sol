pragma solidity >=0.8.0;

// SafeTransferLib implementation
library SafeTransferLib {
    function safeTransferFrom(ERC20 token, address from, address to, uint256 amount) internal {
        bool success = token.transferFrom(from, to, amount);
        require(success, "SafeTransferLib: TransferFrom failed");
    }

    function safeTransfer(ERC20 token, address to, uint256 amount) internal {
        bool success = token.transfer(to, amount);
        require(success, "SafeTransferLib: Transfer failed");
    }
}

// ERC20 implementation
contract ERC20 {
    string public name;
    string public symbol;
    uint8 public immutable decimals;

    uint256 public totalSupply;

    mapping(address => uint256) public balanceOf;
    mapping(address => mapping(address => uint256)) public allowance;

    event Transfer(address indexed from, address indexed to, uint256 amount);
    event Approval(address indexed owner, address indexed spender, uint256 amount);

    constructor(string memory _name, string memory _symbol, uint8 _decimals) {
        name = _name;
        symbol = _symbol;
        decimals = _decimals;
    }

    function approve(address spender, uint256 amount) public virtual returns (bool) {
        allowance[msg.sender][spender] = amount;

        emit Approval(msg.sender, spender, amount);

        return true;
    }

    function transfer(address to, uint256 amount) public virtual returns (bool) {
        balanceOf[msg.sender] -= amount;

        // Cannot overflow because the sum of all user
        // balances can't exceed the max uint256 value.
        unchecked {
            balanceOf[to] += amount;
        }

        emit Transfer(msg.sender, to, amount);

        return true;
    }

    function transferFrom(address from, address to, uint256 amount) public virtual returns (bool) {
        uint256 allowed = allowance[from][msg.sender];

        if (allowed != type(uint256).max) {
            allowance[from][msg.sender] = allowed - amount;
        }

        balanceOf[from] -= amount;

        // Cannot overflow because the sum of all user
        // balances can't exceed the max uint256 value.
        unchecked {
            balanceOf[to] += amount;
        }

        emit Transfer(from, to, amount);

        return true;
    }

    function _mint(address to, uint256 amount) internal virtual {
        totalSupply += amount;

        // Cannot overflow because the sum of all user
        // balances can't exceed the max uint256 value.
        unchecked {
            balanceOf[to] += amount;
        }

        emit Transfer(address(0), to, amount);
    }

    function _burn(address from, uint256 amount) internal virtual {
        balanceOf[from] -= amount;

        // Cannot underflow because a user's balance
        // will never be larger than the total supply.
        unchecked {
            totalSupply -= amount;
        }

        emit Transfer(from, address(0), amount);
    }
}

contract StakingVault is ERC20 {
    using SafeTransferLib for ERC20;

    ERC20 public immutable asset;

    uint256 internal _totalAssets;

    address public ownerManger;

    // Borrowing state variables
    mapping(address => uint256) public borrowed;
    mapping(address => uint256) public lastBorrowTime;
    uint256 public totalBorrowed;
    uint256 public collateralRatio = 15000; // 150% collateralization (in basis points)
    uint256 public liquidationThreshold = 12000; // 120% threshold for liquidation
    uint256 public liquidationPenalty = 1000; // 10% penalty for liquidator

    // Interest rate variables
    uint256 public interestRatePerSecond = 1585489599; // ~5% APY (per second in basis points * 1e18)
    uint256 public constant INTEREST_PRECISION = 1e18;

    constructor(ERC20 _asset, string memory _name, string memory _symbol, address _owner) ERC20(_name, _symbol, _asset.decimals()) {
        asset = _asset;
        ownerManger = _owner;
    }

    function _mintSTOKEN(uint256 STOKEN, address receiver) public returns (uint256 assets) {
        require(STOKEN > 0, "Cannot mint zero tokens");
        require(receiver != address(0), "Invalid receiver address");

        uint256 supply = totalSupply;

        if (supply == 0) {
            assets = STOKEN;
        } else {
            assets = (STOKEN * totalAssets()) / supply;
        }

        uint256 fee = feeToManager(assets);
        asset.safeTransferFrom(msg.sender, address(this), (assets - fee));
        _mint(receiver, STOKEN);

        _totalAssets += (assets - fee);

        return assets;
    }

    //  @dev FeeToManager claims funds every hour
    function feeToManager(uint256 assets) public returns (uint256) {
        uint256 fee = (assets * 100) / 10000;
        asset.safeTransfer(ownerManger, fee);
        return fee;
    }

    function _withdrawAssets(uint256 assets, address receiver, address owner) public returns (uint256 STOKENs) {
        require(assets > 0, "Cannot withdraw zero assets");
        require(receiver != address(0), "Invalid receiver address");
        require(owner != address(0), "Invalid owner address");
        require(assets <= _totalAssets, "Insufficient assets in vault");

        STOKENs = STOKEN_Price(assets);

        if (msg.sender != owner) {
            uint256 allowed = allowance[owner][msg.sender];
            require(allowed >= STOKENs, "Insufficient allowance");
            if (allowed != type(uint256).max) allowance[owner][msg.sender] = allowed - STOKENs;
        }

        _burn(owner, STOKENs);
        asset.safeTransfer(receiver, assets);

        _totalAssets -= assets;

        return STOKENs;
    }

    function permitWithdraw(uint256 assets, address receiver, address owner, uint256 deadline, uint8 v, bytes32 r, bytes32 s) public returns (uint256) {
        require(block.timestamp <= deadline, "Signature expired");
        require(assets > 0, "Cannot withdraw zero assets");
        require(receiver != address(0), "Invalid receiver address");

        bytes32 messageHash = keccak256(abi.encodePacked(assets, receiver, owner, deadline));

        bytes32 ethSignedMessageHash = keccak256(abi.encodePacked("\x19Ethereum Signed Message:\n32", messageHash));

        address signer = ecrecover(ethSignedMessageHash, v, r, s);
        require(signer == owner, "Invalid signature");

        uint256 STOKENs = STOKEN_Price(assets);
        require(STOKENs <= balanceOf[owner], "Insufficient STOKENs");
        require(assets <= _totalAssets, "Insufficient assets in vault");

        _burn(owner, STOKENs);
        asset.safeTransfer(receiver, assets);
        _totalAssets -= assets;

        return STOKENs;
    }

    function _redeemSTOKEN(uint256 STOKEN, address receiver, address owner) public returns (uint256 assets) {
        require(STOKEN > 0, "Cannot redeem zero STOKENs");
        require(receiver != address(0), "Invalid receiver address");
        require(owner != address(0), "Invalid owner address");
        require(STOKEN <= balanceOf[owner], "Insufficient STOKENs");

        uint256 supply = totalSupply;

        // Calculate assets based on proportion of STOKENs to total supply
        assets = (STOKEN * _totalAssets) / supply;

        if (msg.sender != owner) {
            uint256 allowed = allowance[owner][msg.sender];
            require(allowed >= STOKEN, "Insufficient allowance");
            if (allowed != type(uint256).max) allowance[owner][msg.sender] = allowed - STOKEN;
        }

        _burn(owner, STOKEN);
        asset.safeTransfer(receiver, assets);

        _totalAssets -= assets;

        return assets;
    }

    /**
     * @dev Calculate accrued interest for a borrower
     * @param borrower The address of the borrower
     * @return The total debt including interest
     */
    function calculateDebtWithInterest(address borrower) public view returns (uint256) {
        if (borrowed[borrower] == 0) return 0;

        uint256 timeElapsed = block.timestamp - lastBorrowTime[borrower];
        uint256 interest = (borrowed[borrower] * interestRatePerSecond * timeElapsed) / INTEREST_PRECISION;

        return borrowed[borrower] + interest;
    }

    /**
     * @dev Update the borrower's debt with accrued interest
     * @param borrower The address of the borrower
     */
    function accrueInterest(address borrower) internal {
        if (borrowed[borrower] == 0) return;

        uint256 debtWithInterest = calculateDebtWithInterest(borrower);
        uint256 interest = debtWithInterest - borrowed[borrower];

        borrowed[borrower] = debtWithInterest;
        totalBorrowed += interest;
        _totalAssets += interest; // Interest goes to the vault
        lastBorrowTime[borrower] = block.timestamp;
    }

    /**
     * @dev Allows users to borrow assets against their STOKEN collateral
     * @param assets The amount of assets to borrow
     * @param receiver The address to receive the borrowed assets
     * @return The amount of assets borrowed
     */
    function borrow(uint256 assets, address receiver) public returns (uint256) {
        require(assets > 0, "Cannot borrow zero assets");
        require(receiver != address(0), "Invalid receiver address");

        // Accrue interest on existing debt
        accrueInterest(msg.sender);

        uint256 userCollateralValue = (balanceOf[msg.sender] * _totalAssets) / totalSupply;
        uint256 maxBorrow = (userCollateralValue * 10000) / collateralRatio;
        uint256 newTotalBorrowed = borrowed[msg.sender] + assets;

        require(newTotalBorrowed <= maxBorrow, "Insufficient collateral");
        require(assets <= (_totalAssets - totalBorrowed), "Insufficient liquidity");

        borrowed[msg.sender] = newTotalBorrowed;
        totalBorrowed += assets;
        lastBorrowTime[msg.sender] = block.timestamp;

        asset.safeTransfer(receiver, assets);

        return assets;
    }

    /**
     * @dev Allows users to repay their borrowed assets
     * @param assets The amount of assets to repay
     * @return The amount of assets repaid
     */
    function repay(uint256 assets) public returns (uint256) {
        require(assets > 0, "Cannot repay zero assets");
        require(borrowed[msg.sender] > 0, "No debt to repay");

        // Accrue interest before repayment
        accrueInterest(msg.sender);

        uint256 repayAmount = assets;
        if (repayAmount > borrowed[msg.sender]) {
            repayAmount = borrowed[msg.sender];
        }

        borrowed[msg.sender] -= repayAmount;
        totalBorrowed -= repayAmount;

        asset.safeTransferFrom(msg.sender, address(this), repayAmount);

        return repayAmount;
    }

    /**
     * @dev Allows liquidation of undercollateralized positions
     * @param borrower The address of the borrower to liquidate
     * @param repayAmount The amount of debt to repay
     * @return The amount of STOKENs seized as collateral
     */
    function liquidate(address borrower, uint256 repayAmount) public returns (uint256) {
        require(borrowed[borrower] > 0, "No debt to liquidate");
        require(repayAmount > 0, "Cannot liquidate zero amount");

        // Accrue interest before liquidation
        accrueInterest(borrower);

        require(repayAmount <= borrowed[borrower], "Repay amount exceeds debt");

        uint256 userCollateralValue = (balanceOf[borrower] * _totalAssets) / totalSupply;
        uint256 minCollateral = (borrowed[borrower] * liquidationThreshold) / 10000;

        require(userCollateralValue < minCollateral, "Position is healthy");

        // Calculate STOKEN to seize with liquidation penalty
        uint256 collateralValue = repayAmount + ((repayAmount * liquidationPenalty) / 10000);
        uint256 stokenToSeize = (collateralValue * totalSupply) / _totalAssets;

        require(stokenToSeize <= balanceOf[borrower], "Insufficient collateral to seize");

        // Update debt
        borrowed[borrower] -= repayAmount;
        totalBorrowed -= repayAmount;

        // Transfer repayment from liquidator
        asset.safeTransferFrom(msg.sender, address(this), repayAmount);

        // Transfer seized collateral to liquidator
        balanceOf[borrower] -= stokenToSeize;
        balanceOf[msg.sender] += stokenToSeize;

        emit Transfer(borrower, msg.sender, stokenToSeize);

        return stokenToSeize;
    }

    /**
     * @dev Allows admin to donate reward to stakers
     * Can be called by admin or anyone to donate reward to stakers
     */
    function donateReward(uint256 assets) external {
        require(assets > 0, "Cannot donate zero amount");

        asset.safeTransferFrom(msg.sender, address(this), assets);
        _totalAssets += assets;
    }

    /**
     * @dev Set the interest rate (only owner)
     * @param newRate New interest rate per second
     */
    function setInterestRate(uint256 newRate) public {
        require(msg.sender == ownerManger, "Only owner can set interest rate");
        interestRatePerSecond = newRate;
    }

    function STOKEN_Price(uint256 assets) public view returns (uint256) {
        uint256 supply = totalSupply;
        if (supply == 0) return assets;
        return (assets * supply) / totalAssets();
    }

    function totalAssets() public view returns (uint256) {
        return _totalAssets;
    }
}
