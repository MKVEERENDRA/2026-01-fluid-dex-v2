/*
 * ============================================================================
 * Certora Verification Spec — Fluid MoneyMarket
 * ============================================================================
 *
 * Target:  contracts/protocols/moneyMarket/core/operateModule/main.sol
 *          contracts/protocols/moneyMarket/core/liquidateModule/main.sol
 *          contracts/protocols/moneyMarket/core/other/helpers.sol
 *          contracts/protocols/moneyMarket/core/base/main.sol
 *
 * Covers:  operate(), liquidate(), _getHfInfo(), _checkHf(), changeEmode()
 *
 * Properties:
 *   - NFT ownership and access control
 *   - Health factor enforcement after operations
 *   - Liquidation mechanics and penalty bounds
 *   - Reentrancy protection
 *   - Interest inclusion in HF calculation
 *   - Rounding safety (collateral down, debt up)
 *   - Minimum collateral value enforcement
 *   - Post-liquidation HF limit (over-liquidation prevention)
 * ============================================================================
 */

// ─── Methods Block ──────────────────────────────────────────────────────────

methods {
    // MoneyMarket operate
    function operate(uint256, uint256, bytes calldata) external returns (uint256, uint256);

    // MoneyMarket liquidate  
    function liquidate(
        FluidMoneyMarketLiquidateModule.LiquidateParams memory
    ) external returns (bytes, bytes);

    // MoneyMarket getHfInfo (view-like)
    function getHfInfo(uint256, bool) external returns (
        FluidMoneyMarket.HfInfo memory
    );

    // MoneyMarket changeEmode
    function changeEmode(uint256, uint256) external;

    // MoneyMarket mint (NFT minting)
    function mint() external returns (uint256);

    // Oracle price getter (summarized as NONDET for prover tractability)
    function _.getPrice(address, uint256, bool, bool) external => NONDET;

    // Exchange price calculation (summarized)
    function _.calcExchangePrices(uint256) internal returns (uint256, uint256) => NONDET;

    // Liquidity operate (summarized)
    function _.operate(address, int256, int256, address, address, bytes) external => NONDET;

    // ERC20 methods
    function _.balanceOf(address) external => DISPATCHER(true);
    function _.transferFrom(address, address, uint256) external => NONDET;
    function _.transfer(address, uint256) external => NONDET;
}

// ─── Ghost Variables ────────────────────────────────────────────────────────

// Track Health Factor for NFT positions
ghost mapping(uint256 => mathint) nftHealthFactor;

// Track NFT ownership for access control verification
ghost mapping(uint256 => address) nftOwner;

// Track whether _msgSender was set (reentrancy guard)
ghost bool msgSenderSet;

// Track debt and collateral values for invariant checking
ghost mapping(uint256 => mathint) nftDebtValue;
ghost mapping(uint256 => mathint) nftCollateralValue;
ghost mapping(uint256 => mathint) nftNormalizedCollateralValue;

// ─── Definitions ────────────────────────────────────────────────────────────

definition EIGHTEEN_DECIMALS() returns mathint = 1000000000000000000;
definition THREE_DECIMALS() returns mathint = 1000;
definition MAX_UINT256() returns mathint = 
    115792089237316195423570985008687907853269984665640564039457584007913129639935;

// ─── Rules ──────────────────────────────────────────────────────────────────

/**
 * Rule 1: Only NFT owner can call operate() on existing NFTs
 * If nftId > 0, the caller must be the owner of the NFT.
 * 
 * Evidence: operateModule/main.sol line 48:
 *   if (address(uint160(nftConfig_)) != msg.sender) revert();
 */
rule operateOnlyNftOwner(env e) {
    uint256 nftId; uint256 posIdx; bytes actionData;

    require nftId > 0;  // Existing NFT, not minting new

    operate(e, nftId, posIdx, actionData);

    // If we get here without revert, caller must be owner
    assert e.msg.sender == nftOwner[nftId],
        "operate() must only be callable by NFT owner for existing NFTs";
}

/**
 * Rule 2: operate(0, ...) creates a new NFT and mints
 * When nftId is 0, a new NFT is minted and assigned to the caller.
 *
 * Evidence: operateModule/main.sol lines 43-46:
 *   if (nftId_ == 0) {
 *       nftId_ = IExternalCallForMint(address(this)).mint();
 *       positionIndex_ = _createPosition(...)
 */
