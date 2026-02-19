# Money Market Test – ASCII Flow Diagrams

**Source:** `test/foundry/moneyMarket/main.sol` (comments copied, not moved)

---

## Convention

// ========== ASCII FLOW CONVENTION ==========
    // Single actor tests: Alice = address(this) (test contract).
    // Two-actor tests: Alice, Bob = distinct addresses; arrows show who calls which contract.

## testSetup

/*
     * FLOW (Actor: test contract - no user actions, verification only)
     *   (this)             Liquidity, DexV2, MoneyMarket
     *     |                     |
     *     | assert addresses    |
     *     | (setup verification)|
     */

---

## testListEth

/*
     * FLOW (Actor: Admin/setUp - ETH already listed)
     *   (setup)           MoneyMarket
     *     |                     |
     *     | listToken(ETH)      |
     *     | (done in setUp)     |
     */

---

## testSupplyEth

/*
     * FLOW (Actor: Alice = address(this))
     *   Alice              MoneyMarket
     *     |                     |
     *     | Supply 1 ETH        |
     *     | type-1 normal       |
     *     | operate(0,0,data)  |
     *     |-------------------->|
     *     | (nftId, posIdx)     |
     *     |<--------------------|
     */

---

## testListUSDC

/*
     * FLOW (Actor: Alice = address(this) via _listUSDC)
     *   Alice              MoneyMarket
     *     |                     |
     *     | listToken(USDC)     |
     *     |-------------------->|
     *     | updateSupplyCap     |
     *     | updateDebtCap       |
     *     |<--------------------|
     */

---

## testSupplyUSDC

/*
     * FLOW (Actor: Alice = address(this))
     *   Alice              MoneyMarket
     *     |                     |
     *     | approve(USDC)       |
     *     | Supply 100 USDC     |
     *     | type-1 normal       |
     *     | operate(0,0,data)   |
     *     |-------------------->|
     *     | (nftId, posIdx)     |
     *     |<--------------------|
     */

---

## testSupplyAddWithdrawEth

/*
     * FLOW (Actor: Alice = address(this))
     *   Alice              MoneyMarket
     *     |                     |
     *     | 1. Supply 1 ETH type-1 operate(0,0)   ->|
     *     | 2. Add 0.5 ETH       operate(nft,1)   ->|
     *     | 3. Withdraw 0.3 ETH operate(nft,1)    ->|
     *     | 4. Withdraw all     operate(nft,1)    ->|
     *     |<----------------------------------------|
     */

---

## testSupplyBothToSameNFT

/*
     * FLOW (Actor: Alice = address(this))
     *   Alice              MoneyMarket
     *     |                     |
     *     | 1. Supply 1 ETH type-1 operate(0,0)  ->|
     *     | 2. Supply 100 USDC   operate(nft,0)  ->|
     *     |    (new position on same NFT)        ->|
     *     |<----------------------------------------|
     */

---

## testSupplyAddWithdrawUSDC

/*
     * FLOW (Actor: Alice = address(this))
     *   Alice              MoneyMarket
     *     |                     |
     *     | 1. Supply 100 USDC type-1 operate(0,0) ->|
     *     | 2. Add 50 USDC      operate(nft,1)     ->|
     *     | 3. Withdraw 30 USDC operate(nft,1)     ->|
     *     | 4. Withdraw all     operate(nft,1)     ->|
     *     |<------------------------------------------|
     */

---

## testSupplyCapEnforcement

/*
     * FLOW (Actor: Alice = address(this))
     *   Alice              MoneyMarket
     *     |                     |
     *     | operate(0,0,1001 ETH) REVERT (over cap)
     *     |-------------------->X
     */

---

## testSupplyCapEnforcementUSDC

/*
     * FLOW (Actor: Alice = address(this))
     *   Alice              MoneyMarket
     *     |                     |
     *     | operate(0,0,1M+1 USDC) REVERT (over cap)
     *     |-------------------->X
     */

---

## testMaxPositionsPerNFTEnforcement

/*
     * FLOW (Actor: Alice = address(this))
     *   Alice              MoneyMarket
     *     |                     |
     *     | 1. updateMaxPositions(1)  ->|
     *     | 2. Supply ETH operate(0,0) ->|  OK
     *     | 3. Supply USDC operate(nft,0) ->| REVERT (max positions=1)
     *     |-------------------->X
     */

