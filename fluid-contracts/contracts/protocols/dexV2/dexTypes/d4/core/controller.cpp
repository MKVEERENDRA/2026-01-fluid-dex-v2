forge inspect contracts/protocols/dexV2/dexTypes/d4/core/controllerModule.sol storage

╭---------------------+---------------------------------------------------------------------------------+------+--------+-------+----------------------------------------------------------------------------------------------╮
| Name                | Type                                                                            | Slot | Offset | Bytes | Contract                                                                                     |
+==============================================================================================================================================================================================================================+
| _dexVariables       | mapping(uint256 => mapping(bytes32 => uint256))                                 | 0    | 0      | 32    | contracts/protocols/dexV2/dexTypes/d4/core/controllerModule.sol:FluidDexV2D4ControllerModule |
|---------------------+---------------------------------------------------------------------------------+------+--------+-------+----------------------------------------------------------------------------------------------|
| _dexVariables2      | mapping(uint256 => mapping(bytes32 => uint256))                                 | 1    | 0      | 32    | contracts/protocols/dexV2/dexTypes/d4/core/controllerModule.sol:FluidDexV2D4ControllerModule |
|---------------------+---------------------------------------------------------------------------------+------+--------+-------+----------------------------------------------------------------------------------------------|
| _tickBitmap         | mapping(uint256 => mapping(bytes32 => mapping(int256 => uint256)))              | 2    | 0      | 32    | contracts/protocols/dexV2/dexTypes/d4/core/controllerModule.sol:FluidDexV2D4ControllerModule |
|---------------------+---------------------------------------------------------------------------------+------+--------+-------+----------------------------------------------------------------------------------------------|
| _tickLiquidityGross | mapping(uint256 => mapping(bytes32 => mapping(int256 => uint256)))              | 3    | 0      | 32    | contracts/protocols/dexV2/dexTypes/d4/core/controllerModule.sol:FluidDexV2D4ControllerModule |
|---------------------+---------------------------------------------------------------------------------+------+--------+-------+----------------------------------------------------------------------------------------------|
| _tickData           | mapping(uint256 => mapping(bytes32 => mapping(int256 => struct TickData)))      | 4    | 0      | 32    | contracts/protocols/dexV2/dexTypes/d4/core/controllerModule.sol:FluidDexV2D4ControllerModule |
|---------------------+---------------------------------------------------------------------------------+------+--------+-------+----------------------------------------------------------------------------------------------|
| _positionData       | mapping(uint256 => mapping(bytes32 => mapping(bytes32 => struct PositionData))) | 5    | 0      | 32    | contracts/protocols/dexV2/dexTypes/d4/core/controllerModule.sol:FluidDexV2D4ControllerModule |
|---------------------+---------------------------------------------------------------------------------+------+--------+-------+----------------------------------------------------------------------------------------------|
| _tokenReserves      | mapping(uint256 => mapping(bytes32 => uint256))                                 | 6    | 0      | 32    | contracts/protocols/dexV2/dexTypes/d4/core/controllerModule.sol:FluidDexV2D4ControllerModule |
|---------------------+---------------------------------------------------------------------------------+------+--------+-------+----------------------------------------------------------------------------------------------|
| _whitelistedUsers   | mapping(uint256 => mapping(address => uint256))                                 | 7    | 0      | 32    | contracts/protocols/dexV2/dexTypes/d4/core/controllerModule.sol:FluidDexV2D4ControllerModule |
|---------------------+---------------------------------------------------------------------------------+------+--------+-------+----------------------------------------------------------------------------------------------|
| _dexKey             | mapping(uint256 => mapping(bytes32 => struct DexKey))                           | 8    | 0      | 32    | contracts/protocols/dexV2/dexTypes/d4/core/controllerModule.sol:FluidDexV2D4ControllerModule |
╰---------------------+---------------------------------------------------------------------------------+------+--------+-------+----------------------------------------------------------------------------------------------╯

…          

forge inspect contracts/protocols/dexV2/dexTypes/d4/core/controllerModule.sol methods

╭--------------------------------------------------------------------------------------------+------------╮
| Method                                                                                     | Identifier |
+=========================================================================================================+
| updateFeeVersion0((address,address,uint24,uint24,address),uint256)                         | 777da16d   |
|--------------------------------------------------------------------------------------------+------------|
| updateFeeVersion1((address,address,uint24,uint24,address),uint256,uint256,uint256,uint256) | 40531e04   |
|--------------------------------------------------------------------------------------------+------------|
| updateFetchDynamicFeeFlag((address,address,uint24,uint24,address),bool)                    | ae83e1d4   |
╰--------------------------------------------------------------------------------------------+------------╯

…    