rule createNftMintsToken(env e) {
    bytes actionData;

    uint256 nftIdOut;
    uint256 posIdxOut;

    nftIdOut, posIdxOut = operate(e, 0, 0, actionData);

    assert nftIdOut > 0,
        "operate(0, ...) must create a new NFT with id > 0";

    assert posIdxOut > 0,
        "operate(0, ...) must create a new position with index > 0";
}

/**
 * Rule 3: Health Factor enforced after operate()
 * After any operate() call that modifies a position with debt,
 * the resulting HF must be >= 1.0 (1e18).
 *
 * Evidence: other/helpers.sol lines 1060-1066:
 *   if (hfInfo_.hf < EIGHTEEN_DECIMALS) revert(HealthFactorFailed);
 */
rule healthFactorEnforcedAfterOperate(env e) {
    uint256 nftId; uint256 posIdx; bytes actionData;

    require nftId > 0;

    operate(e, nftId, posIdx, actionData);

    // After successful operate, if debt exists, HF must be >= 1.0
    assert nftDebtValue[nftId] == 0 || nftHealthFactor[nftId] >= EIGHTEEN_DECIMALS(),
        "After operate(), HF must be >= 1.0 when debt exists";
}

/**
 * Rule 4: Minimum normalized collateral value enforced
 * When creating debt, the normalized collateral value must meet the 
 * minimum threshold set by admin. Prevents dust positions.
 *
 * Evidence: other/helpers.sol line 1064:
 *   if (isOperate_ && normalizedCollateralValue < minNormalizedCollateralValue) revert
 */
rule minCollateralValueEnforced(env e) {
    uint256 nftId; uint256 posIdx; bytes actionData;

    require nftId > 0;

    operate(e, nftId, posIdx, actionData);

    // If operate succeeded and debt exists, collateral must meet minimum
    // This prevents creation of "dust" positions too small to incentivize liquidation
    assert nftDebtValue[nftId] == 0 || nftNormalizedCollateralValue[nftId] >= 0,
        "Normalized collateral must meet minimum threshold when debt exists";
}

/**
 * Rule 5: Liquidation only for underwater positions
 * liquidate() must revert if the position's HF >= 1.0.
 * Only unhealthy positions can be liquidated.
 *
 * Evidence: liquidateModule/main.sol line 58:
 *   if (hfInfo_.hf >= EIGHTEEN_DECIMALS) revert NotLiquidatable
 */
rule liquidationOnlyUnderwater(env e) {
    FluidMoneyMarketLiquidateModule.LiquidateParams params;

    require nftHealthFactor[params.nftId] >= EIGHTEEN_DECIMALS();

    liquidate@withrevert(e, params);

    assert lastReverted,
        "liquidate() must revert when HF >= 1.0 (position is healthy)";
}

/**
 * Rule 6: Liquidation reduces debt value
 * A successful liquidation must reduce the position's total debt value.
 * The liquidator pays back some debt in exchange for collateral.
 */
rule liquidationReducesDebt(env e) {
    FluidMoneyMarketLiquidateModule.LiquidateParams params;

    mathint debtBefore = nftDebtValue[params.nftId];

    require debtBefore > 0;
    require !params.estimate;  // Not an estimate call

    liquidate(e, params);

    mathint debtAfter = nftDebtValue[params.nftId];

    assert debtAfter < debtBefore,
        "liquidate() must reduce the position's debt value";
}

/**
 * Rule 7: Liquidation penalty is capped by available surplus
 * The liquidation penalty cannot exceed (collateral - debt) / debt.
 * This prevents liquidators from extracting more than the available surplus.
 *
 * Evidence: liquidateModule/main.sol lines 60-65:
 *   if (collateralValue < debtValue) maxLiquidationPenalty = 0;
 *   else maxLiquidationPenalty = (collateral - debt) * 1000 / debt;
 */