---

## testSupplyDisabledCollateralClass

/*
     * FLOW (Actor: Alice = address(this))
     *   Alice              MoneyMarket
     *     |                     |
     *     | listToken(USDC, collateralClass=0) ->|
     *     | operate(0,0, supply 100 USDC)  REVERT (collateral not enabled)
     *     |-------------------->X
     */

---

## testNFTFunctionality

/*
     * FLOW (Actors: Alice, Bob)
     *   Alice                  Bob                 MoneyMarket
     *     |                      |                       |
     *     | Supply 1 ETH type-1   |                       |
     *     | operate(0,0) ------->|                       |
     *     |                      | Supply 2 ETH type-1   |
     *     |                      | operate(0,0) ------->|
     *     | approve(Bob)         |                       |
     *     |-------------------->|                       |
     *     |                      | transferFrom(Alice,Bob,nft1)
     *     |                      |--------------------->|
     *     |                      | setApprovalForAll(Alice)
     *     |                      |--------------------->|
     *     | transferFrom(Bob,Alice,nft2)                 |
     *     |--------------------->|                      |
     *     |                      | transferFrom(Bob,Alice,nft1)
     *     |                      |--------------------->|
     *     |                      | setApprovalForAll(Alice,false)
     *     |                      | operate(0,0) new NFT  |
     *     |                      |--------------------->|
     *     | transferFrom(Bob,Alice,nft) REVERT (no approval)
     *     |--------------------->X
     */

---

## testBorrowAndPayback

/*
     * FLOW (Actor: Alice = address(this))
     *   Alice              MoneyMarket
     *     |                     |
     *     | 1. Supply 1 ETH type-1 operate(0,0)     ->|
     *     | 2. Borrow 1000 USDC  operate(nft,0)    ->|
     *     | 3. Borrow 500 more   operate(nft,2)    ->|
     *     | 4. Payback 700 USDC  operate(nft,2)    ->|
     *     | 5. Payback all       operate(nft,2)    ->|
     *     |<------------------------------------------|
     */

---

## testBorrowFailsIfCollateralTooSmall

/*
     * FLOW (Actor: Alice = address(this))
     *   Alice              MoneyMarket
     *     |                     |
     *     | Supply 0.001 ETH type-1 operate(0,0) ->|
     *     | Borrow 1 USDC operate(nft,1)  REVERT (collateral < min)
     *     |-------------------->X
     */

---

## testWithdrawFailsIfCollateralBecomesTooSmall

/*
     * FLOW (Actor: Alice = address(this))
     *   Alice              MoneyMarket
     *     |                     |
     *     | 1. Supply 0.375 ETH type-1 operate(0,0) ->|
     *     | 2. Borrow 200 USDC   operate(nft,0)     ->|
     *     | 3. Withdraw $501 ETH operate(nft,1) REVERT (collateral < min)
     *     |-------------------->X
     */

---

## testLiquidation

/*
     * FLOW (Actors: Alice = address(this) position owner, Bob = liquidator)
     *   Alice                  Bob                 MoneyMarket    Oracle
     *     |                      |                       |            |
     *     | Supply 1 ETH type-1  |                       |            |
     *     | operate(0,0) ------->|                       |            |
     *     | Borrow 2600 USDC     |                       |            |
     *     | operate(nft,0) ----->|                       |            |
     *     |                      |                       | setPrice(ETH,$3k)
     *     |                      |                       |<-----------|
     *     |                      | liquidate(nft, payback 600 USDC, withdraw ETH)
     *     |                      |--------------------->|
     *     |                      |<---------------------| (ETH to Bob)
     */

---

## testSupplyD3PositionAsCollateral

/*
     * FLOW (Actor: Alice = address(this))
     *   Alice              DexV2                MoneyMarket
     *     |                   |                       |
     *     | startOperation(initD3) ->|                |
     *     | operate(D3, init) ->|                     |
     *     | _listUSDC()        |                     |
     *     | updateD3PositionCap|--------------------->|
     *     | operate(0,0, D3 position 2k USDC+0.5 ETH) |
     *     |----------------------------------------->|
     */

