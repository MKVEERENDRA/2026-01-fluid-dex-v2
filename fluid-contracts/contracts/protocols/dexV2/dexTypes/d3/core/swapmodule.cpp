forge inspect contracts/protocols/dexV2/dexTypes/d3/core/swapModule.sol:FluidDexV2D3SwapModule storage

╭---------------------+---------------------------------------------------------------------------------+------+--------+-------+----------------------------------------------------------------------------------╮
| Name                | Type                                                                            | Slot | Offset | Bytes | Contract                                                                         |
+==================================================================================================================================================================================================================+
| _dexVariables       | mapping(uint256 => mapping(bytes32 => uint256))                                 | 0    | 0      | 32    | contracts/protocols/dexV2/dexTypes/d3/core/swapModule.sol:FluidDexV2D3SwapModule |
|---------------------+---------------------------------------------------------------------------------+------+--------+-------+----------------------------------------------------------------------------------|
| _dexVariables2      | mapping(uint256 => mapping(bytes32 => uint256))                                 | 1    | 0      | 32    | contracts/protocols/dexV2/dexTypes/d3/core/swapModule.sol:FluidDexV2D3SwapModule |
|---------------------+---------------------------------------------------------------------------------+------+--------+-------+----------------------------------------------------------------------------------|
| _tickBitmap         | mapping(uint256 => mapping(bytes32 => mapping(int256 => uint256)))              | 2    | 0      | 32    | contracts/protocols/dexV2/dexTypes/d3/core/swapModule.sol:FluidDexV2D3SwapModule |
|---------------------+---------------------------------------------------------------------------------+------+--------+-------+----------------------------------------------------------------------------------|
| _tickLiquidityGross | mapping(uint256 => mapping(bytes32 => mapping(int256 => uint256)))              | 3    | 0      | 32    | contracts/protocols/dexV2/dexTypes/d3/core/swapModule.sol:FluidDexV2D3SwapModule |
|---------------------+---------------------------------------------------------------------------------+------+--------+-------+----------------------------------------------------------------------------------|
| _tickData           | mapping(uint256 => mapping(bytes32 => mapping(int256 => struct TickData)))      | 4    | 0      | 32    | contracts/protocols/dexV2/dexTypes/d3/core/swapModule.sol:FluidDexV2D3SwapModule |
|---------------------+---------------------------------------------------------------------------------+------+--------+-------+----------------------------------------------------------------------------------|
| _positionData       | mapping(uint256 => mapping(bytes32 => mapping(bytes32 => struct PositionData))) | 5    | 0      | 32    | contracts/protocols/dexV2/dexTypes/d3/core/swapModule.sol:FluidDexV2D3SwapModule |
|---------------------+---------------------------------------------------------------------------------+------+--------+-------+----------------------------------------------------------------------------------|
| _tokenReserves      | mapping(uint256 => mapping(bytes32 => uint256))                                 | 6    | 0      | 32    | contracts/protocols/dexV2/dexTypes/d3/core/swapModule.sol:FluidDexV2D3SwapModule |
|---------------------+---------------------------------------------------------------------------------+------+--------+-------+----------------------------------------------------------------------------------|
| _whitelistedUsers   | mapping(uint256 => mapping(address => uint256))                                 | 7    | 0      | 32    | contracts/protocols/dexV2/dexTypes/d3/core/swapModule.sol:FluidDexV2D3SwapModule |
|---------------------+---------------------------------------------------------------------------------+------+--------+-------+----------------------------------------------------------------------------------|
| _dexKey             | mapping(uint256 => mapping(bytes32 => struct DexKey))                           | 8    | 0      | 32    | contracts/protocols/dexV2/dexTypes/d3/core/swapModule.sol:FluidDexV2D3SwapModule |
╰---------------------+---------------------------------------------------------------------------------+------+--------+-------+----------------------------------------------------------------------------------╯

…  

forge inspect contracts/protocols/dexV2/dexTypes/d3/core/swapModule.sol:FluidDexV2D3SwapModule methods

╭-------------------------------------------------------------------------------+------------╮
| Method                                                                        | Identifier |
+============================================================================================+
| swapIn(((address,address,uint24,uint24,address),bool,uint256,uint256,bytes))  | 8132635a   |
|-------------------------------------------------------------------------------+------------|
| swapOut(((address,address,uint24,uint24,address),bool,uint256,uint256,bytes)) | 4773f3df   |
╰-------------------------------------------------------------------------------+------------╯