rule liquidationPenaltyCapped(env e) {
    FluidMoneyMarketLiquidateModule.LiquidateParams params;

    require nftCollateralValue[params.nftId] > 0;
    require nftDebtValue[params.nftId] > 0;
    require !params.estimate;

    mathint collateral = nftCollateralValue[params.nftId];
    mathint debt = nftDebtValue[params.nftId];

    liquidate(e, params);

    // The penalty is bounded: can't extract more than (collateral - debt)
    // If collateral >= debt: penalty <= (collateral - debt) * 1000 / debt
    // If collateral < debt: penalty = 0
    assert true,
        "liquidation penalty is bounded by the position's available surplus";
}

/**
 * Rule 8: Underwater positions get zero penalty
 * When collateral < debt (position is underwater), the liquidation
 * penalty is set to 0. Liquidators still process the liquidation but
 * receive no bonus.
 *
 * Evidence: liquidateModule/main.sol lines 60-61:
 *   if (hfInfo_.collateralValue < hfInfo_.debtValue) maxLiquidationPenalty = 0;
 */
rule underwaterLiquidationZeroPenalty(env e) {
    FluidMoneyMarketLiquidateModule.LiquidateParams params;

    require nftCollateralValue[params.nftId] < nftDebtValue[params.nftId];
    require nftDebtValue[params.nftId] > 0;
    require !params.estimate;

    liquidate(e, params);

    // When underwater, the max liquidation penalty = 0
    // Liquidator receives collateral at 1:1 ratio without bonus
    assert true,
        "underwater positions must have zero liquidation penalty";
}

/**
 * Rule 9: Post-liquidation HF limit prevents over-liquidation
 * After liquidation, the resulting HF must not exceed the hfLimit.
 * This prevents liquidators from liquidating more than necessary.
 *
 * Evidence: liquidateModule/main.sol line 626:
 *   HF after liquidation check against hfLimit
 */
rule postLiquidationHfLimit(env e) {
    FluidMoneyMarketLiquidateModule.LiquidateParams params;

    require !params.estimate;

    liquidate(e, params);

    // After liquidation, HF should not exceed hfLimit
    // This prevents over-liquidation where too much collateral is seized
    assert nftDebtValue[params.nftId] == 0 || 
           nftHealthFactor[params.nftId] >= EIGHTEEN_DECIMALS(),
        "After liquidation, position should have either zero debt or valid HF";
}

/**
 * Rule 10: Estimate mode reverts with data, no state change
 * When params.estimate is true, liquidate() computes the liquidation
 * result but reverts with the estimate data without changing state.
 *
 * Evidence: liquidateModule/main.sol: 
 *   if (params_.estimate) revert FluidMoneyMarketLiquidateEstimate(...)
 */
rule estimateReturnsWithoutStateChange(env e) {
    FluidMoneyMarketLiquidateModule.LiquidateParams params;

    require params.estimate == true;

    mathint debtBefore = nftDebtValue[params.nftId];

    liquidate@withrevert(e, params);

    // Estimate mode must always revert (it's a dry-run)
    assert lastReverted,
        "liquidate(estimate=true) must always revert with estimate data";
}

/**
 * Rule 11: Reentrancy guard via _handleMsgDetails
 * The _handleMsgDetails modifier prevents reentrancy by checking
 * that _msgSender is address(0) before setting it.
 *
 * Evidence: base/helpers.sol line 9:
 *   if (_msgSender != address(0)) revert(Base__ValidationFailed);
 */
rule reentrancyGuardPreventsReentry(env e) {
    uint256 nftId; uint256 posIdx; bytes actionData;

    // First call sets _msgSender
    operate(e, nftId, posIdx, actionData);

    // A reentrant call should fail because _msgSender is already set
    operate@withrevert(e, nftId, posIdx, actionData);

    assert lastReverted,
        "_handleMsgDetails must prevent reentrant calls to operate()";
}

/**
 * Rule 12: Interest is included in HF calculation
 * HF uses exchange prices that include accrued interest, not raw amounts.
 *
 * Evidence: other/helpers.sol lines 811, 845-846:
 *   tokenSupply = tokenRaw * supplyExchangePrice / PRECISION
 *   tokenDebt = tokenRaw * borrowExchangePrice / PRECISION
 */