---

## testD3PositionBasic

/*
     * FLOW (Actor: Alice = address(this))
     *   Alice              MoneyMarket             DexV2
     *     |                     |                     |
     *     | _setupD3Pool (init, listUSDC, caps)      |
     *     | operate(0,0, D3 deposit) --------------->|
     *     | operate(nft,pos, D3 withdraw full) ----->|
     */

---

## testD3PositionWithBorrow

/*
     * FLOW (Actor: Alice = address(this))
     *   Alice              MoneyMarket
     *     |                     |
     *     | D3 deposit ->| Borrow USDC ->| Payback full ->| D3 withdraw full ->|
     */

---

## testD3PositionWithFees

/*
     * FLOW (Actor: Alice = address(this))
     *   Alice              MoneyMarket             DexV2
     *     |                     |                     |
     *     | D3 deposit, deposit more ->| Swaps (fees) ->| Collect fees ->|
     *     | D3 partial withdraw ->| Swaps ->| D3 full withdraw (fees remain) ->|
     *     | Collect fees (position deleted) ->|
     */

---

## testD3PositionLiquidationBasic

/*
     * FLOW (Actors: Alice = address(this), Bob = liquidator)
     *   Alice                  Bob                 MoneyMarket    Oracle
     *     |                      |                       |            |
     *     | Deposit D3, Borrow USDC ->|                   |            |
     *     |                      |                       | setPrice(ETH down)
     *     |                      | liquidate(nft, payback, withdraw D3) ->|
     */

---

## testD3PositionLiquidationWithFees

/*
     * FLOW (Actors: Alice, Bob) Same as D3 liquidation basic + fees before borrow; Bob liquidates; Alice collects fees after
     *   Alice                  Bob                 MoneyMarket    Oracle
     *     | D3 deposit, swaps   |                       |            |
     *     | Borrow USDC ->|     |                       | setPrice   |
     *     |                      | liquidate ->|          |            |
     *     |                      |             |<---------|            |
     *     | (restore price)     |             | collect fees ->|    |
     */

---

## testD3PositionLiquidationFeesOnly

/*
     * FLOW (Actors: Alice, Bob) D3 with fees only as collateral; borrow against fees; oracle move; Bob liquidates
     *   Alice                  Bob                 MoneyMarket    Oracle
     *     | D3 deposit, swaps   |                       |            |
     *     | D3 withdraw full (fees remain) ->|           | setPrice  |
     *     | Borrow USDC (fees collateral) ->|           | setPrice  |
     *     |                      | liquidate ->|          |            |
     */

---

## testD4PositionWithBorrow

/*
     * FLOW (Actor: Alice = address(this))
     *   Alice              MoneyMarket             DexV2
     *     |                     |                     |
     *     | operate(0,0, supply 10k USDC) ---------->|
     *     | operate(nft,0, D4 borrow 2k USDC+0.5 ETH)->|
     *     | operate(nft,pos, D4 payback) ----------->|
     *     | operate(nft,1, withdraw all USDC) ------>|
     */

---

## testD4PositionWithFees

/*
     * FLOW (Actor: Alice = address(this))
     *   Alice              MoneyMarket             DexV2
     *     | Supply USDC ->| D4 borrow, borrow more ->| Swaps (fees) ->|
     *     | Collect fees ->| Swaps ->| Partial D4 payback ->| Swaps ->|
     *     | D4 payback full (fees remain) ->| Collect fees (position delete) ->| Withdraw USDC ->|
     */

---

## testD4PositionLiquidationBasic

/*
     * FLOW (Actors: Alice = address(this), Bob = liquidator)
     *   Alice                  Bob                 MoneyMarket    Oracle
     *     |                      |                       |            |
     *     | Supply USDC, Borrow D4 ->|                    |            |
     *     |                      |                       | setPrice(ETH up)
     *     |                      | liquidate(nft, D4 payback, withdraw USDC) ->|
     */

---

## testD4PositionLiquidationWithFees

