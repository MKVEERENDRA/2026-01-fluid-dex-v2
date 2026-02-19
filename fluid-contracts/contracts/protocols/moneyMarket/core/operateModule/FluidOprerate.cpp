forge inspect contracts/protocols/moneyMarket/core/operateModule/main.sol storage

╭-------------------------------------------+---------------------------------------------------------------------+------+--------+-------+-------------------------------------------------------------------------------------------╮
| Name                                      | Type                                                                | Slot | Offset | Bytes | Contract                                                                                  |
+=====================================================================================================================================================================================================================================+
| _isAuth                                   | mapping(address => uint256)                                         | 0    | 0      | 32    | contracts/protocols/moneyMarket/core/operateModule/main.sol:FluidMoneyMarketOperateModule |
|-------------------------------------------+---------------------------------------------------------------------+------+--------+-------+-------------------------------------------------------------------------------------------|
| _moneyMarketVariables                     | uint256                                                             | 1    | 0      | 32    | contracts/protocols/moneyMarket/core/operateModule/main.sol:FluidMoneyMarketOperateModule |
|-------------------------------------------+---------------------------------------------------------------------+------+--------+-------+-------------------------------------------------------------------------------------------|
| _nftConfigs                               | mapping(uint256 => uint256)                                         | 2    | 0      | 32    | contracts/protocols/moneyMarket/core/operateModule/main.sol:FluidMoneyMarketOperateModule |
|-------------------------------------------+---------------------------------------------------------------------+------+--------+-------+-------------------------------------------------------------------------------------------|
| _nftOwnerConfig                           | mapping(address => mapping(uint256 => uint256))                     | 3    | 0      | 32    | contracts/protocols/moneyMarket/core/operateModule/main.sol:FluidMoneyMarketOperateModule |
|-------------------------------------------+---------------------------------------------------------------------+------+--------+-------+-------------------------------------------------------------------------------------------|
| _nftApproved                              | mapping(uint256 => address)                                         | 4    | 0      | 32    | contracts/protocols/moneyMarket/core/operateModule/main.sol:FluidMoneyMarketOperateModule |
|-------------------------------------------+---------------------------------------------------------------------+------+--------+-------+-------------------------------------------------------------------------------------------|
| _nftApprovedForAll                        | mapping(address => mapping(address => bool))                        | 5    | 0      | 32    | contracts/protocols/moneyMarket/core/operateModule/main.sol:FluidMoneyMarketOperateModule |
|-------------------------------------------+---------------------------------------------------------------------+------+--------+-------+-------------------------------------------------------------------------------------------|
| _tokenConfigs                             | mapping(uint256 => mapping(uint256 => uint256))                     | 6    | 0      | 32    | contracts/protocols/moneyMarket/core/operateModule/main.sol:FluidMoneyMarketOperateModule |
|-------------------------------------------+---------------------------------------------------------------------+------+--------+-------+-------------------------------------------------------------------------------------------|
| _positionCapConfigs                       | mapping(bytes32 => uint256)                                         | 7    | 0      | 32    | contracts/protocols/moneyMarket/core/operateModule/main.sol:FluidMoneyMarketOperateModule |
|-------------------------------------------+---------------------------------------------------------------------+------+--------+-------+-------------------------------------------------------------------------------------------|
| _defaultPermissionlessDexCapConfigs       | mapping(uint256 => mapping(address => mapping(address => uint256))) | 8    | 0      | 32    | contracts/protocols/moneyMarket/core/operateModule/main.sol:FluidMoneyMarketOperateModule |
|-------------------------------------------+---------------------------------------------------------------------+------+--------+-------+-------------------------------------------------------------------------------------------|
| _globalDefaultPermissionlessDexCapConfigs | mapping(uint256 => uint256)                                         | 9    | 0      | 32    | contracts/protocols/moneyMarket/core/operateModule/main.sol:FluidMoneyMarketOperateModule |
|-------------------------------------------+---------------------------------------------------------------------+------+--------+-------+-------------------------------------------------------------------------------------------|
| _isolatedCapConfigs                       | mapping(uint256 => mapping(uint256 => uint256))                     | 10   | 0      | 32    | contracts/protocols/moneyMarket/core/operateModule/main.sol:FluidMoneyMarketOperateModule |
|-------------------------------------------+---------------------------------------------------------------------+------+--------+-------+-------------------------------------------------------------------------------------------|
| _emodeMap                                 | mapping(uint256 => mapping(uint256 => uint256))                     | 11   | 0      | 32    | contracts/protocols/moneyMarket/core/operateModule/main.sol:FluidMoneyMarketOperateModule |
|-------------------------------------------+---------------------------------------------------------------------+------+--------+-------+-------------------------------------------------------------------------------------------|
| _positionData                             | mapping(uint256 => mapping(uint256 => uint256))                     | 12   | 0      | 32    | contracts/protocols/moneyMarket/core/operateModule/main.sol:FluidMoneyMarketOperateModule |
|-------------------------------------------+---------------------------------------------------------------------+------+--------+-------+-------------------------------------------------------------------------------------------|
| _positionFeeStored                        | mapping(uint256 => mapping(bytes32 => mapping(bytes32 => uint256))) | 13   | 0      | 32    | contracts/protocols/moneyMarket/core/operateModule/main.sol:FluidMoneyMarketOperateModule |
|-------------------------------------------+---------------------------------------------------------------------+------+--------+-------+-------------------------------------------------------------------------------------------|
| _tokenIndex                               | mapping(address => uint256)                                         | 14   | 0      | 32    | contracts/protocols/moneyMarket/core/operateModule/main.sol:FluidMoneyMarketOperateModule |
|-------------------------------------------+---------------------------------------------------------------------+------+--------+-------+-------------------------------------------------------------------------------------------|
| _d3PermissionedDexesList                  | struct DexKey[]                                                     | 15   | 0      | 32    | contracts/protocols/moneyMarket/core/operateModule/main.sol:FluidMoneyMarketOperateModule |
|-------------------------------------------+---------------------------------------------------------------------+------+--------+-------+-------------------------------------------------------------------------------------------|
| _d4PermissionedDexesList                  | struct DexKey[]                                                     | 16   | 0      | 32    | contracts/protocols/moneyMarket/core/operateModule/main.sol:FluidMoneyMarketOperateModule |
|-------------------------------------------+---------------------------------------------------------------------+------+--------+-------+-------------------------------------------------------------------------------------------|
| _isolatedTokenToWhitelistedDebtTokens     | mapping(address => address[])                                       | 17   | 0      | 32    | contracts/protocols/moneyMarket/core/operateModule/main.sol:FluidMoneyMarketOperateModule |
╰-------------------------------------------+---------------------------------------------------------------------+------+--------+-------+-------------------------------------------------------------------------------------------╯

…    

forge inspect contracts/protocols/moneyMarket/core/operateModule/main.sol methods

╭--------------------------------+------------╮
| Method                         | Identifier |
+=============================================+
| operate(uint256,uint256,bytes) | bfa5a352   |
╰--------------------------------+------------╯

…         