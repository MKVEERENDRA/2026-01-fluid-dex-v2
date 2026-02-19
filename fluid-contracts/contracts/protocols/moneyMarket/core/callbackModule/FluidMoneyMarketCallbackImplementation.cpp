forge inspect contracts/protocols/moneyMarket/core/callbackModule/main.sol methods

╭-------------------------------+------------╮
| Method                        | Identifier |
+============================================+
| startOperationCallback(bytes) | 39bc9bd5   |
╰-------------------------------+------------╯

…       

…                                                                     MEM: 70.4% | 5/7GB    17:15 
  forge inspect contracts/protocols/moneyMarket/core/callbackModule/main.sol:FluidMoneyMarketCallbackImplementation storage

╭-------------------------------------------+---------------------------------------------------------------------+------+--------+-------+-----------------------------------------------------------------------------------------------------╮
| Name                                      | Type                                                                | Slot | Offset | Bytes | Contract                                                                                            |
+===============================================================================================================================================================================================================================================+
| _isAuth                                   | mapping(address => uint256)                                         | 0    | 0      | 32    | contracts/protocols/moneyMarket/core/callbackModule/main.sol:FluidMoneyMarketCallbackImplementation |
|-------------------------------------------+---------------------------------------------------------------------+------+--------+-------+-----------------------------------------------------------------------------------------------------|
| _moneyMarketVariables                     | uint256                                                             | 1    | 0      | 32    | contracts/protocols/moneyMarket/core/callbackModule/main.sol:FluidMoneyMarketCallbackImplementation |
|-------------------------------------------+---------------------------------------------------------------------+------+--------+-------+-----------------------------------------------------------------------------------------------------|
| _nftConfigs                               | mapping(uint256 => uint256)                                         | 2    | 0      | 32    | contracts/protocols/moneyMarket/core/callbackModule/main.sol:FluidMoneyMarketCallbackImplementation |
|-------------------------------------------+---------------------------------------------------------------------+------+--------+-------+-----------------------------------------------------------------------------------------------------|
| _nftOwnerConfig                           | mapping(address => mapping(uint256 => uint256))                     | 3    | 0      | 32    | contracts/protocols/moneyMarket/core/callbackModule/main.sol:FluidMoneyMarketCallbackImplementation |
|-------------------------------------------+---------------------------------------------------------------------+------+--------+-------+-----------------------------------------------------------------------------------------------------|
| _nftApproved                              | mapping(uint256 => address)                                         | 4    | 0      | 32    | contracts/protocols/moneyMarket/core/callbackModule/main.sol:FluidMoneyMarketCallbackImplementation |
|-------------------------------------------+---------------------------------------------------------------------+------+--------+-------+-----------------------------------------------------------------------------------------------------|
| _nftApprovedForAll                        | mapping(address => mapping(address => bool))                        | 5    | 0      | 32    | contracts/protocols/moneyMarket/core/callbackModule/main.sol:FluidMoneyMarketCallbackImplementation |
|-------------------------------------------+---------------------------------------------------------------------+------+--------+-------+-----------------------------------------------------------------------------------------------------|
| _tokenConfigs                             | mapping(uint256 => mapping(uint256 => uint256))                     | 6    | 0      | 32    | contracts/protocols/moneyMarket/core/callbackModule/main.sol:FluidMoneyMarketCallbackImplementation |
|-------------------------------------------+---------------------------------------------------------------------+------+--------+-------+-----------------------------------------------------------------------------------------------------|
| _positionCapConfigs                       | mapping(bytes32 => uint256)                                         | 7    | 0      | 32    | contracts/protocols/moneyMarket/core/callbackModule/main.sol:FluidMoneyMarketCallbackImplementation |
|-------------------------------------------+---------------------------------------------------------------------+------+--------+-------+-----------------------------------------------------------------------------------------------------|
| _defaultPermissionlessDexCapConfigs       | mapping(uint256 => mapping(address => mapping(address => uint256))) | 8    | 0      | 32    | contracts/protocols/moneyMarket/core/callbackModule/main.sol:FluidMoneyMarketCallbackImplementation |
|-------------------------------------------+---------------------------------------------------------------------+------+--------+-------+-----------------------------------------------------------------------------------------------------|
| _globalDefaultPermissionlessDexCapConfigs | mapping(uint256 => uint256)                                         | 9    | 0      | 32    | contracts/protocols/moneyMarket/core/callbackModule/main.sol:FluidMoneyMarketCallbackImplementation |
|-------------------------------------------+---------------------------------------------------------------------+------+--------+-------+-----------------------------------------------------------------------------------------------------|
| _isolatedCapConfigs                       | mapping(uint256 => mapping(uint256 => uint256))                     | 10   | 0      | 32    | contracts/protocols/moneyMarket/core/callbackModule/main.sol:FluidMoneyMarketCallbackImplementation |
|-------------------------------------------+---------------------------------------------------------------------+------+--------+-------+-----------------------------------------------------------------------------------------------------|
| _emodeMap                                 | mapping(uint256 => mapping(uint256 => uint256))                     | 11   | 0      | 32    | contracts/protocols/moneyMarket/core/callbackModule/main.sol:FluidMoneyMarketCallbackImplementation |
|-------------------------------------------+---------------------------------------------------------------------+------+--------+-------+-----------------------------------------------------------------------------------------------------|
| _positionData                             | mapping(uint256 => mapping(uint256 => uint256))                     | 12   | 0      | 32    | contracts/protocols/moneyMarket/core/callbackModule/main.sol:FluidMoneyMarketCallbackImplementation |
|-------------------------------------------+---------------------------------------------------------------------+------+--------+-------+-----------------------------------------------------------------------------------------------------|
| _positionFeeStored                        | mapping(uint256 => mapping(bytes32 => mapping(bytes32 => uint256))) | 13   | 0      | 32    | contracts/protocols/moneyMarket/core/callbackModule/main.sol:FluidMoneyMarketCallbackImplementation |
|-------------------------------------------+---------------------------------------------------------------------+------+--------+-------+-----------------------------------------------------------------------------------------------------|
| _tokenIndex                               | mapping(address => uint256)                                         | 14   | 0      | 32    | contracts/protocols/moneyMarket/core/callbackModule/main.sol:FluidMoneyMarketCallbackImplementation |
|-------------------------------------------+---------------------------------------------------------------------+------+--------+-------+-----------------------------------------------------------------------------------------------------|
| _d3PermissionedDexesList                  | struct DexKey[]                                                     | 15   | 0      | 32    | contracts/protocols/moneyMarket/core/callbackModule/main.sol:FluidMoneyMarketCallbackImplementation |
|-------------------------------------------+---------------------------------------------------------------------+------+--------+-------+-----------------------------------------------------------------------------------------------------|
| _d4PermissionedDexesList                  | struct DexKey[]                                                     | 16   | 0      | 32    | contracts/protocols/moneyMarket/core/callbackModule/main.sol:FluidMoneyMarketCallbackImplementation |
|-------------------------------------------+---------------------------------------------------------------------+------+--------+-------+-----------------------------------------------------------------------------------------------------|
| _isolatedTokenToWhitelistedDebtTokens     | mapping(address => address[])                                       | 17   | 0      | 32    | contracts/protocols/moneyMarket/core/callbackModule/main.sol:FluidMoneyMarketCallbackImplementation |
╰-------------------------------------------+---------------------------------------------------------------------+------+--------+-------+-----------------------------------------------------------------------------------------------------╯