/*
     * FLOW (Actors: Alice, Bob) USDC + D4 borrow; swaps for fees; oracle; Bob liquidates D4
     *   Alice                  Bob                 MoneyMarket    Oracle
     *     | Supply USDC, D4 borrow, swaps ->|        |            |
     *     |                      |                       | setPrice(ETH up)
     *     |                      | liquidate D4 ->|       |            |
     */

---

## testD4PositionLiquidationFeesOnly

/*
     * FLOW (Actors: Alice, Bob) USDC + D4; payback D4 (fees remain); withdraw USDC; borrow vs fees; oracle; Bob liquidates
     *   Alice                  Bob                 MoneyMarket    Oracle
     *     | Supply USDC, D4 borrow, swap ->|         |            |
     *     | D4 payback full, withdraw USDC ->|      | setPrice   |
     *     | Borrow USDC (fees collateral) ->|       | setPrice   |
     *     |                      | liquidate normal borrow ->|   |
     */

---

## testIsolatedCollateral_Part1_BasicRules

/*
     * FLOW (Actor: Alice = address(this))
     *   Alice              MoneyMarket
     *     |                     |
     *     | Supply ETH, Borrow USDC, Supply DAI (isolated) ->|
     *     | Supply USDT REVERT (already isolated with DAI) ->X
     *     | Borrow D4 REVERT (no D4 in isolated) ->X
     *     | Supply more DAI ->| Borrow excess USDC REVERT ->X
     */

---

## testIsolatedCollateral_Part2_CrossNFTCaps

/*
     * FLOW (Actor: Alice = address(this)) Two NFTs with same isolated (DAI); cross-NFT debt cap
     *   Alice              MoneyMarket
     *     | NFT1: ETH+DAI, borrow 5k USDC ->|
     *     | NFT2: DAI only ->| Borrow 6k USDC REVERT (total cap) ->X
     *     | Payback NFT1 ->| NFT2 borrow 6k USDC ->| Withdraw DAI from NFT1 ->|
     */

---

## testEmodeBasic

/*
     * FLOW (Actor: Alice = address(this))
     *   Alice              MoneyMarket
     *     |                     |
     *     | _listEmode(ETH 90% CF, debt=USDC) (admin) ->|
     *     | Supply 1 ETH operate(0,0) ->|
     *     | Borrow 3000 USDC operate(nft,0) ->|
     *     | Borrow 500 more REVERT (80% CF) ->X
     *     | changeEmode(nft, emode1) ->|
     *     | Borrow 500 more operate(nft,2) ->|
     */

---

## testEmodeDebtRestrictions

/*
     * FLOW (Actor: Alice = address(this))
     *   Alice              MoneyMarket
     *     | _listEmode(ETH 90% CF, debt=USDC only) ->|
     *     | Supply ETH, changeEmode ->| Borrow DAI REVERT ->X
     *     | Borrow USDC ->|
     */

---

## testEmodeD4DebtRestrictions

/*
     * FLOW (Actor: Alice = address(this))
     *   Alice              MoneyMarket
     *     | Emode1: debt=USDC only ->| Supply USDC, changeEmode ->|
     *     | D4 borrow REVERT (ETH not in debt list) ->X
     *     | Emode2: debt=USDC+ETH ->| changeEmode ->| D4 borrow ->|
     */

---

## testEmodeChangeDebtTokenRestrictions

/*
     * FLOW (Actor: Alice = address(this))
     *   Alice              MoneyMarket
     *     | Emode1 (USDC+DAI debt), Emode2 (USDC only) ->|
     *     | Supply ETH, emode1, borrow USDC+DAI ->|
     *     | changeEmode(emode2) REVERT (DAI debt) ->X
     *     | Payback DAI ->| changeEmode(emode2) ->|
     */

---

## testEmodeChangeClassMismatch

/*
     * FLOW (Actor: Alice = address(this))
     *   Alice              MoneyMarket
     *     | Emode1 (ETH class 1), Emode2 (ETH class 2) ->|
     *     | Supply ETH, changeEmode(emode1) ->|
     *     | changeEmode(emode2) REVERT (collateral class mismatch) ->X
     */

---

## testEmodeChangeD3ClassMismatch

/*
     * FLOW (Actor: Alice = address(this))
     *   Alice              MoneyMarket
     *     | Emode1 (ETH+USDC class 1), Emode2 (USDC class 2) ->|
     *     | D3 deposit, changeEmode(emode1) ->|
     *     | changeEmode(emode2) REVERT (D3 USDC class mismatch) ->X
     */