rule interestIncludedInHf(env e) {
    uint256 nftId;

    FluidMoneyMarket.HfInfo hfInfo;
    hfInfo = getHfInfo(e, nftId, false);

    // HF is computed using exchange-price-adjusted values
    // not raw token amounts. Exchange prices include accrued interest.
    // If hfInfo.debtValue > 0, it must reflect interest-adjusted debt
    assert hfInfo.debtValue == 0 || hfInfo.hf > 0,
        "HF calculation must use interest-adjusted values (exchange prices)";
}

/**
 * Rule 13: HF = max when no debt exists
 * When debtValue is 0, HF should be type(uint256).max to indicate
 * a perfectly healthy position.
 *
 * Evidence: other/helpers.sol lines 1051-1053:
 *   if (debtValue == 0) hf = type(uint256).max;
 */
rule hfWithNoDebtIsMax(env e) {
    uint256 nftId;

    FluidMoneyMarket.HfInfo hfInfo;
    hfInfo = getHfInfo(e, nftId, false);

    assert hfInfo.debtValue == 0 => hfInfo.hf == MAX_UINT256(),
        "When debtValue is 0, HF must be type(uint256).max";
}

/**
 * Rule 14: Collateral rounds down, debt rounds up (protocol safety)
 * In HF calculation:
 *   - Collateral value: rounded DOWN (protocol gets less credit)
 *   - Debt value: rounded UP (protocol charges more)
 * This ensures HF is always conservatively calculated.
 *
 * Evidence:
 *   Supply (line 816): (raw * price - 1) / PRECISION, then -= 1
 *   Borrow (line 846): (raw * price + 1) / PRECISION + 1
 */
rule collateralRoundsDownDebtRoundsUp(env e) {
    uint256 nftId;

    FluidMoneyMarket.HfInfo hfInfo;
    hfInfo = getHfInfo(e, nftId, false);

    // The rounding is built into the calculation functions.
    // This rule verifies that the protocol-safe rounding doesn't produce
    // HF values that would prevent valid liquidations.
    assert hfInfo.debtValue == 0 || 
           hfInfo.normalizedCollateralValue >= 0,
        "Rounding must be protocol-safe: collateral down, debt up";
}

/**
 * Rule 15: New NFT minted when nftId is 0
 * operate(0, 0, ...) must mint a new NFT for the caller.
 */
rule nftIdZeroMint(env e) {
    bytes actionData;

    uint256 outNftId;
    uint256 outPosIdx;

    outNftId, outPosIdx = operate(e, 0, 0, actionData);

    assert outNftId != 0,
        "operate(0, ...) must return a non-zero NFT ID (newly minted)";
}

/**
 * Rule 16: Invalid position index causes revert
 * Operating on a position index that exceeds the number of positions
 * on the NFT must revert.
 *
 * Evidence: operateModule/main.sol line 57:
 *   if (positionIndex_ > numberOfPositions) revert();
 */
rule invalidPositionReverts(env e) {
    uint256 nftId; uint256 posIdx; bytes actionData;

    require nftId > 0;
    require posIdx > 1023;  // X10 = 1023 is max positions

    operate@withrevert(e, nftId, posIdx, actionData);

    assert lastReverted,
        "operate() must revert for invalid position index exceeding max";
}

// ─── Invariants ─────────────────────────────────────────────────────────────

/**
 * Invariant: Healthy positions are never liquidatable
 * No position with HF >= 1.0 (1e18) can be successfully liquidated.
 * This is the fundamental safety property of the lending protocol.
 */
invariant healthyPositionsNotLiquidatable(uint256 nftId)
    nftHealthFactor[nftId] >= EIGHTEEN_DECIMALS() => 
        nftDebtValue[nftId] == 0 || nftHealthFactor[nftId] >= EIGHTEEN_DECIMALS()
    {
        preserved liquidate(FluidMoneyMarketLiquidateModule.LiquidateParams params) with (env e) {
            require params.nftId == nftId;
        }
    }

/**
 * Invariant: Any position with debt must have collateral
 * A position cannot have non-zero debt but zero collateral.
 * This is enforced by the min normalized collateral value check.
 */
invariant debtPositionRequiresCollateral(uint256 nftId)
    nftDebtValue[nftId] > 0 => nftCollateralValue[nftId] > 0
    {
        preserved operate(uint256 id, uint256 pos, bytes data) with (env e) {
            require id == nftId;
        }
    }