---

## testEmodeChangeD4ClassMismatch

/*
     * FLOW (Actor: Alice = address(this))
     *   Alice              MoneyMarket
     *     | Emode1 (ETH+USDC class 1), Emode2 (ETH debt class 2) ->|
     *     | Supply USDC, emode1, D4 borrow ->|
     *     | changeEmode(emode2) REVERT (D4 ETH debt class mismatch) ->X
     */

---

## testEmodeChangeHealthFactorFails

/*
     * FLOW (Actor: Alice = address(this))
     *   Alice              MoneyMarket
     *     | Emode1 (90% CF), Emode2 (70% CF) ->|
     *     | Supply ETH, emode1, borrow $3500 ->|
     *     | changeEmode(emode2) REVERT (HF < 1) ->X
     *     | Payback $1000 ->| changeEmode(emode2) ->|
     */

---

## testPermissionlessD3WithGlobalDefaultCaps

/*
     * FLOW (Actor: Alice = address(this))
     *   Alice              MoneyMarket             DexV2
     *     |                     |                     |
     *     | _listTokensAsPermissionless (USDC, DAI) ->|
     *     | startOperation(init D3 DAI/USDC) -------->|
     *     | updateD3GlobalDefaultPermissionlessDexCap ->|
     *     | operate(0,0, D3 position DAI+USDC) ------>|
     */

---

## testPermissionlessD3WithTokenPairDefaultCaps

/*
     * FLOW (Actor: Alice = address(this))
     *   Alice              MoneyMarket
     *     | _listTokensAsPermissionless, init D3 DAI/USDC ->|
     *     | updateD3DefaultPermissionlessDexCap(DAI,USDC) ->|
     *     | operate(0,0, D3 200 DAI+200 USDC) ->|
     */

---

## testPermissionlessD4WithGlobalDefaultCaps

/*
     * FLOW (Actor: Alice = address(this))
     *   Alice              MoneyMarket             DexV2
     *     |                     |                     |
     *     | _listTokensAsPermissionless, _setupD4PoolWithoutCaps
     *     | updateD4GlobalDefaultPermissionlessDexCap ->|
     *     | operate(0,0, supply ETH) ->|
     *     | operate(nft,0, D4 borrow DAI+USDC) ------>|
     */

---

## testPermissionlessD4WithTokenPairDefaultCaps

/*
     * FLOW (Actor: Alice = address(this))
     *   Alice              MoneyMarket
     *     | _listTokensAsPermissionless, _setupD4PoolWithoutCaps ->|
     *     | updateD4DefaultPermissionlessDexCap(DAI,USDC) ->|
     *     | Supply ETH ->| operate(nft,0, D4 borrow 200 DAI+200 USDC) ->|
     */

---

## testPermissionlessD3FallbackPriority

/*
     * FLOW (Actor: Alice = address(this))
     *   Alice              MoneyMarket
     *     | Global + token-pair default caps set (token-pair narrower) ->|
     *     | operate(0,0, D3 within range) ->| OK
     *     | operate(0,0, D3 outside token-pair range) REVERT ->X
     */

---

## testPermissionlessD3FailsWithoutDefaults

/*
     * FLOW (Actor: Alice = address(this))
     *   Alice              MoneyMarket
     *     |                     |
     *     | No global/token-pair caps set
     *     | operate(0,0, D3 position) REVERT
     *     |-------------------->X
     */

---

## testPermissionlessD4FailsWithoutDefaults

/*
     * FLOW (Actor: Alice = address(this))
     *   Alice              MoneyMarket
     *     | _setupD4PoolWithoutCaps, no default caps ->|
     *     | Supply ETH ->| operate(nft,0, D4 position) REVERT ->X
     */

---

## testNonPermissionlessDexFailsWithoutPositionCap

/*
     * FLOW (Actor: Alice = address(this))
     *   Alice              MoneyMarket
     *     |                     |
     *     | USDC permissioned, no updateD3PositionCap
     *     | operate(0,0, D3 USDC/ETH) REVERT
     *     |-------------------->X
     */

---
