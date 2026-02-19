├─ type: SourceUnit
└─ children
   ├─ 0
   │  ├─ type: PragmaDirective
   │  ├─ name: solidity
   │  └─ value: 0.8.29
   ├─ 1
   │  ├─ type: ImportDirective
   │  ├─ path: ./adminModule.sol
   │  ├─ pathLiteral
   │  │  ├─ type: StringLiteral
   │  │  ├─ value: ./adminModule.sol
   │  │  ├─ parts
   │  │  │  └─ 0: ./adminModule.sol
   │  │  └─ isUnicode
   │  │     └─ 0: false
   │  ├─ unitAlias
   │  ├─ unitAliasIdentifier
   │  ├─ symbolAliases
   │  └─ symbolAliasesIdentifiers
   └─ 2
      ├─ type: ContractDefinition
      ├─ name: FluidDexV2
      ├─ baseContracts
      │  └─ 0
      │     ├─ type: InheritanceSpecifier
      │     ├─ baseName
      │     │  ├─ type: UserDefinedTypeName
      │     │  └─ namePath: DexV2AdminModule
      │     └─ arguments
      ├─ subNodes
      │  ├─ 0
      │  │  ├─ type: FunctionDefinition
      │  │  ├─ name
      │  │  ├─ parameters
      │  │  │  └─ 0
      │  │  │     ├─ type: VariableDeclaration
      │  │  │     ├─ typeName
      │  │  │     │  ├─ type: ElementaryTypeName
      │  │  │     │  ├─ name: address
      │  │  │     │  └─ stateMutability
      │  │  │     ├─ name: liquidity_
      │  │  │     ├─ identifier
      │  │  │     │  ├─ type: Identifier
      │  │  │     │  └─ name: liquidity_
      │  │  │     ├─ storageLocation
      │  │  │     ├─ isStateVar: false
      │  │  │     ├─ isIndexed: false
      │  │  │     └─ expression
      │  │  ├─ returnParameters
      │  │  ├─ body
      │  │  │  ├─ type: Block
      │  │  │  └─ statements
      │  │  │     └─ 0
      │  │  │        ├─ type: ExpressionStatement
      │  │  │        └─ expression
      │  │  │           ├─ type: BinaryOperation
      │  │  │           ├─ operator: =
      │  │  │           ├─ left
      │  │  │           │  ├─ type: Identifier
      │  │  │           │  └─ name: LIQUIDITY
      │  │  │           └─ right
      │  │  │              ├─ type: FunctionCall
      │  │  │              ├─ expression
      │  │  │              │  ├─ type: Identifier
      │  │  │              │  └─ name: IFluidLiquidity
      │  │  │              ├─ arguments
      │  │  │              │  └─ 0
      │  │  │              │     ├─ type: Identifier
      │  │  │              │     └─ name: liquidity_
      │  │  │              ├─ names
      │  │  │              └─ identifiers
      │  │  ├─ visibility: default
      │  │  ├─ modifiers
      │  │  ├─ override
      │  │  ├─ isConstructor: true
      │  │  ├─ isReceiveEther: false
      │  │  ├─ isFallback: false
      │  │  ├─ isVirtual: false
      │  │  └─ stateMutability
      │  ├─ 1
      │  │  ├─ type: FunctionDefinition
      │  │  ├─ name: startOperation
      │  │  ├─ parameters
      │  │  │  └─ 0
      │  │  │     ├─ type: VariableDeclaration
      │  │  │     ├─ typeName
      │  │  │     │  ├─ type: ElementaryTypeName
      │  │  │     │  ├─ name: bytes
      │  │  │     │  └─ stateMutability
      │  │  │     ├─ name: data_
      │  │  │     ├─ identifier
      │  │  │     │  ├─ type: Identifier
      │  │  │     │  └─ name: data_
      │  │  │     ├─ storageLocation: calldata
      │  │  │     ├─ isStateVar: false
      │  │  │     ├─ isIndexed: false
      │  │  │     └─ expression
      │  │  ├─ returnParameters
      │  │  │  └─ 0
      │  │  │     ├─ type: VariableDeclaration
      │  │  │     ├─ typeName
      │  │  │     │  ├─ type: ElementaryTypeName
      │  │  │     │  ├─ name: bytes
      │  │  │     │  └─ stateMutability
      │  │  │     ├─ name: result_
      │  │  │     ├─ identifier
      │  │  │     │  ├─ type: Identifier
      │  │  │     │  └─ name: result_
      │  │  │     ├─ storageLocation: memory
      │  │  │     ├─ isStateVar: false
      │  │  │     ├─ isIndexed: false
      │  │  │     └─ expression
      │  │  ├─ body
      │  │  │  ├─ type: Block
      │  │  │  └─ statements
      │  │  │     ├─ 0
      │  │  │     │  ├─ type: ExpressionStatement
      │  │  │     │  └─ expression
      │  │  │     │     ├─ type: FunctionCall
      │  │  │     │     ├─ expression
      │  │  │     │     │  ├─ type: MemberAccess
      │  │  │     │     │  ├─ expression
      │  │  │     │     │  │  ├─ type: Identifier
      │  │  │     │     │  │  └─ name: OC
      │  │  │     │     │  └─ memberName: activateOperation
      │  │  │     │     ├─ arguments
      │  │  │     │     ├─ names
      │  │  │     │     └─ identifiers
      │  │  │     ├─ 1
      │  │  │     │  ├─ type: ExpressionStatement
      │  │  │     │  └─ expression
      │  │  │     │     ├─ type: BinaryOperation
      │  │  │     │     ├─ operator: =
      │  │  │     │     ├─ left
      │  │  │     │     │  ├─ type: Identifier
      │  │  │     │     │  └─ name: result_
      │  │  │     │     └─ right
      │  │  │     │        ├─ type: FunctionCall
      │  │  │     │        ├─ expression
      │  │  │     │        │  ├─ type: MemberAccess
      │  │  │     │        │  ├─ expression
      │  │  │     │        │  │  ├─ type: FunctionCall
      │  │  │     │        │  │  ├─ expression
      │  │  │     │        │  │  │  ├─ type: Identifier
      │  │  │     │        │  │  │  └─ name: IDexV2Callbacks
      │  │  │     │        │  │  ├─ arguments
      │  │  │     │        │  │  │  └─ 0
      │  │  │     │        │  │  │     ├─ type: MemberAccess
      │  │  │     │        │  │  │     ├─ expression
      │  │  │     │        │  │  │     │  ├─ type: Identifier
      │  │  │     │        │  │  │     │  └─ name: msg
      │  │  │     │        │  │  │     └─ memberName: sender
      │  │  │     │        │  │  ├─ names
      │  │  │     │        │  │  └─ identifiers
      │  │  │     │        │  └─ memberName: startOperationCallback
      │  │  │     │        ├─ arguments
      │  │  │     │        │  └─ 0
      │  │  │     │        │     ├─ type: Identifier
      │  │  │     │        │     └─ name: data_
      │  │  │     │        ├─ names
      │  │  │     │        └─ identifiers
      │  │  │     ├─ 2
      │  │  │     │  ├─ type: ExpressionStatement
      │  │  │     │  └─ expression
      │  │  │     │     ├─ type: FunctionCall
      │  │  │     │     ├─ expression
      │  │  │     │     │  ├─ type: MemberAccess
      │  │  │     │     │  ├─ expression
      │  │  │     │     │  │  ├─ type: Identifier
      │  │  │     │     │  │  └─ name: PT
      │  │  │     │     │  └─ memberName: requireAllPendingTransfersCleared
      │  │  │     │     ├─ arguments
      │  │  │     │     ├─ names
      │  │  │     │     └─ identifiers
      │  │  │     ├─ 3
      │  │  │     │  ├─ type: ExpressionStatement
      │  │  │     │  └─ expression
      │  │  │     │     ├─ type: FunctionCall
      │  │  │     │     ├─ expression
      │  │  │     │     │  ├─ type: MemberAccess
      │  │  │     │     │  ├─ expression
      │  │  │     │     │  │  ├─ type: Identifier
      │  │  │     │     │  │  └─ name: OC
      │  │  │     │     │  └─ memberName: deactivateOperation
      │  │  │     │     ├─ arguments
      │  │  │     │     ├─ names
      │  │  │     │     └─ identifiers
      │  │  │     └─ 4
      │  │  │        ├─ type: ReturnStatement
      │  │  │        └─ expression
      │  │  │           ├─ type: Identifier
      │  │  │           └─ name: result_
      │  │  ├─ visibility: external
      │  │  ├─ modifiers
      │  │  ├─ override
      │  │  ├─ isConstructor: false
      │  │  ├─ isReceiveEther: false
      │  │  ├─ isFallback: false
      │  │  ├─ isVirtual: false
      │  │  └─ stateMutability
      │  ├─ 2
      │  │  ├─ type: FunctionDefinition
      │  │  ├─ name: operate
      │  │  ├─ parameters
      │  │  │  ├─ 0
      │  │  │  │  ├─ type: VariableDeclaration
      │  │  │  │  ├─ typeName
      │  │  │  │  │  ├─ type: ElementaryTypeName
      │  │  │  │  │  ├─ name: uint256
      │  │  │  │  │  └─ stateMutability
      │  │  │  │  ├─ name: dexType_
      │  │  │  │  ├─ identifier
      │  │  │  │  │  ├─ type: Identifier
      │  │  │  │  │  └─ name: dexType_
      │  │  │  │  ├─ storageLocation
      │  │  │  │  ├─ isStateVar: false
      │  │  │  │  ├─ isIndexed: false
      │  │  │  │  └─ expression
      │  │  │  ├─ 1
      │  │  │  │  ├─ type: VariableDeclaration
      │  │  │  │  ├─ typeName
      │  │  │  │  │  ├─ type: ElementaryTypeName
      │  │  │  │  │  ├─ name: uint256
      │  │  │  │  │  └─ stateMutability
      │  │  │  │  ├─ name: implementationId_
      │  │  │  │  ├─ identifier
      │  │  │  │  │  ├─ type: Identifier
      │  │  │  │  │  └─ name: implementationId_
      │  │  │  │  ├─ storageLocation
      │  │  │  │  ├─ isStateVar: false
      │  │  │  │  ├─ isIndexed: false
      │  │  │  │  └─ expression
      │  │  │  └─ 2
      │  │  │     ├─ type: VariableDeclaration
      │  │  │     ├─ typeName
      │  │  │     │  ├─ type: ElementaryTypeName
      │  │  │     │  ├─ name: bytes
      │  │  │     │  └─ stateMutability
      │  │  │     ├─ name: data_
      │  │  │     ├─ identifier
      │  │  │     │  ├─ type: Identifier
      │  │  │     │  └─ name: data_
      │  │  │     ├─ storageLocation: memory
      │  │  │     ├─ isStateVar: false
      │  │  │     ├─ isIndexed: false
      │  │  │     └─ expression
      │  │  ├─ returnParameters
      │  │  │  └─ 0
      │  │  │     ├─ type: VariableDeclaration
      │  │  │     ├─ typeName
      │  │  │     │  ├─ type: ElementaryTypeName
      │  │  │     │  ├─ name: bytes
      │  │  │     │  └─ stateMutability
      │  │  │     ├─ name: returnData_
      │  │  │     ├─ identifier
      │  │  │     │  ├─ type: Identifier
      │  │  │     │  └─ name: returnData_
      │  │  │     ├─ storageLocation: memory
      │  │  │     ├─ isStateVar: false
      │  │  │     ├─ isIndexed: false
      │  │  │     └─ expression
      │  │  ├─ body
      │  │  │  ├─ type: Block
      │  │  │  └─ statements
      │  │  │     ├─ 0
      │  │  │     │  ├─ type: VariableDeclarationStatement
      │  │  │     │  ├─ variables
      │  │  │     │  │  └─ 0
      │  │  │     │  │     ├─ type: VariableDeclaration
      │  │  │     │  │     ├─ typeName
      │  │  │     │  │     │  ├─ type: ElementaryTypeName
      │  │  │     │  │     │  ├─ name: address
      │  │  │     │  │     │  └─ stateMutability
      │  │  │     │  │     ├─ name: dexImplementationAddress_
      │  │  │     │  │     ├─ identifier
      │  │  │     │  │     │  ├─ type: Identifier
      │  │  │     │  │     │  └─ name: dexImplementationAddress_
      │  │  │     │  │     ├─ storageLocation
      │  │  │     │  │     ├─ isStateVar: false
      │  │  │     │  │     ├─ isIndexed: false
      │  │  │     │  │     └─ expression
      │  │  │     │  └─ initialValue
      │  │  │     ├─ 1
      │  │  │     │  ├─ type: IfStatement
      │  │  │     │  ├─ condition
      │  │  │     │  │  ├─ type: BinaryOperation
      │  │  │     │  │  ├─ operator: ==
      │  │  │     │  │  ├─ left
      │  │  │     │  │  │  ├─ type: Identifier
      │  │  │     │  │  │  └─ name: dexType_
      │  │  │     │  │  └─ right
      │  │  │     │  │     ├─ type: NumberLiteral
      │  │  │     │  │     ├─ number: 3
      │  │  │     │  │     └─ subdenomination
      │  │  │     │  ├─ trueBody
      │  │  │     │  │  ├─ type: Block
      │  │  │     │  │  └─ statements
      │  │  │     │  │     └─ 0
      │  │  │     │  │        ├─ type: IfStatement
      │  │  │     │  │        ├─ condition
      │  │  │     │  │        │  ├─ type: BinaryOperation
      │  │  │     │  │        │  ├─ operator: ==
      │  │  │     │  │        │  ├─ left
      │  │  │     │  │        │  │  ├─ type: Identifier
      │  │  │     │  │        │  │  └─ name: implementationId_
      │  │  │     │  │        │  └─ right
      │  │  │     │  │        │     ├─ type: Identifier
      │  │  │     │  │        │     └─ name: D3_SWAP_MODULE_IMPLEMENTATION_ID
      │  │  │     │  │        ├─ trueBody
      │  │  │     │  │        │  ├─ type: ExpressionStatement
      │  │  │     │  │        │  └─ expression
      │  │  │     │  │        │     ├─ type: BinaryOperation
      │  │  │     │  │        │     ├─ operator: =
      │  │  │     │  │        │     ├─ left
      │  │  │     │  │        │     │  ├─ type: Identifier
      │  │  │     │  │        │     │  └─ name: dexImplementationAddress_
      │  │  │     │  │        │     └─ right
      │  │  │     │  │        │        ├─ type: Identifier
      │  │  │     │  │        │        └─ name: D3_SWAP_MODULE_IMPLEMENTATION
      │  │  │     │  │        └─ falseBody
      │  │  │     │  │           ├─ type: IfStatement
      │  │  │     │  │           ├─ condition
      │  │  │     │  │           │  ├─ type: BinaryOperation
      │  │  │     │  │           │  ├─ operator: ==
      │  │  │     │  │           │  ├─ left
      │  │  │     │  │           │  │  ├─ type: Identifier
      │  │  │     │  │           │  │  └─ name: implementationId_
      │  │  │     │  │           │  └─ right
      │  │  │     │  │           │     ├─ type: Identifier
      │  │  │     │  │           │     └─ name: D3_USER_MODULE_IMPLEMENTATION_ID
      │  │  │     │  │           ├─ trueBody
      │  │  │     │  │           │  ├─ type: ExpressionStatement
      │  │  │     │  │           │  └─ expression
      │  │  │     │  │           │     ├─ type: BinaryOperation
      │  │  │     │  │           │     ├─ operator: =
      │  │  │     │  │           │     ├─ left
      │  │  │     │  │           │     │  ├─ type: Identifier
      │  │  │     │  │           │     │  └─ name: dexImplementationAddress_
      │  │  │     │  │           │     └─ right
      │  │  │     │  │           │        ├─ type: Identifier
      │  │  │     │  │           │        └─ name: D3_USER_MODULE_IMPLEMENTATION
      │  │  │     │  │           └─ falseBody
      │  │  │     │  │              ├─ type: IfStatement
      │  │  │     │  │              ├─ condition
      │  │  │     │  │              │  ├─ type: BinaryOperation
      │  │  │     │  │              │  ├─ operator: ==
      │  │  │     │  │              │  ├─ left
      │  │  │     │  │              │  │  ├─ type: Identifier
      │  │  │     │  │              │  │  └─ name: implementationId_
      │  │  │     │  │              │  └─ right
      │  │  │     │  │              │     ├─ type: Identifier
      │  │  │     │  │              │     └─ name: D3_CONTROLLER_MODULE_IMPLEMENTATION_ID
      │  │  │     │  │              ├─ trueBody
      │  │  │     │  │              │  ├─ type: ExpressionStatement
      │  │  │     │  │              │  └─ expression
      │  │  │     │  │              │     ├─ type: BinaryOperation
      │  │  │     │  │              │     ├─ operator: =
      │  │  │     │  │              │     ├─ left
      │  │  │     │  │              │     │  ├─ type: Identifier
      │  │  │     │  │              │     │  └─ name: dexImplementationAddress_
      │  │  │     │  │              │     └─ right
      │  │  │     │  │              │        ├─ type: Identifier
      │  │  │     │  │              │        └─ name: D3_CONTROLLER_MODULE_IMPLEMENTATION
      │  │  │     │  │              └─ falseBody
      │  │  │     │  │                 ├─ type: RevertStatement
      │  │  │     │  │                 └─ revertCall
      │  │  │     │  │                    ├─ type: FunctionCall
      │  │  │     │  │                    ├─ expression
      │  │  │     │  │                    │  ├─ type: Identifier
      │  │  │     │  │                    │  └─ name: FluidDexV2Error
      │  │  │     │  │                    ├─ arguments
      │  │  │     │  │                    │  └─ 0
      │  │  │     │  │                    │     ├─ type: MemberAccess
      │  │  │     │  │                    │     ├─ expression
      │  │  │     │  │                    │     │  ├─ type: Identifier
      │  │  │     │  │                    │     │  └─ name: ErrorTypes
      │  │  │     │  │                    │     └─ memberName: DexV2Main__InvalidDexTypeOrImplementationId
      │  │  │     │  │                    ├─ names
      │  │  │     │  │                    └─ identifiers
      │  │  │     │  └─ falseBody
      │  │  │     │     ├─ type: IfStatement
      │  │  │     │     ├─ condition
      │  │  │     │     │  ├─ type: BinaryOperation
      │  │  │     │     │  ├─ operator: ==
      │  │  │     │     │  ├─ left
      │  │  │     │     │  │  ├─ type: Identifier
      │  │  │     │     │  │  └─ name: dexType_
      │  │  │     │     │  └─ right
      │  │  │     │     │     ├─ type: NumberLiteral
      │  │  │     │     │     ├─ number: 4
      │  │  │     │     │     └─ subdenomination
      │  │  │     │     ├─ trueBody
      │  │  │     │     │  ├─ type: Block
      │  │  │     │     │  └─ statements
      │  │  │     │     │     └─ 0
      │  │  │     │     │        ├─ type: IfStatement
      │  │  │     │     │        ├─ condition
      │  │  │     │     │        │  ├─ type: BinaryOperation
      │  │  │     │     │        │  ├─ operator: ==
      │  │  │     │     │        │  ├─ left
      │  │  │     │     │        │  │  ├─ type: Identifier
      │  │  │     │     │        │  │  └─ name: implementationId_
      │  │  │     │     │        │  └─ right
      │  │  │     │     │        │     ├─ type: Identifier
      │  │  │     │     │        │     └─ name: D4_SWAP_MODULE_IMPLEMENTATION_ID
      │  │  │     │     │        ├─ trueBody
      │  │  │     │     │        │  ├─ type: ExpressionStatement
      │  │  │     │     │        │  └─ expression
      │  │  │     │     │        │     ├─ type: BinaryOperation
      │  │  │     │     │        │     ├─ operator: =
      │  │  │     │     │        │     ├─ left
      │  │  │     │     │        │     │  ├─ type: Identifier
      │  │  │     │     │        │     │  └─ name: dexImplementationAddress_
      │  │  │     │     │        │     └─ right
      │  │  │     │     │        │        ├─ type: Identifier
      │  │  │     │     │        │        └─ name: D4_SWAP_MODULE_IMPLEMENTATION
      │  │  │     │     │        └─ falseBody
      │  │  │     │     │           ├─ type: IfStatement
      │  │  │     │     │           ├─ condition
      │  │  │     │     │           │  ├─ type: BinaryOperation
      │  │  │     │     │           │  ├─ operator: ==
      │  │  │     │     │           │  ├─ left
      │  │  │     │     │           │  │  ├─ type: Identifier
      │  │  │     │     │           │  │  └─ name: implementationId_
      │  │  │     │     │           │  └─ right
      │  │  │     │     │           │     ├─ type: Identifier
      │  │  │     │     │           │     └─ name: D4_USER_MODULE_IMPLEMENTATION_ID
      │  │  │     │     │           ├─ trueBody
      │  │  │     │     │           │  ├─ type: ExpressionStatement
      │  │  │     │     │           │  └─ expression
      │  │  │     │     │           │     ├─ type: BinaryOperation
      │  │  │     │     │           │     ├─ operator: =
      │  │  │     │     │           │     ├─ left
      │  │  │     │     │           │     │  ├─ type: Identifier
      │  │  │     │     │           │     │  └─ name: dexImplementationAddress_
      │  │  │     │     │           │     └─ right
      │  │  │     │     │           │        ├─ type: Identifier
      │  │  │     │     │           │        └─ name: D4_USER_MODULE_IMPLEMENTATION
      │  │  │     │     │           └─ falseBody
      │  │  │     │     │              ├─ type: IfStatement
      │  │  │     │     │              ├─ condition
      │  │  │     │     │              │  ├─ type: BinaryOperation
      │  │  │     │     │              │  ├─ operator: ==
      │  │  │     │     │              │  ├─ left
      │  │  │     │     │              │  │  ├─ type: Identifier
      │  │  │     │     │              │  │  └─ name: implementationId_
      │  │  │     │     │              │  └─ right
      │  │  │     │     │              │     ├─ type: Identifier
      │  │  │     │     │              │     └─ name: D4_CONTROLLER_MODULE_IMPLEMENTATION_ID
      │  │  │     │     │              ├─ trueBody
      │  │  │     │     │              │  ├─ type: ExpressionStatement
      │  │  │     │     │              │  └─ expression
      │  │  │     │     │              │     ├─ type: BinaryOperation
      │  │  │     │     │              │     ├─ operator: =
      │  │  │     │     │              │     ├─ left
      │  │  │     │     │              │     │  ├─ type: Identifier
      │  │  │     │     │              │     │  └─ name: dexImplementationAddress_
      │  │  │     │     │              │     └─ right
      │  │  │     │     │              │        ├─ type: Identifier
      │  │  │     │     │              │        └─ name: D4_CONTROLLER_MODULE_IMPLEMENTATION
      │  │  │     │     │              └─ falseBody
      │  │  │     │     │                 ├─ type: RevertStatement
      │  │  │     │     │                 └─ revertCall
      │  │  │     │     │                    ├─ type: FunctionCall
      │  │  │     │     │                    ├─ expression
      │  │  │     │     │                    │  ├─ type: Identifier
      │  │  │     │     │                    │  └─ name: FluidDexV2Error
      │  │  │     │     │                    ├─ arguments
      │  │  │     │     │                    │  └─ 0
      │  │  │     │     │                    │     ├─ type: MemberAccess
      │  │  │     │     │                    │     ├─ expression
      │  │  │     │     │                    │     │  ├─ type: Identifier
      │  │  │     │     │                    │     │  └─ name: ErrorTypes
      │  │  │     │     │                    │     └─ memberName: DexV2Main__InvalidDexTypeOrImplementationId
      │  │  │     │     │                    ├─ names
      │  │  │     │     │                    └─ identifiers
      │  │  │     │     └─ falseBody
      │  │  │     │        ├─ type: Block
      │  │  │     │        └─ statements
      │  │  │     │           └─ 0
      │  │  │     │              ├─ type: RevertStatement
      │  │  │     │              └─ revertCall
      │  │  │     │                 ├─ type: FunctionCall
      │  │  │     │                 ├─ expression
      │  │  │     │                 │  ├─ type: Identifier
      │  │  │     │                 │  └─ name: FluidDexV2Error
      │  │  │     │                 ├─ arguments
      │  │  │     │                 │  └─ 0
      │  │  │     │                 │     ├─ type: MemberAccess
      │  │  │     │                 │     ├─ expression
      │  │  │     │                 │     │  ├─ type: Identifier
      │  │  │     │                 │     │  └─ name: ErrorTypes
      │  │  │     │                 │     └─ memberName: DexV2Main__InvalidDexTypeOrImplementationId
      │  │  │     │                 ├─ names
      │  │  │     │                 └─ identifiers
      │  │  │     ├─ 2
      │  │  │     │  ├─ type: ExpressionStatement
      │  │  │     │  └─ expression
      │  │  │     │     ├─ type: BinaryOperation
      │  │  │     │     ├─ operator: =
      │  │  │     │     ├─ left
      │  │  │     │     │  ├─ type: Identifier
      │  │  │     │     │  └─ name: returnData_
      │  │  │     │     └─ right
      │  │  │     │        ├─ type: FunctionCall
      │  │  │     │        ├─ expression
      │  │  │     │        │  ├─ type: Identifier
      │  │  │     │        │  └─ name: _spell
      │  │  │     │        ├─ arguments
      │  │  │     │        │  ├─ 0
      │  │  │     │        │  │  ├─ type: Identifier
      │  │  │     │        │  │  └─ name: dexImplementationAddress_
      │  │  │     │        │  └─ 1
      │  │  │     │        │     ├─ type: Identifier
      │  │  │     │        │     └─ name: data_
      │  │  │     │        ├─ names
      │  │  │     │        └─ identifiers
      │  │  │     └─ 3
      │  │  │        ├─ type: EmitStatement
      │  │  │        └─ eventCall
      │  │  │           ├─ type: FunctionCall
      │  │  │           ├─ expression
      │  │  │           │  ├─ type: Identifier
      │  │  │           │  └─ name: LogOperate
      │  │  │           ├─ arguments
      │  │  │           │  ├─ 0
      │  │  │           │  │  ├─ type: MemberAccess
      │  │  │           │  │  ├─ expression
      │  │  │           │  │  │  ├─ type: Identifier
      │  │  │           │  │  │  └─ name: msg
      │  │  │           │  │  └─ memberName: sender
      │  │  │           │  ├─ 1
      │  │  │           │  │  ├─ type: Identifier
      │  │  │           │  │  └─ name: dexType_
      │  │  │           │  └─ 2
      │  │  │           │     ├─ type: Identifier
      │  │  │           │     └─ name: implementationId_
      │  │  │           ├─ names
      │  │  │           └─ identifiers
      │  │  ├─ visibility: external
      │  │  ├─ modifiers
      │  │  │  └─ 0
      │  │  │     ├─ type: ModifierInvocation
      │  │  │     ├─ name: _onlyAfterOperationStarted
      │  │  │     └─ arguments
      │  │  ├─ override
      │  │  ├─ isConstructor: false
      │  │  ├─ isReceiveEther: false
      │  │  ├─ isFallback: false
      │  │  ├─ isVirtual: false
      │  │  └─ stateMutability
      │  ├─ 3
      │  │  ├─ type: FunctionDefinition
      │  │  ├─ name: settle
      │  │  ├─ parameters
      │  │  │  ├─ 0
      │  │  │  │  ├─ type: VariableDeclaration
      │  │  │  │  ├─ typeName
      │  │  │  │  │  ├─ type: ElementaryTypeName
      │  │  │  │  │  ├─ name: address
      │  │  │  │  │  └─ stateMutability
      │  │  │  │  ├─ name: token_
      │  │  │  │  ├─ identifier
      │  │  │  │  │  ├─ type: Identifier
      │  │  │  │  │  └─ name: token_
      │  │  │  │  ├─ storageLocation
      │  │  │  │  ├─ isStateVar: false
      │  │  │  │  ├─ isIndexed: false
      │  │  │  │  └─ expression
      │  │  │  ├─ 1
      │  │  │  │  ├─ type: VariableDeclaration
      │  │  │  │  ├─ typeName
      │  │  │  │  │  ├─ type: ElementaryTypeName
      │  │  │  │  │  ├─ name: int256
      │  │  │  │  │  └─ stateMutability
      │  │  │  │  ├─ name: supplyAmount_
      │  │  │  │  ├─ identifier
      │  │  │  │  │  ├─ type: Identifier
      │  │  │  │  │  └─ name: supplyAmount_
      │  │  │  │  ├─ storageLocation
      │  │  │  │  ├─ isStateVar: false
      │  │  │  │  ├─ isIndexed: false
      │  │  │  │  └─ expression
      │  │  │  ├─ 2
      │  │  │  │  ├─ type: VariableDeclaration
      │  │  │  │  ├─ typeName
      │  │  │  │  │  ├─ type: ElementaryTypeName
      │  │  │  │  │  ├─ name: int256
      │  │  │  │  │  └─ stateMutability
      │  │  │  │  ├─ name: borrowAmount_
      │  │  │  │  ├─ identifier
      │  │  │  │  │  ├─ type: Identifier
      │  │  │  │  │  └─ name: borrowAmount_
      │  │  │  │  ├─ storageLocation
      │  │  │  │  ├─ isStateVar: false
      │  │  │  │  ├─ isIndexed: false
      │  │  │  │  └─ expression
      │  │  │  ├─ 3
      │  │  │  │  ├─ type: VariableDeclaration
      │  │  │  │  ├─ typeName
      │  │  │  │  │  ├─ type: ElementaryTypeName
      │  │  │  │  │  ├─ name: int256
      │  │  │  │  │  └─ stateMutability
      │  │  │  │  ├─ name: storeAmount_
      │  │  │  │  ├─ identifier
      │  │  │  │  │  ├─ type: Identifier
      │  │  │  │  │  └─ name: storeAmount_
      │  │  │  │  ├─ storageLocation
      │  │  │  │  ├─ isStateVar: false
      │  │  │  │  ├─ isIndexed: false
      │  │  │  │  └─ expression
      │  │  │  ├─ 4
      │  │  │  │  ├─ type: VariableDeclaration
      │  │  │  │  ├─ typeName
      │  │  │  │  │  ├─ type: ElementaryTypeName
      │  │  │  │  │  ├─ name: address
      │  │  │  │  │  └─ stateMutability
      │  │  │  │  ├─ name: to_
      │  │  │  │  ├─ identifier
      │  │  │  │  │  ├─ type: Identifier
      │  │  │  │  │  └─ name: to_
      │  │  │  │  ├─ storageLocation
      │  │  │  │  ├─ isStateVar: false
      │  │  │  │  ├─ isIndexed: false
      │  │  │  │  └─ expression
      │  │  │  └─ 5
      │  │  │     ├─ type: VariableDeclaration
      │  │  │     ├─ typeName
      │  │  │     │  ├─ type: ElementaryTypeName
      │  │  │     │  ├─ name: bool
      │  │  │     │  └─ stateMutability
      │  │  │     ├─ name: isCallback_
      │  │  │     ├─ identifier
      │  │  │     │  ├─ type: Identifier
      │  │  │     │  └─ name: isCallback_
      │  │  │     ├─ storageLocation
      │  │  │     ├─ isStateVar: false
      │  │  │     ├─ isIndexed: false
      │  │  │     └─ expression
      │  │  ├─ returnParameters
      │  │  ├─ body
      │  │  │  ├─ type: Block
      │  │  │  └─ statements
      │  │  │     ├─ 0
      │  │  │     │  ├─ type: IfStatement
      │  │  │     │  ├─ condition
      │  │  │     │  │  ├─ type: BinaryOperation
      │  │  │     │  │  ├─ operator: &&
      │  │  │     │  │  ├─ left
      │  │  │     │  │  │  ├─ type: BinaryOperation
      │  │  │     │  │  │  ├─ operator: &&
      │  │  │     │  │  │  ├─ left
      │  │  │     │  │  │  │  ├─ type: BinaryOperation
      │  │  │     │  │  │  │  ├─ operator: ==
      │  │  │     │  │  │  │  ├─ left
      │  │  │     │  │  │  │  │  ├─ type: TupleExpression
      │  │  │     │  │  │  │  │  ├─ components
      │  │  │     │  │  │  │  │  │  └─ 0
      │  │  │     │  │  │  │  │  │     ├─ type: Identifier
      │  │  │     │  │  │  │  │  │     └─ name: supplyAmount_
      │  │  │     │  │  │  │  │  └─ isArray: false
      │  │  │     │  │  │  │  └─ right
      │  │  │     │  │  │  │     ├─ type: NumberLiteral
      │  │  │     │  │  │  │     ├─ number: 0
      │  │  │     │  │  │  │     └─ subdenomination
      │  │  │     │  │  │  └─ right
      │  │  │     │  │  │     ├─ type: TupleExpression
      │  │  │     │  │  │     ├─ components
      │  │  │     │  │  │     │  └─ 0
      │  │  │     │  │  │     │     ├─ type: BinaryOperation
      │  │  │     │  │  │     │     ├─ operator: ==
      │  │  │     │  │  │     │     ├─ left
      │  │  │     │  │  │     │     │  ├─ type: Identifier
      │  │  │     │  │  │     │     │  └─ name: borrowAmount_
      │  │  │     │  │  │     │     └─ right
      │  │  │     │  │  │     │        ├─ type: NumberLiteral
      │  │  │     │  │  │     │        ├─ number: 0
      │  │  │     │  │  │     │        └─ subdenomination
      │  │  │     │  │  │     └─ isArray: false
      │  │  │     │  │  └─ right
      │  │  │     │  │     ├─ type: TupleExpression
      │  │  │     │  │     ├─ components
      │  │  │     │  │     │  └─ 0
      │  │  │     │  │     │     ├─ type: BinaryOperation
      │  │  │     │  │     │     ├─ operator: ==
      │  │  │     │  │     │     ├─ left
      │  │  │     │  │     │     │  ├─ type: Identifier
      │  │  │     │  │     │     │  └─ name: storeAmount_
      │  │  │     │  │     │     └─ right
      │  │  │     │  │     │        ├─ type: NumberLiteral
      │  │  │     │  │     │        ├─ number: 0
      │  │  │     │  │     │        └─ subdenomination
      │  │  │     │  │     └─ isArray: false
      │  │  │     │  ├─ trueBody
      │  │  │     │  │  ├─ type: Block
      │  │  │     │  │  └─ statements
      │  │  │     │  │     └─ 0
      │  │  │     │  │        ├─ type: RevertStatement
      │  │  │     │  │        └─ revertCall
      │  │  │     │  │           ├─ type: FunctionCall
      │  │  │     │  │           ├─ expression
      │  │  │     │  │           │  ├─ type: Identifier
      │  │  │     │  │           │  └─ name: FluidDexV2Error
      │  │  │     │  │           ├─ arguments
      │  │  │     │  │           │  └─ 0
      │  │  │     │  │           │     ├─ type: MemberAccess
      │  │  │     │  │           │     ├─ expression
      │  │  │     │  │           │     │  ├─ type: Identifier
      │  │  │     │  │           │     │  └─ name: ErrorTypes
      │  │  │     │  │           │     └─ memberName: DexV2Main__OperateAmountsZero
      │  │  │     │  │           ├─ names
      │  │  │     │  │           └─ identifiers
      │  │  │     │  └─ falseBody
      │  │  │     ├─ 1
      │  │  │     │  ├─ type: IfStatement
      │  │  │     │  ├─ condition
      │  │  │     │  │  ├─ type: BinaryOperation
      │  │  │     │  │  ├─ operator: ||
      │  │  │     │  │  ├─ left
      │  │  │     │  │  │  ├─ type: BinaryOperation
      │  │  │     │  │  │  ├─ operator: ||
      │  │  │     │  │  │  ├─ left
      │  │  │     │  │  │  │  ├─ type: BinaryOperation
      │  │  │     │  │  │  │  ├─ operator: ||
      │  │  │     │  │  │  │  ├─ left
      │  │  │     │  │  │  │  │  ├─ type: BinaryOperation
      │  │  │     │  │  │  │  │  ├─ operator: ||
      │  │  │     │  │  │  │  │  ├─ left
      │  │  │     │  │  │  │  │  │  ├─ type: BinaryOperation
      │  │  │     │  │  │  │  │  │  ├─ operator: ||
      │  │  │     │  │  │  │  │  │  ├─ left
      │  │  │     │  │  │  │  │  │  │  ├─ type: BinaryOperation
      │  │  │     │  │  │  │  │  │  │  ├─ operator: <
      │  │  │     │  │  │  │  │  │  │  ├─ left
      │  │  │     │  │  │  │  │  │  │  │  ├─ type: Identifier
      │  │  │     │  │  │  │  │  │  │  │  └─ name: supplyAmount_
      │  │  │     │  │  │  │  │  │  │  └─ right
      │  │  │     │  │  │  │  │  │  │     ├─ type: MemberAccess
      │  │  │     │  │  │  │  │  │  │     ├─ expression
      │  │  │     │  │  │  │  │  │  │     │  ├─ type: FunctionCall
      │  │  │     │  │  │  │  │  │  │     │  ├─ expression
      │  │  │     │  │  │  │  │  │  │     │  │  ├─ type: Identifier
      │  │  │     │  │  │  │  │  │  │     │  │  └─ name: type
      │  │  │     │  │  │  │  │  │  │     │  ├─ arguments
      │  │  │     │  │  │  │  │  │  │     │  │  └─ 0
      │  │  │     │  │  │  │  │  │  │     │  │     ├─ type: ElementaryTypeName
      │  │  │     │  │  │  │  │  │  │     │  │     ├─ name: int128
      │  │  │     │  │  │  │  │  │  │     │  │     └─ stateMutability
      │  │  │     │  │  │  │  │  │  │     │  ├─ names
      │  │  │     │  │  │  │  │  │  │     │  └─ identifiers
      │  │  │     │  │  │  │  │  │  │     └─ memberName: min
      │  │  │     │  │  │  │  │  │  └─ right
      │  │  │     │  │  │  │  │  │     ├─ type: BinaryOperation
      │  │  │     │  │  │  │  │  │     ├─ operator: >
      │  │  │     │  │  │  │  │  │     ├─ left
      │  │  │     │  │  │  │  │  │     │  ├─ type: Identifier
      │  │  │     │  │  │  │  │  │     │  └─ name: supplyAmount_
      │  │  │     │  │  │  │  │  │     └─ right
      │  │  │     │  │  │  │  │  │        ├─ type: MemberAccess
      │  │  │     │  │  │  │  │  │        ├─ expression
      │  │  │     │  │  │  │  │  │        │  ├─ type: FunctionCall
      │  │  │     │  │  │  │  │  │        │  ├─ expression
      │  │  │     │  │  │  │  │  │        │  │  ├─ type: Identifier
      │  │  │     │  │  │  │  │  │        │  │  └─ name: type
      │  │  │     │  │  │  │  │  │        │  ├─ arguments
      │  │  │     │  │  │  │  │  │        │  │  └─ 0
      │  │  │     │  │  │  │  │  │        │  │     ├─ type: ElementaryTypeName
      │  │  │     │  │  │  │  │  │        │  │     ├─ name: int128
      │  │  │     │  │  │  │  │  │        │  │     └─ stateMutability
      │  │  │     │  │  │  │  │  │        │  ├─ names
      │  │  │     │  │  │  │  │  │        │  └─ identifiers
      │  │  │     │  │  │  │  │  │        └─ memberName: max
      │  │  │     │  │  │  │  │  └─ right
      │  │  │     │  │  │  │  │     ├─ type: BinaryOperation
      │  │  │     │  │  │  │  │     ├─ operator: <
      │  │  │     │  │  │  │  │     ├─ left
      │  │  │     │  │  │  │  │     │  ├─ type: Identifier
      │  │  │     │  │  │  │  │     │  └─ name: borrowAmount_
      │  │  │     │  │  │  │  │     └─ right
      │  │  │     │  │  │  │  │        ├─ type: MemberAccess
      │  │  │     │  │  │  │  │        ├─ expression
      │  │  │     │  │  │  │  │        │  ├─ type: FunctionCall
      │  │  │     │  │  │  │  │        │  ├─ expression
      │  │  │     │  │  │  │  │        │  │  ├─ type: Identifier
      │  │  │     │  │  │  │  │        │  │  └─ name: type
      │  │  │     │  │  │  │  │        │  ├─ arguments
      │  │  │     │  │  │  │  │        │  │  └─ 0
      │  │  │     │  │  │  │  │        │  │     ├─ type: ElementaryTypeName
      │  │  │     │  │  │  │  │        │  │     ├─ name: int128
      │  │  │     │  │  │  │  │        │  │     └─ stateMutability
      │  │  │     │  │  │  │  │        │  ├─ names
      │  │  │     │  │  │  │  │        │  └─ identifiers
      │  │  │     │  │  │  │  │        └─ memberName: min
      │  │  │     │  │  │  │  └─ right
      │  │  │     │  │  │  │     ├─ type: BinaryOperation
      │  │  │     │  │  │  │     ├─ operator: >
      │  │  │     │  │  │  │     ├─ left
      │  │  │     │  │  │  │     │  ├─ type: Identifier
      │  │  │     │  │  │  │     │  └─ name: borrowAmount_
      │  │  │     │  │  │  │     └─ right
      │  │  │     │  │  │  │        ├─ type: MemberAccess
      │  │  │     │  │  │  │        ├─ expression
      │  │  │     │  │  │  │        │  ├─ type: FunctionCall
      │  │  │     │  │  │  │        │  ├─ expression
      │  │  │     │  │  │  │        │  │  ├─ type: Identifier
      │  │  │     │  │  │  │        │  │  └─ name: type
      │  │  │     │  │  │  │        │  ├─ arguments
      │  │  │     │  │  │  │        │  │  └─ 0
      │  │  │     │  │  │  │        │  │     ├─ type: ElementaryTypeName
      │  │  │     │  │  │  │        │  │     ├─ name: int128
      │  │  │     │  │  │  │        │  │     └─ stateMutability
      │  │  │     │  │  │  │        │  ├─ names
      │  │  │     │  │  │  │        │  └─ identifiers
      │  │  │     │  │  │  │        └─ memberName: max
      │  │  │     │  │  │  └─ right
      │  │  │     │  │  │     ├─ type: BinaryOperation
      │  │  │     │  │  │     ├─ operator: <
      │  │  │     │  │  │     ├─ left
      │  │  │     │  │  │     │  ├─ type: Identifier
      │  │  │     │  │  │     │  └─ name: storeAmount_
      │  │  │     │  │  │     └─ right
      │  │  │     │  │  │        ├─ type: MemberAccess
      │  │  │     │  │  │        ├─ expression
      │  │  │     │  │  │        │  ├─ type: FunctionCall
      │  │  │     │  │  │        │  ├─ expression
      │  │  │     │  │  │        │  │  ├─ type: Identifier
      │  │  │     │  │  │        │  │  └─ name: type
      │  │  │     │  │  │        │  ├─ arguments
      │  │  │     │  │  │        │  │  └─ 0
      │  │  │     │  │  │        │  │     ├─ type: ElementaryTypeName
      │  │  │     │  │  │        │  │     ├─ name: int128
      │  │  │     │  │  │        │  │     └─ stateMutability
      │  │  │     │  │  │        │  ├─ names
      │  │  │     │  │  │        │  └─ identifiers
      │  │  │     │  │  │        └─ memberName: min
      │  │  │     │  │  └─ right
      │  │  │     │  │     ├─ type: BinaryOperation
      │  │  │     │  │     ├─ operator: >
      │  │  │     │  │     ├─ left
      │  │  │     │  │     │  ├─ type: Identifier
      │  │  │     │  │     │  └─ name: storeAmount_
      │  │  │     │  │     └─ right
      │  │  │     │  │        ├─ type: MemberAccess
      │  │  │     │  │        ├─ expression
      │  │  │     │  │        │  ├─ type: FunctionCall
      │  │  │     │  │        │  ├─ expression
      │  │  │     │  │        │  │  ├─ type: Identifier
      │  │  │     │  │        │  │  └─ name: type
      │  │  │     │  │        │  ├─ arguments
      │  │  │     │  │        │  │  └─ 0
      │  │  │     │  │        │  │     ├─ type: ElementaryTypeName
      │  │  │     │  │        │  │     ├─ name: int128
      │  │  │     │  │        │  │     └─ stateMutability
      │  │  │     │  │        │  ├─ names
      │  │  │     │  │        │  └─ identifiers
      │  │  │     │  │        └─ memberName: max
      │  │  │     │  ├─ trueBody
      │  │  │     │  │  ├─ type: Block
      │  │  │     │  │  └─ statements
      │  │  │     │  │     └─ 0
      │  │  │     │  │        ├─ type: RevertStatement
      │  │  │     │  │        └─ revertCall
      │  │  │     │  │           ├─ type: FunctionCall
      │  │  │     │  │           ├─ expression
      │  │  │     │  │           │  ├─ type: Identifier
      │  │  │     │  │           │  └─ name: FluidDexV2Error
      │  │  │     │  │           ├─ arguments
      │  │  │     │  │           │  └─ 0
      │  │  │     │  │           │     ├─ type: MemberAccess
      │  │  │     │  │           │     ├─ expression
      │  │  │     │  │           │     │  ├─ type: Identifier
      │  │  │     │  │           │     │  └─ name: ErrorTypes
      │  │  │     │  │           │     └─ memberName: DexV2Main__OperateAmountOutOfBounds
      │  │  │     │  │           ├─ names
      │  │  │     │  │           └─ identifiers
      │  │  │     │  └─ falseBody
      │  │  │     ├─ 2
      │  │  │     │  ├─ type: IfStatement
      │  │  │     │  ├─ condition
      │  │  │     │  │  ├─ type: BinaryOperation
      │  │  │     │  │  ├─ operator: ||
      │  │  │     │  │  ├─ left
      │  │  │     │  │  │  ├─ type: BinaryOperation
      │  │  │     │  │  │  ├─ operator: ==
      │  │  │     │  │  │  ├─ left
      │  │  │     │  │  │  │  ├─ type: Identifier
      │  │  │     │  │  │  │  └─ name: supplyAmount_
      │  │  │     │  │  │  └─ right
      │  │  │     │  │  │     ├─ type: MemberAccess
      │  │  │     │  │  │     ├─ expression
      │  │  │     │  │  │     │  ├─ type: FunctionCall
      │  │  │     │  │  │     │  ├─ expression
      │  │  │     │  │  │     │  │  ├─ type: Identifier
      │  │  │     │  │  │     │  │  └─ name: type
      │  │  │     │  │  │     │  ├─ arguments
      │  │  │     │  │  │     │  │  └─ 0
      │  │  │     │  │  │     │  │     ├─ type: ElementaryTypeName
      │  │  │     │  │  │     │  │     ├─ name: int128
      │  │  │     │  │  │     │  │     └─ stateMutability
      │  │  │     │  │  │     │  ├─ names
      │  │  │     │  │  │     │  └─ identifiers
      │  │  │     │  │  │     └─ memberName: max
      │  │  │     │  │  └─ right
      │  │  │     │  │     ├─ type: BinaryOperation
      │  │  │     │  │     ├─ operator: ==
      │  │  │     │  │     ├─ left
      │  │  │     │  │     │  ├─ type: Identifier
      │  │  │     │  │     │  └─ name: supplyAmount_
      │  │  │     │  │     └─ right
      │  │  │     │  │        ├─ type: MemberAccess
      │  │  │     │  │        ├─ expression
      │  │  │     │  │        │  ├─ type: FunctionCall
      │  │  │     │  │        │  ├─ expression
      │  │  │     │  │        │  │  ├─ type: Identifier
      │  │  │     │  │        │  │  └─ name: type
      │  │  │     │  │        │  ├─ arguments
      │  │  │     │  │        │  │  └─ 0
      │  │  │     │  │        │  │     ├─ type: ElementaryTypeName
      │  │  │     │  │        │  │     ├─ name: int128
      │  │  │     │  │        │  │     └─ stateMutability
      │  │  │     │  │        │  ├─ names
      │  │  │     │  │        │  └─ identifiers
      │  │  │     │  │        └─ memberName: min
      │  │  │     │  ├─ trueBody
      │  │  │     │  │  ├─ type: Block
      │  │  │     │  │  └─ statements
      │  │  │     │  │     └─ 0
      │  │  │     │  │        ├─ type: ExpressionStatement
      │  │  │     │  │        └─ expression
      │  │  │     │  │           ├─ type: BinaryOperation
      │  │  │     │  │           ├─ operator: =
      │  │  │     │  │           ├─ left
      │  │  │     │  │           │  ├─ type: Identifier
      │  │  │     │  │           │  └─ name: supplyAmount_
      │  │  │     │  │           └─ right
      │  │  │     │  │              ├─ type: FunctionCall
      │  │  │     │  │              ├─ expression
      │  │  │     │  │              │  ├─ type: MemberAccess
      │  │  │     │  │              │  ├─ expression
      │  │  │     │  │              │  │  ├─ type: Identifier
      │  │  │     │  │              │  │  └─ name: PT
      │  │  │     │  │              │  └─ memberName: getPendingSupply
      │  │  │     │  │              ├─ arguments
      │  │  │     │  │              │  ├─ 0
      │  │  │     │  │              │  │  ├─ type: MemberAccess
      │  │  │     │  │              │  │  ├─ expression
      │  │  │     │  │              │  │  │  ├─ type: Identifier
      │  │  │     │  │              │  │  │  └─ name: msg
      │  │  │     │  │              │  │  └─ memberName: sender
      │  │  │     │  │              │  └─ 1
      │  │  │     │  │              │     ├─ type: Identifier
      │  │  │     │  │              │     └─ name: token_
      │  │  │     │  │              ├─ names
      │  │  │     │  │              └─ identifiers
      │  │  │     │  └─ falseBody
      │  │  │     ├─ 3
      │  │  │     │  ├─ type: IfStatement
      │  │  │     │  ├─ condition
      │  │  │     │  │  ├─ type: BinaryOperation
      │  │  │     │  │  ├─ operator: ||
      │  │  │     │  │  ├─ left
      │  │  │     │  │  │  ├─ type: BinaryOperation
      │  │  │     │  │  │  ├─ operator: ==
      │  │  │     │  │  │  ├─ left
      │  │  │     │  │  │  │  ├─ type: Identifier
      │  │  │     │  │  │  │  └─ name: borrowAmount_
      │  │  │     │  │  │  └─ right
      │  │  │     │  │  │     ├─ type: MemberAccess
      │  │  │     │  │  │     ├─ expression
      │  │  │     │  │  │     │  ├─ type: FunctionCall
      │  │  │     │  │  │     │  ├─ expression
      │  │  │     │  │  │     │  │  ├─ type: Identifier
      │  │  │     │  │  │     │  │  └─ name: type
      │  │  │     │  │  │     │  ├─ arguments
      │  │  │     │  │  │     │  │  └─ 0
      │  │  │     │  │  │     │  │     ├─ type: ElementaryTypeName
      │  │  │     │  │  │     │  │     ├─ name: int128
      │  │  │     │  │  │     │  │     └─ stateMutability
      │  │  │     │  │  │     │  ├─ names
      │  │  │     │  │  │     │  └─ identifiers
      │  │  │     │  │  │     └─ memberName: max
      │  │  │     │  │  └─ right
      │  │  │     │  │     ├─ type: BinaryOperation
      │  │  │     │  │     ├─ operator: ==
      │  │  │     │  │     ├─ left
      │  │  │     │  │     │  ├─ type: Identifier
      │  │  │     │  │     │  └─ name: borrowAmount_
      │  │  │     │  │     └─ right
      │  │  │     │  │        ├─ type: MemberAccess
      │  │  │     │  │        ├─ expression
      │  │  │     │  │        │  ├─ type: FunctionCall
      │  │  │     │  │        │  ├─ expression
      │  │  │     │  │        │  │  ├─ type: Identifier
      │  │  │     │  │        │  │  └─ name: type
      │  │  │     │  │        │  ├─ arguments
      │  │  │     │  │        │  │  └─ 0
      │  │  │     │  │        │  │     ├─ type: ElementaryTypeName
      │  │  │     │  │        │  │     ├─ name: int128
      │  │  │     │  │        │  │     └─ stateMutability
      │  │  │     │  │        │  ├─ names
      │  │  │     │  │        │  └─ identifiers
      │  │  │     │  │        └─ memberName: min
      │  │  │     │  ├─ trueBody
      │  │  │     │  │  ├─ type: Block
      │  │  │     │  │  └─ statements
      │  │  │     │  │     └─ 0
      │  │  │     │  │        ├─ type: ExpressionStatement
      │  │  │     │  │        └─ expression
      │  │  │     │  │           ├─ type: BinaryOperation
      │  │  │     │  │           ├─ operator: =
      │  │  │     │  │           ├─ left
      │  │  │     │  │           │  ├─ type: Identifier
      │  │  │     │  │           │  └─ name: borrowAmount_
      │  │  │     │  │           └─ right
      │  │  │     │  │              ├─ type: FunctionCall
      │  │  │     │  │              ├─ expression
      │  │  │     │  │              │  ├─ type: MemberAccess
      │  │  │     │  │              │  ├─ expression
      │  │  │     │  │              │  │  ├─ type: Identifier
      │  │  │     │  │              │  │  └─ name: PT
      │  │  │     │  │              │  └─ memberName: getPendingBorrow
      │  │  │     │  │              ├─ arguments
      │  │  │     │  │              │  ├─ 0
      │  │  │     │  │              │  │  ├─ type: MemberAccess
      │  │  │     │  │              │  │  ├─ expression
      │  │  │     │  │              │  │  │  ├─ type: Identifier
      │  │  │     │  │              │  │  │  └─ name: msg
      │  │  │     │  │              │  │  └─ memberName: sender
      │  │  │     │  │              │  └─ 1
      │  │  │     │  │              │     ├─ type: Identifier
      │  │  │     │  │              │     └─ name: token_
      │  │  │     │  │              ├─ names
      │  │  │     │  │              └─ identifiers
      │  │  │     │  └─ falseBody
      │  │  │     ├─ 4
      │  │  │     │  ├─ type: IfStatement
      │  │  │     │  ├─ condition
      │  │  │     │  │  ├─ type: BinaryOperation
      │  │  │     │  │  ├─ operator: ||
      │  │  │     │  │  ├─ left
      │  │  │     │  │  │  ├─ type: BinaryOperation
      │  │  │     │  │  │  ├─ operator: ==
      │  │  │     │  │  │  ├─ left
      │  │  │     │  │  │  │  ├─ type: Identifier
      │  │  │     │  │  │  │  └─ name: storeAmount_
      │  │  │     │  │  │  └─ right
      │  │  │     │  │  │     ├─ type: MemberAccess
      │  │  │     │  │  │     ├─ expression
      │  │  │     │  │  │     │  ├─ type: FunctionCall
      │  │  │     │  │  │     │  ├─ expression
      │  │  │     │  │  │     │  │  ├─ type: Identifier
      │  │  │     │  │  │     │  │  └─ name: type
      │  │  │     │  │  │     │  ├─ arguments
      │  │  │     │  │  │     │  │  └─ 0
      │  │  │     │  │  │     │  │     ├─ type: ElementaryTypeName
      │  │  │     │  │  │     │  │     ├─ name: int128
      │  │  │     │  │  │     │  │     └─ stateMutability
      │  │  │     │  │  │     │  ├─ names
      │  │  │     │  │  │     │  └─ identifiers
      │  │  │     │  │  │     └─ memberName: max
      │  │  │     │  │  └─ right
      │  │  │     │  │     ├─ type: BinaryOperation
      │  │  │     │  │     ├─ operator: ==
      │  │  │     │  │     ├─ left
      │  │  │     │  │     │  ├─ type: Identifier
      │  │  │     │  │     │  └─ name: storeAmount_
      │  │  │     │  │     └─ right
      │  │  │     │  │        ├─ type: MemberAccess
      │  │  │     │  │        ├─ expression
      │  │  │     │  │        │  ├─ type: FunctionCall
      │  │  │     │  │        │  ├─ expression
      │  │  │     │  │        │  │  ├─ type: Identifier
      │  │  │     │  │        │  │  └─ name: type
      │  │  │     │  │        │  ├─ arguments
      │  │  │     │  │        │  │  └─ 0
      │  │  │     │  │        │  │     ├─ type: ElementaryTypeName
      │  │  │     │  │        │  │     ├─ name: int128
      │  │  │     │  │        │  │     └─ stateMutability
      │  │  │     │  │        │  ├─ names
      │  │  │     │  │        │  └─ identifiers
      │  │  │     │  │        └─ memberName: min
      │  │  │     │  ├─ trueBody
      │  │  │     │  │  ├─ type: Block
      │  │  │     │  │  └─ statements
      │  │  │     │  │     └─ 0
      │  │  │     │  │        ├─ type: ExpressionStatement
      │  │  │     │  │        └─ expression
      │  │  │     │  │           ├─ type: BinaryOperation
      │  │  │     │  │           ├─ operator: =
      │  │  │     │  │           ├─ left
      │  │  │     │  │           │  ├─ type: Identifier
      │  │  │     │  │           │  └─ name: storeAmount_
      │  │  │     │  │           └─ right
      │  │  │     │  │              ├─ type: BinaryOperation
      │  │  │     │  │              ├─ operator: -
      │  │  │     │  │              ├─ left
      │  │  │     │  │              │  ├─ type: Identifier
      │  │  │     │  │              │  └─ name: borrowAmount_
      │  │  │     │  │              └─ right
      │  │  │     │  │                 ├─ type: Identifier
      │  │  │     │  │                 └─ name: supplyAmount_
      │  │  │     │  └─ falseBody
      │  │  │     ├─ 5
      │  │  │     │  ├─ type: IfStatement
      │  │  │     │  ├─ condition
      │  │  │     │  │  ├─ type: BinaryOperation
      │  │  │     │  │  ├─ operator: ==
      │  │  │     │  │  ├─ left
      │  │  │     │  │  │  ├─ type: Identifier
      │  │  │     │  │  │  └─ name: to_
      │  │  │     │  │  └─ right
      │  │  │     │  │     ├─ type: FunctionCall
      │  │  │     │  │     ├─ expression
      │  │  │     │  │     │  ├─ type: Identifier
      │  │  │     │  │     │  └─ name: address
      │  │  │     │  │     ├─ arguments
      │  │  │     │  │     │  └─ 0
      │  │  │     │  │     │     ├─ type: NumberLiteral
      │  │  │     │  │     │     ├─ number: 0
      │  │  │     │  │     │     └─ subdenomination
      │  │  │     │  │     ├─ names
      │  │  │     │  │     └─ identifiers
      │  │  │     │  ├─ trueBody
      │  │  │     │  │  ├─ type: Block
      │  │  │     │  │  └─ statements
      │  │  │     │  │     └─ 0
      │  │  │     │  │        ├─ type: ExpressionStatement
      │  │  │     │  │        └─ expression
      │  │  │     │  │           ├─ type: BinaryOperation
      │  │  │     │  │           ├─ operator: =
      │  │  │     │  │           ├─ left
      │  │  │     │  │           │  ├─ type: Identifier
      │  │  │     │  │           │  └─ name: to_
      │  │  │     │  │           └─ right
      │  │  │     │  │              ├─ type: MemberAccess
      │  │  │     │  │              ├─ expression
      │  │  │     │  │              │  ├─ type: Identifier
      │  │  │     │  │              │  └─ name: msg
      │  │  │     │  │              └─ memberName: sender
      │  │  │     │  └─ falseBody
      │  │  │     ├─ 6
      │  │  │     │  ├─ type: IfStatement
      │  │  │     │  ├─ condition
      │  │  │     │  │  ├─ type: BinaryOperation
      │  │  │     │  │  ├─ operator: &&
      │  │  │     │  │  ├─ left
      │  │  │     │  │  │  ├─ type: BinaryOperation
      │  │  │     │  │  │  ├─ operator: !=
      │  │  │     │  │  │  ├─ left
      │  │  │     │  │  │  │  ├─ type: Identifier
      │  │  │     │  │  │  │  └─ name: token_
      │  │  │     │  │  │  └─ right
      │  │  │     │  │  │     ├─ type: Identifier
      │  │  │     │  │  │     └─ name: NATIVE_TOKEN
      │  │  │     │  │  └─ right
      │  │  │     │  │     ├─ type: BinaryOperation
      │  │  │     │  │     ├─ operator: >
      │  │  │     │  │     ├─ left
      │  │  │     │  │     │  ├─ type: MemberAccess
      │  │  │     │  │     │  ├─ expression
      │  │  │     │  │     │  │  ├─ type: Identifier
      │  │  │     │  │     │  │  └─ name: msg
      │  │  │     │  │     │  └─ memberName: value
      │  │  │     │  │     └─ right
      │  │  │     │  │        ├─ type: NumberLiteral
      │  │  │     │  │        ├─ number: 0
      │  │  │     │  │        └─ subdenomination
      │  │  │     │  ├─ trueBody
      │  │  │     │  │  ├─ type: Block
      │  │  │     │  │  └─ statements
      │  │  │     │  │     └─ 0
      │  │  │     │  │        ├─ type: RevertStatement
      │  │  │     │  │        └─ revertCall
      │  │  │     │  │           ├─ type: FunctionCall
      │  │  │     │  │           ├─ expression
      │  │  │     │  │           │  ├─ type: Identifier
      │  │  │     │  │           │  └─ name: FluidDexV2Error
      │  │  │     │  │           ├─ arguments
      │  │  │     │  │           │  └─ 0
      │  │  │     │  │           │     ├─ type: MemberAccess
      │  │  │     │  │           │     ├─ expression
      │  │  │     │  │           │     │  ├─ type: Identifier
      │  │  │     │  │           │     │  └─ name: ErrorTypes
      │  │  │     │  │           │     └─ memberName: DexV2Main__MsgValueForNonNativeToken
      │  │  │     │  │           ├─ names
      │  │  │     │  │           └─ identifiers
      │  │  │     │  └─ falseBody
      │  │  │     ├─ 7
      │  │  │     │  ├─ type: VariableDeclarationStatement
      │  │  │     │  ├─ variables
      │  │  │     │  │  └─ 0
      │  │  │     │  │     ├─ type: VariableDeclaration
      │  │  │     │  │     ├─ typeName
      │  │  │     │  │     │  ├─ type: ElementaryTypeName
      │  │  │     │  │     │  ├─ name: int256
      │  │  │     │  │     │  └─ stateMutability
      │  │  │     │  │     ├─ name: netSupplyAmount_
      │  │  │     │  │     ├─ identifier
      │  │  │     │  │     │  ├─ type: Identifier
      │  │  │     │  │     │  └─ name: netSupplyAmount_
      │  │  │     │  │     ├─ storageLocation
      │  │  │     │  │     ├─ isStateVar: false
      │  │  │     │  │     ├─ isIndexed: false
      │  │  │     │  │     └─ expression
      │  │  │     │  └─ initialValue
      │  │  │     │     ├─ type: BinaryOperation
      │  │  │     │     ├─ operator: +
      │  │  │     │     ├─ left
      │  │  │     │     │  ├─ type: Identifier
      │  │  │     │     │  └─ name: supplyAmount_
      │  │  │     │     └─ right
      │  │  │     │        ├─ type: Identifier
      │  │  │     │        └─ name: storeAmount_
      │  │  │     ├─ 8
      │  │  │     │  ├─ type: VariableDeclarationStatement
      │  │  │     │  ├─ variables
      │  │  │     │  │  └─ 0
      │  │  │     │  │     ├─ type: VariableDeclaration
      │  │  │     │  │     ├─ typeName
      │  │  │     │  │     │  ├─ type: ElementaryTypeName
      │  │  │     │  │     │  ├─ name: int256
      │  │  │     │  │     │  └─ stateMutability
      │  │  │     │  │     ├─ name: netAmount_
      │  │  │     │  │     ├─ identifier
      │  │  │     │  │     │  ├─ type: Identifier
      │  │  │     │  │     │  └─ name: netAmount_
      │  │  │     │  │     ├─ storageLocation
      │  │  │     │  │     ├─ isStateVar: false
      │  │  │     │  │     ├─ isIndexed: false
      │  │  │     │  │     └─ expression
      │  │  │     │  └─ initialValue
      │  │  │     │     ├─ type: BinaryOperation
      │  │  │     │     ├─ operator: -
      │  │  │     │     ├─ left
      │  │  │     │     │  ├─ type: Identifier
      │  │  │     │     │  └─ name: netSupplyAmount_
      │  │  │     │     └─ right
      │  │  │     │        ├─ type: Identifier
      │  │  │     │        └─ name: borrowAmount_
      │  │  │     ├─ 9
      │  │  │     │  ├─ type: IfStatement
      │  │  │     │  ├─ condition
      │  │  │     │  │  ├─ type: BinaryOperation
      │  │  │     │  │  ├─ operator: <=
      │  │  │     │  │  ├─ left
      │  │  │     │  │  │  ├─ type: Identifier
      │  │  │     │  │  │  └─ name: netAmount_
      │  │  │     │  │  └─ right
      │  │  │     │  │     ├─ type: NumberLiteral
      │  │  │     │  │     ├─ number: 0
      │  │  │     │  │     └─ subdenomination
      │  │  │     │  ├─ trueBody
      │  │  │     │  │  ├─ type: ExpressionStatement
      │  │  │     │  │  └─ expression
      │  │  │     │  │     ├─ type: FunctionCall
      │  │  │     │  │     ├─ expression
      │  │  │     │  │     │  ├─ type: Identifier
      │  │  │     │  │     │  └─ name: _updateSettledAmountsOnStorage
      │  │  │     │  │     ├─ arguments
      │  │  │     │  │     │  ├─ 0
      │  │  │     │  │     │  │  ├─ type: Identifier
      │  │  │     │  │     │  │  └─ name: token_
      │  │  │     │  │     │  ├─ 1
      │  │  │     │  │     │  │  ├─ type: Identifier
      │  │  │     │  │     │  │  └─ name: supplyAmount_
      │  │  │     │  │     │  ├─ 2
      │  │  │     │  │     │  │  ├─ type: Identifier
      │  │  │     │  │     │  │  └─ name: borrowAmount_
      │  │  │     │  │     │  └─ 3
      │  │  │     │  │     │     ├─ type: Identifier
      │  │  │     │  │     │     └─ name: storeAmount_
      │  │  │     │  │     ├─ names
      │  │  │     │  │     └─ identifiers
      │  │  │     │  └─ falseBody
      │  │  │     ├─ 10
      │  │  │     │  ├─ type: VariableDeclarationStatement
      │  │  │     │  ├─ variables
      │  │  │     │  │  └─ 0
      │  │  │     │  │     ├─ type: VariableDeclaration
      │  │  │     │  │     ├─ typeName
      │  │  │     │  │     │  ├─ type: ElementaryTypeName
      │  │  │     │  │     │  ├─ name: uint256
      │  │  │     │  │     │  └─ stateMutability
      │  │  │     │  │     ├─ name: tokenBalance_
      │  │  │     │  │     ├─ identifier
      │  │  │     │  │     │  ├─ type: Identifier
      │  │  │     │  │     │  └─ name: tokenBalance_
      │  │  │     │  │     ├─ storageLocation
      │  │  │     │  │     ├─ isStateVar: false
      │  │  │     │  │     ├─ isIndexed: false
      │  │  │     │  │     └─ expression
      │  │  │     │  └─ initialValue
      │  │  │     │     ├─ type: Conditional
      │  │  │     │     ├─ condition
      │  │  │     │     │  ├─ type: BinaryOperation
      │  │  │     │     │  ├─ operator: ==
      │  │  │     │     │  ├─ left
      │  │  │     │     │  │  ├─ type: Identifier
      │  │  │     │     │  │  └─ name: token_
      │  │  │     │     │  └─ right
      │  │  │     │     │     ├─ type: Identifier
      │  │  │     │     │     └─ name: NATIVE_TOKEN
      │  │  │     │     ├─ trueExpression
      │  │  │     │     │  ├─ type: TupleExpression
      │  │  │     │     │  ├─ components
      │  │  │     │     │  │  └─ 0
      │  │  │     │     │  │     ├─ type: BinaryOperation
      │  │  │     │     │  │     ├─ operator: -
      │  │  │     │     │  │     ├─ left
      │  │  │     │     │  │     │  ├─ type: MemberAccess
      │  │  │     │     │  │     │  ├─ expression
      │  │  │     │     │  │     │  │  ├─ type: FunctionCall
      │  │  │     │     │  │     │  │  ├─ expression
      │  │  │     │     │  │     │  │  │  ├─ type: Identifier
      │  │  │     │     │  │     │  │  │  └─ name: address
      │  │  │     │     │  │     │  │  ├─ arguments
      │  │  │     │     │  │     │  │  │  └─ 0
      │  │  │     │     │  │     │  │  │     ├─ type: Identifier
      │  │  │     │     │  │     │  │  │     └─ name: this
      │  │  │     │     │  │     │  │  ├─ names
      │  │  │     │     │  │     │  │  └─ identifiers
      │  │  │     │     │  │     │  └─ memberName: balance
      │  │  │     │     │  │     └─ right
      │  │  │     │     │  │        ├─ type: MemberAccess
      │  │  │     │     │  │        ├─ expression
      │  │  │     │     │  │        │  ├─ type: Identifier
      │  │  │     │     │  │        │  └─ name: msg
      │  │  │     │     │  │        └─ memberName: value
      │  │  │     │     │  └─ isArray: false
      │  │  │     │     └─ falseExpression
      │  │  │     │        ├─ type: FunctionCall
      │  │  │     │        ├─ expression
      │  │  │     │        │  ├─ type: MemberAccess
      │  │  │     │        │  ├─ expression
      │  │  │     │        │  │  ├─ type: FunctionCall
      │  │  │     │        │  │  ├─ expression
      │  │  │     │        │  │  │  ├─ type: Identifier
      │  │  │     │        │  │  │  └─ name: IERC20
      │  │  │     │        │  │  ├─ arguments
      │  │  │     │        │  │  │  └─ 0
      │  │  │     │        │  │  │     ├─ type: Identifier
      │  │  │     │        │  │  │     └─ name: token_
      │  │  │     │        │  │  ├─ names
      │  │  │     │        │  │  └─ identifiers
      │  │  │     │        │  └─ memberName: balanceOf
      │  │  │     │        ├─ arguments
      │  │  │     │        │  └─ 0
      │  │  │     │        │     ├─ type: FunctionCall
      │  │  │     │        │     ├─ expression
      │  │  │     │        │     │  ├─ type: Identifier
      │  │  │     │        │     │  └─ name: address
      │  │  │     │        │     ├─ arguments
      │  │  │     │        │     │  └─ 0
      │  │  │     │        │     │     ├─ type: Identifier
      │  │  │     │        │     │     └─ name: this
      │  │  │     │        │     ├─ names
      │  │  │     │        │     └─ identifiers
      │  │  │     │        ├─ names
      │  │  │     │        └─ identifiers
      │  │  │     ├─ 11
      │  │  │     │  ├─ type: IfStatement
      │  │  │     │  ├─ condition
      │  │  │     │  │  ├─ type: BinaryOperation
      │  │  │     │  │  ├─ operator: &&
      │  │  │     │  │  ├─ left
      │  │  │     │  │  │  ├─ type: BinaryOperation
      │  │  │     │  │  │  ├─ operator: >
      │  │  │     │  │  │  ├─ left
      │  │  │     │  │  │  │  ├─ type: Identifier
      │  │  │     │  │  │  │  └─ name: netAmount_
      │  │  │     │  │  │  └─ right
      │  │  │     │  │  │     ├─ type: NumberLiteral
      │  │  │     │  │  │     ├─ number: 0
      │  │  │     │  │  │     └─ subdenomination
      │  │  │     │  │  └─ right
      │  │  │     │  │     ├─ type: BinaryOperation
      │  │  │     │  │     ├─ operator: <
      │  │  │     │  │     ├─ left
      │  │  │     │  │     │  ├─ type: FunctionCall
      │  │  │     │  │     │  ├─ expression
      │  │  │     │  │     │  │  ├─ type: ElementaryTypeName
      │  │  │     │  │     │  │  ├─ name: uint256
      │  │  │     │  │     │  │  └─ stateMutability
      │  │  │     │  │     │  ├─ arguments
      │  │  │     │  │     │  │  └─ 0
      │  │  │     │  │     │  │     ├─ type: Identifier
      │  │  │     │  │     │  │     └─ name: netAmount_
      │  │  │     │  │     │  ├─ names
      │  │  │     │  │     │  └─ identifiers
      │  │  │     │  │     └─ right
      │  │  │     │  │        ├─ type: Identifier
      │  │  │     │  │        └─ name: tokenBalance_
      │  │  │     │  ├─ trueBody
      │  │  │     │  │  ├─ type: Block
      │  │  │     │  │  └─ statements
      │  │  │     │  │     ├─ 0
      │  │  │     │  │     │  ├─ type: IfStatement
      │  │  │     │  │     │  ├─ condition
      │  │  │     │  │     │  │  ├─ type: BinaryOperation
      │  │  │     │  │     │  │  ├─ operator: ==
      │  │  │     │  │     │  │  ├─ left
      │  │  │     │  │     │  │  │  ├─ type: Identifier
      │  │  │     │  │     │  │  │  └─ name: token_
      │  │  │     │  │     │  │  └─ right
      │  │  │     │  │     │  │     ├─ type: Identifier
      │  │  │     │  │     │  │     └─ name: NATIVE_TOKEN
      │  │  │     │  │     │  ├─ trueBody
      │  │  │     │  │     │  │  ├─ type: Block
      │  │  │     │  │     │  │  └─ statements
      │  │  │     │  │     │  │     └─ 0
      │  │  │     │  │     │  │        ├─ type: UncheckedStatement
      │  │  │     │  │     │  │        └─ block
      │  │  │     │  │     │  │           ├─ type: Block
      │  │  │     │  │     │  │           └─ statements
      │  │  │     │  │     │  │              └─ 0
      │  │  │     │  │     │  │                 ├─ type: IfStatement
      │  │  │     │  │     │  │                 ├─ condition
      │  │  │     │  │     │  │                 │  ├─ type: BinaryOperation
      │  │  │     │  │     │  │                 │  ├─ operator: >
      │  │  │     │  │     │  │                 │  ├─ left
      │  │  │     │  │     │  │                 │  │  ├─ type: MemberAccess
      │  │  │     │  │     │  │                 │  │  ├─ expression
      │  │  │     │  │     │  │                 │  │  │  ├─ type: Identifier
      │  │  │     │  │     │  │                 │  │  │  └─ name: msg
      │  │  │     │  │     │  │                 │  │  └─ memberName: value
      │  │  │     │  │     │  │                 │  └─ right
      │  │  │     │  │     │  │                 │     ├─ type: FunctionCall
      │  │  │     │  │     │  │                 │     ├─ expression
      │  │  │     │  │     │  │                 │     │  ├─ type: ElementaryTypeName
      │  │  │     │  │     │  │                 │     │  ├─ name: uint256
      │  │  │     │  │     │  │                 │     │  └─ stateMutability
      │  │  │     │  │     │  │                 │     ├─ arguments
      │  │  │     │  │     │  │                 │     │  └─ 0
      │  │  │     │  │     │  │                 │     │     ├─ type: Identifier
      │  │  │     │  │     │  │                 │     │     └─ name: netAmount_
      │  │  │     │  │     │  │                 │     ├─ names
      │  │  │     │  │     │  │                 │     └─ identifiers
      │  │  │     │  │     │  │                 ├─ trueBody
      │  │  │     │  │     │  │                 │  ├─ type: ExpressionStatement
      │  │  │     │  │     │  │                 │  └─ expression
      │  │  │     │  │     │  │                 │     ├─ type: FunctionCall
      │  │  │     │  │     │  │                 │     ├─ expression
      │  │  │     │  │     │  │                 │     │  ├─ type: MemberAccess
      │  │  │     │  │     │  │                 │     │  ├─ expression
      │  │  │     │  │     │  │                 │     │  │  ├─ type: Identifier
      │  │  │     │  │     │  │                 │     │  │  └─ name: SafeTransfer
      │  │  │     │  │     │  │                 │     │  └─ memberName: safeTransferNative
      │  │  │     │  │     │  │                 │     ├─ arguments
      │  │  │     │  │     │  │                 │     │  ├─ 0
      │  │  │     │  │     │  │                 │     │  │  ├─ type: MemberAccess
      │  │  │     │  │     │  │                 │     │  │  ├─ expression
      │  │  │     │  │     │  │                 │     │  │  │  ├─ type: Identifier
      │  │  │     │  │     │  │                 │     │  │  │  └─ name: msg
      │  │  │     │  │     │  │                 │     │  │  └─ memberName: sender
      │  │  │     │  │     │  │                 │     │  └─ 1
      │  │  │     │  │     │  │                 │     │     ├─ type: BinaryOperation
      │  │  │     │  │     │  │                 │     │     ├─ operator: -
      │  │  │     │  │     │  │                 │     │     ├─ left
      │  │  │     │  │     │  │                 │     │     │  ├─ type: MemberAccess
      │  │  │     │  │     │  │                 │     │     │  ├─ expression
      │  │  │     │  │     │  │                 │     │     │  │  ├─ type: Identifier
      │  │  │     │  │     │  │                 │     │     │  │  └─ name: msg
      │  │  │     │  │     │  │                 │     │     │  └─ memberName: value
      │  │  │     │  │     │  │                 │     │     └─ right
      │  │  │     │  │     │  │                 │     │        ├─ type: FunctionCall
      │  │  │     │  │     │  │                 │     │        ├─ expression
      │  │  │     │  │     │  │                 │     │        │  ├─ type: ElementaryTypeName
      │  │  │     │  │     │  │                 │     │        │  ├─ name: uint256
      │  │  │     │  │     │  │                 │     │        │  └─ stateMutability
      │  │  │     │  │     │  │                 │     │        ├─ arguments
      │  │  │     │  │     │  │                 │     │        │  └─ 0
      │  │  │     │  │     │  │                 │     │        │     ├─ type: Identifier
      │  │  │     │  │     │  │                 │     │        │     └─ name: netAmount_
      │  │  │     │  │     │  │                 │     │        ├─ names
      │  │  │     │  │     │  │                 │     │        └─ identifiers
      │  │  │     │  │     │  │                 │     ├─ names
      │  │  │     │  │     │  │                 │     └─ identifiers
      │  │  │     │  │     │  │                 └─ falseBody
      │  │  │     │  │     │  │                    ├─ type: IfStatement
      │  │  │     │  │     │  │                    ├─ condition
      │  │  │     │  │     │  │                    │  ├─ type: BinaryOperation
      │  │  │     │  │     │  │                    │  ├─ operator: <
      │  │  │     │  │     │  │                    │  ├─ left
      │  │  │     │  │     │  │                    │  │  ├─ type: MemberAccess
      │  │  │     │  │     │  │                    │  │  ├─ expression
      │  │  │     │  │     │  │                    │  │  │  ├─ type: Identifier
      │  │  │     │  │     │  │                    │  │  │  └─ name: msg
      │  │  │     │  │     │  │                    │  │  └─ memberName: value
      │  │  │     │  │     │  │                    │  └─ right
      │  │  │     │  │     │  │                    │     ├─ type: FunctionCall
      │  │  │     │  │     │  │                    │     ├─ expression
      │  │  │     │  │     │  │                    │     │  ├─ type: ElementaryTypeName
      │  │  │     │  │     │  │                    │     │  ├─ name: uint256
      │  │  │     │  │     │  │                    │     │  └─ stateMutability
      │  │  │     │  │     │  │                    │     ├─ arguments
      │  │  │     │  │     │  │                    │     │  └─ 0
      │  │  │     │  │     │  │                    │     │     ├─ type: Identifier
      │  │  │     │  │     │  │                    │     │     └─ name: netAmount_
      │  │  │     │  │     │  │                    │     ├─ names
      │  │  │     │  │     │  │                    │     └─ identifiers
      │  │  │     │  │     │  │                    ├─ trueBody
      │  │  │     │  │     │  │                    │  ├─ type: Block
      │  │  │     │  │     │  │                    │  └─ statements
      │  │  │     │  │     │  │                    │     └─ 0
      │  │  │     │  │     │  │                    │        ├─ type: RevertStatement
      │  │  │     │  │     │  │                    │        └─ revertCall
      │  │  │     │  │     │  │                    │           ├─ type: FunctionCall
      │  │  │     │  │     │  │                    │           ├─ expression
      │  │  │     │  │     │  │                    │           │  ├─ type: Identifier
      │  │  │     │  │     │  │                    │           │  └─ name: FluidDexV2Error
      │  │  │     │  │     │  │                    │           ├─ arguments
      │  │  │     │  │     │  │                    │           │  └─ 0
      │  │  │     │  │     │  │                    │           │     ├─ type: MemberAccess
      │  │  │     │  │     │  │                    │           │     ├─ expression
      │  │  │     │  │     │  │                    │           │     │  ├─ type: Identifier
      │  │  │     │  │     │  │                    │           │     │  └─ name: ErrorTypes
      │  │  │     │  │     │  │                    │           │     └─ memberName: DexV2Main__MsgValueMismatch
      │  │  │     │  │     │  │                    │           ├─ names
      │  │  │     │  │     │  │                    │           └─ identifiers
      │  │  │     │  │     │  │                    └─ falseBody
      │  │  │     │  │     │  └─ falseBody
      │  │  │     │  │     │     ├─ type: Block
      │  │  │     │  │     │     └─ statements
      │  │  │     │  │     │        └─ 0
      │  │  │     │  │     │           ├─ type: IfStatement
      │  │  │     │  │     │           ├─ condition
      │  │  │     │  │     │           │  ├─ type: Identifier
      │  │  │     │  │     │           │  └─ name: isCallback_
      │  │  │     │  │     │           ├─ trueBody
      │  │  │     │  │     │           │  ├─ type: Block
      │  │  │     │  │     │           │  └─ statements
      │  │  │     │  │     │           │     ├─ 0
      │  │  │     │  │     │           │     │  ├─ type: ExpressionStatement
      │  │  │     │  │     │           │     │  └─ expression
      │  │  │     │  │     │           │     │     ├─ type: FunctionCall
      │  │  │     │  │     │           │     │     ├─ expression
      │  │  │     │  │     │           │     │     │  ├─ type: MemberAccess
      │  │  │     │  │     │           │     │     │  ├─ expression
      │  │  │     │  │     │           │     │     │  │  ├─ type: FunctionCall
      │  │  │     │  │     │           │     │     │  │  ├─ expression
      │  │  │     │  │     │           │     │     │  │  │  ├─ type: Identifier
      │  │  │     │  │     │           │     │     │  │  │  └─ name: IDexV2Callbacks
      │  │  │     │  │     │           │     │     │  │  ├─ arguments
      │  │  │     │  │     │           │     │     │  │  │  └─ 0
      │  │  │     │  │     │           │     │     │  │  │     ├─ type: MemberAccess
      │  │  │     │  │     │           │     │     │  │  │     ├─ expression
      │  │  │     │  │     │           │     │     │  │  │     │  ├─ type: Identifier
      │  │  │     │  │     │           │     │     │  │  │     │  └─ name: msg
      │  │  │     │  │     │           │     │     │  │  │     └─ memberName: sender
      │  │  │     │  │     │           │     │     │  │  ├─ names
      │  │  │     │  │     │           │     │     │  │  └─ identifiers
      │  │  │     │  │     │           │     │     │  └─ memberName: dexCallback
      │  │  │     │  │     │           │     │     ├─ arguments
      │  │  │     │  │     │           │     │     │  ├─ 0
      │  │  │     │  │     │           │     │     │  │  ├─ type: Identifier
      │  │  │     │  │     │           │     │     │  │  └─ name: token_
      │  │  │     │  │     │           │     │     │  ├─ 1
      │  │  │     │  │     │           │     │     │  │  ├─ type: FunctionCall
      │  │  │     │  │     │           │     │     │  │  ├─ expression
      │  │  │     │  │     │           │     │     │  │  │  ├─ type: Identifier
      │  │  │     │  │     │           │     │     │  │  │  └─ name: address
      │  │  │     │  │     │           │     │     │  │  ├─ arguments
      │  │  │     │  │     │           │     │     │  │  │  └─ 0
      │  │  │     │  │     │           │     │     │  │  │     ├─ type: Identifier
      │  │  │     │  │     │           │     │     │  │  │     └─ name: this
      │  │  │     │  │     │           │     │     │  │  ├─ names
      │  │  │     │  │     │           │     │     │  │  └─ identifiers
      │  │  │     │  │     │           │     │     │  └─ 2
      │  │  │     │  │     │           │     │     │     ├─ type: FunctionCall
      │  │  │     │  │     │           │     │     │     ├─ expression
      │  │  │     │  │     │           │     │     │     │  ├─ type: ElementaryTypeName
      │  │  │     │  │     │           │     │     │     │  ├─ name: uint256
      │  │  │     │  │     │           │     │     │     │  └─ stateMutability
      │  │  │     │  │     │           │     │     │     ├─ arguments
      │  │  │     │  │     │           │     │     │     │  └─ 0
      │  │  │     │  │     │           │     │     │     │     ├─ type: Identifier
      │  │  │     │  │     │           │     │     │     │     └─ name: netAmount_
      │  │  │     │  │     │           │     │     │     ├─ names
      │  │  │     │  │     │           │     │     │     └─ identifiers
      │  │  │     │  │     │           │     │     ├─ names
      │  │  │     │  │     │           │     │     └─ identifiers
      │  │  │     │  │     │           │     └─ 1
      │  │  │     │  │     │           │        ├─ type: IfStatement
      │  │  │     │  │     │           │        ├─ condition
      │  │  │     │  │     │           │        │  ├─ type: BinaryOperation
      │  │  │     │  │     │           │        │  ├─ operator: <
      │  │  │     │  │     │           │        │  ├─ left
      │  │  │     │  │     │           │        │  │  ├─ type: TupleExpression
      │  │  │     │  │     │           │        │  │  ├─ components
      │  │  │     │  │     │           │        │  │  │  └─ 0
      │  │  │     │  │     │           │        │  │  │     ├─ type: BinaryOperation
      │  │  │     │  │     │           │        │  │  │     ├─ operator: -
      │  │  │     │  │     │           │        │  │  │     ├─ left
      │  │  │     │  │     │           │        │  │  │     │  ├─ type: FunctionCall
      │  │  │     │  │     │           │        │  │  │     │  ├─ expression
      │  │  │     │  │     │           │        │  │  │     │  │  ├─ type: MemberAccess
      │  │  │     │  │     │           │        │  │  │     │  │  ├─ expression
      │  │  │     │  │     │           │        │  │  │     │  │  │  ├─ type: FunctionCall
      │  │  │     │  │     │           │        │  │  │     │  │  │  ├─ expression
      │  │  │     │  │     │           │        │  │  │     │  │  │  │  ├─ type: Identifier
      │  │  │     │  │     │           │        │  │  │     │  │  │  │  └─ name: IERC20
      │  │  │     │  │     │           │        │  │  │     │  │  │  ├─ arguments
      │  │  │     │  │     │           │        │  │  │     │  │  │  │  └─ 0
      │  │  │     │  │     │           │        │  │  │     │  │  │  │     ├─ type: Identifier
      │  │  │     │  │     │           │        │  │  │     │  │  │  │     └─ name: token_
      │  │  │     │  │     │           │        │  │  │     │  │  │  ├─ names
      │  │  │     │  │     │           │        │  │  │     │  │  │  └─ identifiers
      │  │  │     │  │     │           │        │  │  │     │  │  └─ memberName: balanceOf
      │  │  │     │  │     │           │        │  │  │     │  ├─ arguments
      │  │  │     │  │     │           │        │  │  │     │  │  └─ 0
      │  │  │     │  │     │           │        │  │  │     │  │     ├─ type: FunctionCall
      │  │  │     │  │     │           │        │  │  │     │  │     ├─ expression
      │  │  │     │  │     │           │        │  │  │     │  │     │  ├─ type: Identifier
      │  │  │     │  │     │           │        │  │  │     │  │     │  └─ name: address
      │  │  │     │  │     │           │        │  │  │     │  │     ├─ arguments
      │  │  │     │  │     │           │        │  │  │     │  │     │  └─ 0
      │  │  │     │  │     │           │        │  │  │     │  │     │     ├─ type: Identifier
      │  │  │     │  │     │           │        │  │  │     │  │     │     └─ name: this
      │  │  │     │  │     │           │        │  │  │     │  │     ├─ names
      │  │  │     │  │     │           │        │  │  │     │  │     └─ identifiers
      │  │  │     │  │     │           │        │  │  │     │  ├─ names
      │  │  │     │  │     │           │        │  │  │     │  └─ identifiers
      │  │  │     │  │     │           │        │  │  │     └─ right
      │  │  │     │  │     │           │        │  │  │        ├─ type: Identifier
      │  │  │     │  │     │           │        │  │  │        └─ name: tokenBalance_
      │  │  │     │  │     │           │        │  │  └─ isArray: false
      │  │  │     │  │     │           │        │  └─ right
      │  │  │     │  │     │           │        │     ├─ type: FunctionCall
      │  │  │     │  │     │           │        │     ├─ expression
      │  │  │     │  │     │           │        │     │  ├─ type: ElementaryTypeName
      │  │  │     │  │     │           │        │     │  ├─ name: uint256
      │  │  │     │  │     │           │        │     │  └─ stateMutability
      │  │  │     │  │     │           │        │     ├─ arguments
      │  │  │     │  │     │           │        │     │  └─ 0
      │  │  │     │  │     │           │        │     │     ├─ type: Identifier
      │  │  │     │  │     │           │        │     │     └─ name: netAmount_
      │  │  │     │  │     │           │        │     ├─ names
      │  │  │     │  │     │           │        │     └─ identifiers
      │  │  │     │  │     │           │        ├─ trueBody
      │  │  │     │  │     │           │        │  ├─ type: Block
      │  │  │     │  │     │           │        │  └─ statements
      │  │  │     │  │     │           │        │     └─ 0
      │  │  │     │  │     │           │        │        ├─ type: RevertStatement
      │  │  │     │  │     │           │        │        └─ revertCall
      │  │  │     │  │     │           │        │           ├─ type: FunctionCall
      │  │  │     │  │     │           │        │           ├─ expression
      │  │  │     │  │     │           │        │           │  ├─ type: Identifier
      │  │  │     │  │     │           │        │           │  └─ name: FluidDexV2Error
      │  │  │     │  │     │           │        │           ├─ arguments
      │  │  │     │  │     │           │        │           │  └─ 0
      │  │  │     │  │     │           │        │           │     ├─ type: MemberAccess
      │  │  │     │  │     │           │        │           │     ├─ expression
      │  │  │     │  │     │           │        │           │     │  ├─ type: Identifier
      │  │  │     │  │     │           │        │           │     │  └─ name: ErrorTypes
      │  │  │     │  │     │           │        │           │     └─ memberName: DexV2Main__BalanceCheckFailed
      │  │  │     │  │     │           │        │           ├─ names
      │  │  │     │  │     │           │        │           └─ identifiers
      │  │  │     │  │     │           │        └─ falseBody
      │  │  │     │  │     │           └─ falseBody
      │  │  │     │  │     │              ├─ type: ExpressionStatement
      │  │  │     │  │     │              └─ expression
      │  │  │     │  │     │                 ├─ type: FunctionCall
      │  │  │     │  │     │                 ├─ expression
      │  │  │     │  │     │                 │  ├─ type: MemberAccess
      │  │  │     │  │     │                 │  ├─ expression
      │  │  │     │  │     │                 │  │  ├─ type: Identifier
      │  │  │     │  │     │                 │  │  └─ name: SafeTransfer
      │  │  │     │  │     │                 │  └─ memberName: safeTransferFrom
      │  │  │     │  │     │                 ├─ arguments
      │  │  │     │  │     │                 │  ├─ 0
      │  │  │     │  │     │                 │  │  ├─ type: Identifier
      │  │  │     │  │     │                 │  │  └─ name: token_
      │  │  │     │  │     │                 │  ├─ 1
      │  │  │     │  │     │                 │  │  ├─ type: MemberAccess
      │  │  │     │  │     │                 │  │  ├─ expression
      │  │  │     │  │     │                 │  │  │  ├─ type: Identifier
      │  │  │     │  │     │                 │  │  │  └─ name: msg
      │  │  │     │  │     │                 │  │  └─ memberName: sender
      │  │  │     │  │     │                 │  ├─ 2
      │  │  │     │  │     │                 │  │  ├─ type: FunctionCall
      │  │  │     │  │     │                 │  │  ├─ expression
      │  │  │     │  │     │                 │  │  │  ├─ type: Identifier
      │  │  │     │  │     │                 │  │  │  └─ name: address
      │  │  │     │  │     │                 │  │  ├─ arguments
      │  │  │     │  │     │                 │  │  │  └─ 0
      │  │  │     │  │     │                 │  │  │     ├─ type: Identifier
      │  │  │     │  │     │                 │  │  │     └─ name: this
      │  │  │     │  │     │                 │  │  ├─ names
      │  │  │     │  │     │                 │  │  └─ identifiers
      │  │  │     │  │     │                 │  └─ 3
      │  │  │     │  │     │                 │     ├─ type: FunctionCall
      │  │  │     │  │     │                 │     ├─ expression
      │  │  │     │  │     │                 │     │  ├─ type: ElementaryTypeName
      │  │  │     │  │     │                 │     │  ├─ name: uint256
      │  │  │     │  │     │                 │     │  └─ stateMutability
      │  │  │     │  │     │                 │     ├─ arguments
      │  │  │     │  │     │                 │     │  └─ 0
      │  │  │     │  │     │                 │     │     ├─ type: Identifier
      │  │  │     │  │     │                 │     │     └─ name: netAmount_
      │  │  │     │  │     │                 │     ├─ names
      │  │  │     │  │     │                 │     └─ identifiers
      │  │  │     │  │     │                 ├─ names
      │  │  │     │  │     │                 └─ identifiers
      │  │  │     │  │     └─ 1
      │  │  │     │  │        ├─ type: IfStatement
      │  │  │     │  │        ├─ condition
      │  │  │     │  │        │  ├─ type: BinaryOperation
      │  │  │     │  │        │  ├─ operator: !=
      │  │  │     │  │        │  ├─ left
      │  │  │     │  │        │  │  ├─ type: Identifier
      │  │  │     │  │        │  │  └─ name: borrowAmount_
      │  │  │     │  │        │  └─ right
      │  │  │     │  │        │     ├─ type: NumberLiteral
      │  │  │     │  │        │     ├─ number: 0
      │  │  │     │  │        │     └─ subdenomination
      │  │  │     │  │        ├─ trueBody
      │  │  │     │  │        │  ├─ type: ExpressionStatement
      │  │  │     │  │        │  └─ expression
      │  │  │     │  │        │     ├─ type: BinaryOperation
      │  │  │     │  │        │     ├─ operator: +=
      │  │  │     │  │        │     ├─ left
      │  │  │     │  │        │     │  ├─ type: IndexAccess
      │  │  │     │  │        │     │  ├─ base
      │  │  │     │  │        │     │  │  ├─ type: IndexAccess
      │  │  │     │  │        │     │  │  ├─ base
      │  │  │     │  │        │     │  │  │  ├─ type: Identifier
      │  │  │     │  │        │     │  │  │  └─ name: _unaccountedBorrowAmount
      │  │  │     │  │        │     │  │  └─ index
      │  │  │     │  │        │     │  │     ├─ type: Identifier
      │  │  │     │  │        │     │  │     └─ name: BASE_SLOT
      │  │  │     │  │        │     │  └─ index
      │  │  │     │  │        │     │     ├─ type: Identifier
      │  │  │     │  │        │     │     └─ name: token_
      │  │  │     │  │        │     └─ right
      │  │  │     │  │        │        ├─ type: Identifier
      │  │  │     │  │        │        └─ name: borrowAmount_
      │  │  │     │  │        └─ falseBody
      │  │  │     │  └─ falseBody
      │  │  │     │     ├─ type: IfStatement
      │  │  │     │     ├─ condition
      │  │  │     │     │  ├─ type: BinaryOperation
      │  │  │     │     │  ├─ operator: &&
      │  │  │     │     │  ├─ left
      │  │  │     │     │  │  ├─ type: BinaryOperation
      │  │  │     │     │  │  ├─ operator: <
      │  │  │     │     │  │  ├─ left
      │  │  │     │     │  │  │  ├─ type: Identifier
      │  │  │     │     │  │  │  └─ name: netAmount_
      │  │  │     │     │  │  └─ right
      │  │  │     │     │  │     ├─ type: NumberLiteral
      │  │  │     │     │  │     ├─ number: 0
      │  │  │     │     │  │     └─ subdenomination
      │  │  │     │     │  └─ right
      │  │  │     │     │     ├─ type: BinaryOperation
      │  │  │     │     │     ├─ operator: <
      │  │  │     │     │     ├─ left
      │  │  │     │     │     │  ├─ type: FunctionCall
      │  │  │     │     │     │  ├─ expression
      │  │  │     │     │     │  │  ├─ type: ElementaryTypeName
      │  │  │     │     │     │  │  ├─ name: uint256
      │  │  │     │     │     │  │  └─ stateMutability
      │  │  │     │     │     │  ├─ arguments
      │  │  │     │     │     │  │  └─ 0
      │  │  │     │     │     │  │     ├─ type: UnaryOperation
      │  │  │     │     │     │  │     ├─ operator: -
      │  │  │     │     │     │  │     ├─ subExpression
      │  │  │     │     │     │  │     │  ├─ type: Identifier
      │  │  │     │     │     │  │     │  └─ name: netAmount_
      │  │  │     │     │     │  │     └─ isPrefix: true
      │  │  │     │     │     │  ├─ names
      │  │  │     │     │     │  └─ identifiers
      │  │  │     │     │     └─ right
      │  │  │     │     │        ├─ type: Identifier
      │  │  │     │     │        └─ name: tokenBalance_
      │  │  │     │     ├─ trueBody
      │  │  │     │     │  ├─ type: Block
      │  │  │     │     │  └─ statements
      │  │  │     │     │     ├─ 0
      │  │  │     │     │     │  ├─ type: IfStatement
      │  │  │     │     │     │  ├─ condition
      │  │  │     │     │     │  │  ├─ type: BinaryOperation
      │  │  │     │     │     │  │  ├─ operator: !=
      │  │  │     │     │     │  │  ├─ left
      │  │  │     │     │     │  │  │  ├─ type: Identifier
      │  │  │     │     │     │  │  │  └─ name: borrowAmount_
      │  │  │     │     │     │  │  └─ right
      │  │  │     │     │     │  │     ├─ type: NumberLiteral
      │  │  │     │     │     │  │     ├─ number: 0
      │  │  │     │     │     │  │     └─ subdenomination
      │  │  │     │     │     │  ├─ trueBody
      │  │  │     │     │     │  │  ├─ type: ExpressionStatement
      │  │  │     │     │     │  │  └─ expression
      │  │  │     │     │     │  │     ├─ type: BinaryOperation
      │  │  │     │     │     │  │     ├─ operator: +=
      │  │  │     │     │     │  │     ├─ left
      │  │  │     │     │     │  │     │  ├─ type: IndexAccess
      │  │  │     │     │     │  │     │  ├─ base
      │  │  │     │     │     │  │     │  │  ├─ type: IndexAccess
      │  │  │     │     │     │  │     │  │  ├─ base
      │  │  │     │     │     │  │     │  │  │  ├─ type: Identifier
      │  │  │     │     │     │  │     │  │  │  └─ name: _unaccountedBorrowAmount
      │  │  │     │     │     │  │     │  │  └─ index
      │  │  │     │     │     │  │     │  │     ├─ type: Identifier
      │  │  │     │     │     │  │     │  │     └─ name: BASE_SLOT
      │  │  │     │     │     │  │     │  └─ index
      │  │  │     │     │     │  │     │     ├─ type: Identifier
      │  │  │     │     │     │  │     │     └─ name: token_
      │  │  │     │     │     │  │     └─ right
      │  │  │     │     │     │  │        ├─ type: Identifier
      │  │  │     │     │     │  │        └─ name: borrowAmount_
      │  │  │     │     │     │  └─ falseBody
      │  │  │     │     │     ├─ 1
      │  │  │     │     │     │  ├─ type: IfStatement
      │  │  │     │     │     │  ├─ condition
      │  │  │     │     │     │  │  ├─ type: BinaryOperation
      │  │  │     │     │     │  │  ├─ operator: >
      │  │  │     │     │     │  │  ├─ left
      │  │  │     │     │     │  │  │  ├─ type: MemberAccess
      │  │  │     │     │     │  │  │  ├─ expression
      │  │  │     │     │     │  │  │  │  ├─ type: Identifier
      │  │  │     │     │     │  │  │  │  └─ name: msg
      │  │  │     │     │     │  │  │  └─ memberName: value
      │  │  │     │     │     │  │  └─ right
      │  │  │     │     │     │  │     ├─ type: NumberLiteral
      │  │  │     │     │     │  │     ├─ number: 0
      │  │  │     │     │     │  │     └─ subdenomination
      │  │  │     │     │     │  ├─ trueBody
      │  │  │     │     │     │  │  ├─ type: ExpressionStatement
      │  │  │     │     │     │  │  └─ expression
      │  │  │     │     │     │  │     ├─ type: FunctionCall
      │  │  │     │     │     │  │     ├─ expression
      │  │  │     │     │     │  │     │  ├─ type: MemberAccess
      │  │  │     │     │     │  │     │  ├─ expression
      │  │  │     │     │     │  │     │  │  ├─ type: Identifier
      │  │  │     │     │     │  │     │  │  └─ name: SafeTransfer
      │  │  │     │     │     │  │     │  └─ memberName: safeTransferNative
      │  │  │     │     │     │  │     ├─ arguments
      │  │  │     │     │     │  │     │  ├─ 0
      │  │  │     │     │     │  │     │  │  ├─ type: MemberAccess
      │  │  │     │     │     │  │     │  │  ├─ expression
      │  │  │     │     │     │  │     │  │  │  ├─ type: Identifier
      │  │  │     │     │     │  │     │  │  │  └─ name: msg
      │  │  │     │     │     │  │     │  │  └─ memberName: sender
      │  │  │     │     │     │  │     │  └─ 1
      │  │  │     │     │     │  │     │     ├─ type: MemberAccess
      │  │  │     │     │     │  │     │     ├─ expression
      │  │  │     │     │     │  │     │     │  ├─ type: Identifier
      │  │  │     │     │     │  │     │     │  └─ name: msg
      │  │  │     │     │     │  │     │     └─ memberName: value
      │  │  │     │     │     │  │     ├─ names
      │  │  │     │     │     │  │     └─ identifiers
      │  │  │     │     │     │  └─ falseBody
      │  │  │     │     │     └─ 2
      │  │  │     │     │        ├─ type: UncheckedStatement
      │  │  │     │     │        └─ block
      │  │  │     │     │           ├─ type: Block
      │  │  │     │     │           └─ statements
      │  │  │     │     │              └─ 0
      │  │  │     │     │                 ├─ type: IfStatement
      │  │  │     │     │                 ├─ condition
      │  │  │     │     │                 │  ├─ type: BinaryOperation
      │  │  │     │     │                 │  ├─ operator: ==
      │  │  │     │     │                 │  ├─ left
      │  │  │     │     │                 │  │  ├─ type: Identifier
      │  │  │     │     │                 │  │  └─ name: token_
      │  │  │     │     │                 │  └─ right
      │  │  │     │     │                 │     ├─ type: Identifier
      │  │  │     │     │                 │     └─ name: NATIVE_TOKEN
      │  │  │     │     │                 ├─ trueBody
      │  │  │     │     │                 │  ├─ type: ExpressionStatement
      │  │  │     │     │                 │  └─ expression
      │  │  │     │     │                 │     ├─ type: FunctionCall
      │  │  │     │     │                 │     ├─ expression
      │  │  │     │     │                 │     │  ├─ type: MemberAccess
      │  │  │     │     │                 │     │  ├─ expression
      │  │  │     │     │                 │     │  │  ├─ type: Identifier
      │  │  │     │     │                 │     │  │  └─ name: SafeTransfer
      │  │  │     │     │                 │     │  └─ memberName: safeTransferNative
      │  │  │     │     │                 │     ├─ arguments
      │  │  │     │     │                 │     │  ├─ 0
      │  │  │     │     │                 │     │  │  ├─ type: Identifier
      │  │  │     │     │                 │     │  │  └─ name: to_
      │  │  │     │     │                 │     │  └─ 1
      │  │  │     │     │                 │     │     ├─ type: FunctionCall
      │  │  │     │     │                 │     │     ├─ expression
      │  │  │     │     │                 │     │     │  ├─ type: ElementaryTypeName
      │  │  │     │     │                 │     │     │  ├─ name: uint256
      │  │  │     │     │                 │     │     │  └─ stateMutability
      │  │  │     │     │                 │     │     ├─ arguments
      │  │  │     │     │                 │     │     │  └─ 0
      │  │  │     │     │                 │     │     │     ├─ type: UnaryOperation
      │  │  │     │     │                 │     │     │     ├─ operator: -
      │  │  │     │     │                 │     │     │     ├─ subExpression
      │  │  │     │     │                 │     │     │     │  ├─ type: Identifier
      │  │  │     │     │                 │     │     │     │  └─ name: netAmount_
      │  │  │     │     │                 │     │     │     └─ isPrefix: true
      │  │  │     │     │                 │     │     ├─ names
      │  │  │     │     │                 │     │     └─ identifiers
      │  │  │     │     │                 │     ├─ names
      │  │  │     │     │                 │     └─ identifiers
      │  │  │     │     │                 └─ falseBody
      │  │  │     │     │                    ├─ type: ExpressionStatement
      │  │  │     │     │                    └─ expression
      │  │  │     │     │                       ├─ type: FunctionCall
      │  │  │     │     │                       ├─ expression
      │  │  │     │     │                       │  ├─ type: MemberAccess
      │  │  │     │     │                       │  ├─ expression
      │  │  │     │     │                       │  │  ├─ type: Identifier
      │  │  │     │     │                       │  │  └─ name: SafeTransfer
      │  │  │     │     │                       │  └─ memberName: safeTransfer
      │  │  │     │     │                       ├─ arguments
      │  │  │     │     │                       │  ├─ 0
      │  │  │     │     │                       │  │  ├─ type: Identifier
      │  │  │     │     │                       │  │  └─ name: token_
      │  │  │     │     │                       │  ├─ 1
      │  │  │     │     │                       │  │  ├─ type: Identifier
      │  │  │     │     │                       │  │  └─ name: to_
      │  │  │     │     │                       │  └─ 2
      │  │  │     │     │                       │     ├─ type: FunctionCall
      │  │  │     │     │                       │     ├─ expression
      │  │  │     │     │                       │     │  ├─ type: ElementaryTypeName
      │  │  │     │     │                       │     │  ├─ name: uint256
      │  │  │     │     │                       │     │  └─ stateMutability
      │  │  │     │     │                       │     ├─ arguments
      │  │  │     │     │                       │     │  └─ 0
      │  │  │     │     │                       │     │     ├─ type: UnaryOperation
      │  │  │     │     │                       │     │     ├─ operator: -
      │  │  │     │     │                       │     │     ├─ subExpression
      │  │  │     │     │                       │     │     │  ├─ type: Identifier
      │  │  │     │     │                       │     │     │  └─ name: netAmount_
      │  │  │     │     │                       │     │     └─ isPrefix: true
      │  │  │     │     │                       │     ├─ names
      │  │  │     │     │                       │     └─ identifiers
      │  │  │     │     │                       ├─ names
      │  │  │     │     │                       └─ identifiers
      │  │  │     │     └─ falseBody
      │  │  │     │        ├─ type: IfStatement
      │  │  │     │        ├─ condition
      │  │  │     │        │  ├─ type: UnaryOperation
      │  │  │     │        │  ├─ operator: !
      │  │  │     │        │  ├─ subExpression
      │  │  │     │        │  │  ├─ type: TupleExpression
      │  │  │     │        │  │  ├─ components
      │  │  │     │        │  │  │  └─ 0
      │  │  │     │        │  │  │     ├─ type: BinaryOperation
      │  │  │     │        │  │  │     ├─ operator: &&
      │  │  │     │        │  │  │     ├─ left
      │  │  │     │        │  │  │     │  ├─ type: BinaryOperation
      │  │  │     │        │  │  │     │  ├─ operator: ==
      │  │  │     │        │  │  │     │  ├─ left
      │  │  │     │        │  │  │     │  │  ├─ type: Identifier
      │  │  │     │        │  │  │     │  │  └─ name: netSupplyAmount_
      │  │  │     │        │  │  │     │  └─ right
      │  │  │     │        │  │  │     │     ├─ type: NumberLiteral
      │  │  │     │        │  │  │     │     ├─ number: 0
      │  │  │     │        │  │  │     │     └─ subdenomination
      │  │  │     │        │  │  │     └─ right
      │  │  │     │        │  │  │        ├─ type: BinaryOperation
      │  │  │     │        │  │  │        ├─ operator: ==
      │  │  │     │        │  │  │        ├─ left
      │  │  │     │        │  │  │        │  ├─ type: Identifier
      │  │  │     │        │  │  │        │  └─ name: borrowAmount_
      │  │  │     │        │  │  │        └─ right
      │  │  │     │        │  │  │           ├─ type: NumberLiteral
      │  │  │     │        │  │  │           ├─ number: 0
      │  │  │     │        │  │  │           └─ subdenomination
      │  │  │     │        │  │  └─ isArray: false
      │  │  │     │        │  └─ isPrefix: true
      │  │  │     │        ├─ trueBody
      │  │  │     │        │  ├─ type: Block
      │  │  │     │        │  └─ statements
      │  │  │     │        │     └─ 0
      │  │  │     │        │        ├─ type: IfStatement
      │  │  │     │        │        ├─ condition
      │  │  │     │        │        │  ├─ type: UnaryOperation
      │  │  │     │        │        │  ├─ operator: !
      │  │  │     │        │        │  ├─ subExpression
      │  │  │     │        │        │  │  ├─ type: FunctionCall
      │  │  │     │        │        │  │  ├─ expression
      │  │  │     │        │        │  │  │  ├─ type: Identifier
      │  │  │     │        │        │  │  │  └─ name: _callLiquidityLayer
      │  │  │     │        │        │  │  ├─ arguments
      │  │  │     │        │        │  │  │  ├─ 0
      │  │  │     │        │        │  │  │  │  ├─ type: Identifier
      │  │  │     │        │        │  │  │  │  └─ name: token_
      │  │  │     │        │        │  │  │  ├─ 1
      │  │  │     │        │        │  │  │  │  ├─ type: Identifier
      │  │  │     │        │        │  │  │  │  └─ name: netSupplyAmount_
      │  │  │     │        │        │  │  │  ├─ 2
      │  │  │     │        │        │  │  │  │  ├─ type: Identifier
      │  │  │     │        │        │  │  │  │  └─ name: borrowAmount_
      │  │  │     │        │        │  │  │  ├─ 3
      │  │  │     │        │        │  │  │  │  ├─ type: Identifier
      │  │  │     │        │        │  │  │  │  └─ name: to_
      │  │  │     │        │        │  │  │  └─ 4
      │  │  │     │        │        │  │  │     ├─ type: Identifier
      │  │  │     │        │        │  │  │     └─ name: isCallback_
      │  │  │     │        │        │  │  ├─ names
      │  │  │     │        │        │  │  └─ identifiers
      │  │  │     │        │        │  └─ isPrefix: true
      │  │  │     │        │        ├─ trueBody
      │  │  │     │        │        │  ├─ type: Block
      │  │  │     │        │        │  └─ statements
      │  │  │     │        │        │     └─ 0
      │  │  │     │        │        │        ├─ type: IfStatement
      │  │  │     │        │        │        ├─ condition
      │  │  │     │        │        │        │  ├─ type: BinaryOperation
      │  │  │     │        │        │        │  ├─ operator: >
      │  │  │     │        │        │        │  ├─ left
      │  │  │     │        │        │        │  │  ├─ type: Identifier
      │  │  │     │        │        │        │  │  └─ name: netAmount_
      │  │  │     │        │        │        │  └─ right
      │  │  │     │        │        │        │     ├─ type: NumberLiteral
      │  │  │     │        │        │        │     ├─ number: 0
      │  │  │     │        │        │        │     └─ subdenomination
      │  │  │     │        │        │        ├─ trueBody
      │  │  │     │        │        │        │  ├─ type: Block
      │  │  │     │        │        │        │  └─ statements
      │  │  │     │        │        │        │     ├─ 0
      │  │  │     │        │        │        │     │  ├─ type: IfStatement
      │  │  │     │        │        │        │     │  ├─ condition
      │  │  │     │        │        │        │     │  │  ├─ type: BinaryOperation
      │  │  │     │        │        │        │     │  │  ├─ operator: ==
      │  │  │     │        │        │        │     │  │  ├─ left
      │  │  │     │        │        │        │     │  │  │  ├─ type: Identifier
      │  │  │     │        │        │        │     │  │  │  └─ name: token_
      │  │  │     │        │        │        │     │  │  └─ right
      │  │  │     │        │        │        │     │  │     ├─ type: Identifier
      │  │  │     │        │        │        │     │  │     └─ name: NATIVE_TOKEN
      │  │  │     │        │        │        │     │  ├─ trueBody
      │  │  │     │        │        │        │     │  │  ├─ type: Block
      │  │  │     │        │        │        │     │  │  └─ statements
      │  │  │     │        │        │        │     │  └─ falseBody
      │  │  │     │        │        │        │     │     ├─ type: Block
      │  │  │     │        │        │        │     │     └─ statements
      │  │  │     │        │        │        │     │        └─ 0
      │  │  │     │        │        │        │     │           ├─ type: IfStatement
      │  │  │     │        │        │        │     │           ├─ condition
      │  │  │     │        │        │        │     │           │  ├─ type: Identifier
      │  │  │     │        │        │        │     │           │  └─ name: isCallback_
      │  │  │     │        │        │        │     │           ├─ trueBody
      │  │  │     │        │        │        │     │           │  ├─ type: Block
      │  │  │     │        │        │        │     │           │  └─ statements
      │  │  │     │        │        │        │     │           │     ├─ 0
      │  │  │     │        │        │        │     │           │     │  ├─ type: ExpressionStatement
      │  │  │     │        │        │        │     │           │     │  └─ expression
      │  │  │     │        │        │        │     │           │     │     ├─ type: FunctionCall
      │  │  │     │        │        │        │     │           │     │     ├─ expression
      │  │  │     │        │        │        │     │           │     │     │  ├─ type: MemberAccess
      │  │  │     │        │        │        │     │           │     │     │  ├─ expression
      │  │  │     │        │        │        │     │           │     │     │  │  ├─ type: FunctionCall
      │  │  │     │        │        │        │     │           │     │     │  │  ├─ expression
      │  │  │     │        │        │        │     │           │     │     │  │  │  ├─ type: Identifier
      │  │  │     │        │        │        │     │           │     │     │  │  │  └─ name: IDexV2Callbacks
      │  │  │     │        │        │        │     │           │     │     │  │  ├─ arguments
      │  │  │     │        │        │        │     │           │     │     │  │  │  └─ 0
      │  │  │     │        │        │        │     │           │     │     │  │  │     ├─ type: MemberAccess
      │  │  │     │        │        │        │     │           │     │     │  │  │     ├─ expression
      │  │  │     │        │        │        │     │           │     │     │  │  │     │  ├─ type: Identifier
      │  │  │     │        │        │        │     │           │     │     │  │  │     │  └─ name: msg
      │  │  │     │        │        │        │     │           │     │     │  │  │     └─ memberName: sender
      │  │  │     │        │        │        │     │           │     │     │  │  ├─ names
      │  │  │     │        │        │        │     │           │     │     │  │  └─ identifiers
      │  │  │     │        │        │        │     │           │     │     │  └─ memberName: dexCallback
      │  │  │     │        │        │        │     │           │     │     ├─ arguments
      │  │  │     │        │        │        │     │           │     │     │  ├─ 0
      │  │  │     │        │        │        │     │           │     │     │  │  ├─ type: Identifier
      │  │  │     │        │        │        │     │           │     │     │  │  └─ name: token_
      │  │  │     │        │        │        │     │           │     │     │  ├─ 1
      │  │  │     │        │        │        │     │           │     │     │  │  ├─ type: FunctionCall
      │  │  │     │        │        │        │     │           │     │     │  │  ├─ expression
      │  │  │     │        │        │        │     │           │     │     │  │  │  ├─ type: Identifier
      │  │  │     │        │        │        │     │           │     │     │  │  │  └─ name: address
      │  │  │     │        │        │        │     │           │     │     │  │  ├─ arguments
      │  │  │     │        │        │        │     │           │     │     │  │  │  └─ 0
      │  │  │     │        │        │        │     │           │     │     │  │  │     ├─ type: Identifier
      │  │  │     │        │        │        │     │           │     │     │  │  │     └─ name: this
      │  │  │     │        │        │        │     │           │     │     │  │  ├─ names
      │  │  │     │        │        │        │     │           │     │     │  │  └─ identifiers
      │  │  │     │        │        │        │     │           │     │     │  └─ 2
      │  │  │     │        │        │        │     │           │     │     │     ├─ type: FunctionCall
      │  │  │     │        │        │        │     │           │     │     │     ├─ expression
      │  │  │     │        │        │        │     │           │     │     │     │  ├─ type: ElementaryTypeName
      │  │  │     │        │        │        │     │           │     │     │     │  ├─ name: uint256
      │  │  │     │        │        │        │     │           │     │     │     │  └─ stateMutability
      │  │  │     │        │        │        │     │           │     │     │     ├─ arguments
      │  │  │     │        │        │        │     │           │     │     │     │  └─ 0
      │  │  │     │        │        │        │     │           │     │     │     │     ├─ type: Identifier
      │  │  │     │        │        │        │     │           │     │     │     │     └─ name: netAmount_
      │  │  │     │        │        │        │     │           │     │     │     ├─ names
      │  │  │     │        │        │        │     │           │     │     │     └─ identifiers
      │  │  │     │        │        │        │     │           │     │     ├─ names
      │  │  │     │        │        │        │     │           │     │     └─ identifiers
      │  │  │     │        │        │        │     │           │     └─ 1
      │  │  │     │        │        │        │     │           │        ├─ type: IfStatement
      │  │  │     │        │        │        │     │           │        ├─ condition
      │  │  │     │        │        │        │     │           │        │  ├─ type: BinaryOperation
      │  │  │     │        │        │        │     │           │        │  ├─ operator: <
      │  │  │     │        │        │        │     │           │        │  ├─ left
      │  │  │     │        │        │        │     │           │        │  │  ├─ type: TupleExpression
      │  │  │     │        │        │        │     │           │        │  │  ├─ components
      │  │  │     │        │        │        │     │           │        │  │  │  └─ 0
      │  │  │     │        │        │        │     │           │        │  │  │     ├─ type: BinaryOperation
      │  │  │     │        │        │        │     │           │        │  │  │     ├─ operator: -
      │  │  │     │        │        │        │     │           │        │  │  │     ├─ left
      │  │  │     │        │        │        │     │           │        │  │  │     │  ├─ type: FunctionCall
      │  │  │     │        │        │        │     │           │        │  │  │     │  ├─ expression
      │  │  │     │        │        │        │     │           │        │  │  │     │  │  ├─ type: MemberAccess
      │  │  │     │        │        │        │     │           │        │  │  │     │  │  ├─ expression
      │  │  │     │        │        │        │     │           │        │  │  │     │  │  │  ├─ type: FunctionCall
      │  │  │     │        │        │        │     │           │        │  │  │     │  │  │  ├─ expression
      │  │  │     │        │        │        │     │           │        │  │  │     │  │  │  │  ├─ type: Identifier
      │  │  │     │        │        │        │     │           │        │  │  │     │  │  │  │  └─ name: IERC20
      │  │  │     │        │        │        │     │           │        │  │  │     │  │  │  ├─ arguments
      │  │  │     │        │        │        │     │           │        │  │  │     │  │  │  │  └─ 0
      │  │  │     │        │        │        │     │           │        │  │  │     │  │  │  │     ├─ type: Identifier
      │  │  │     │        │        │        │     │           │        │  │  │     │  │  │  │     └─ name: token_
      │  │  │     │        │        │        │     │           │        │  │  │     │  │  │  ├─ names
      │  │  │     │        │        │        │     │           │        │  │  │     │  │  │  └─ identifiers
      │  │  │     │        │        │        │     │           │        │  │  │     │  │  └─ memberName: balanceOf
      │  │  │     │        │        │        │     │           │        │  │  │     │  ├─ arguments
      │  │  │     │        │        │        │     │           │        │  │  │     │  │  └─ 0
      │  │  │     │        │        │        │     │           │        │  │  │     │  │     ├─ type: FunctionCall
      │  │  │     │        │        │        │     │           │        │  │  │     │  │     ├─ expression
      │  │  │     │        │        │        │     │           │        │  │  │     │  │     │  ├─ type: Identifier
      │  │  │     │        │        │        │     │           │        │  │  │     │  │     │  └─ name: address
      │  │  │     │        │        │        │     │           │        │  │  │     │  │     ├─ arguments
      │  │  │     │        │        │        │     │           │        │  │  │     │  │     │  └─ 0
      │  │  │     │        │        │        │     │           │        │  │  │     │  │     │     ├─ type: Identifier
      │  │  │     │        │        │        │     │           │        │  │  │     │  │     │     └─ name: this
      │  │  │     │        │        │        │     │           │        │  │  │     │  │     ├─ names
      │  │  │     │        │        │        │     │           │        │  │  │     │  │     └─ identifiers
      │  │  │     │        │        │        │     │           │        │  │  │     │  ├─ names
      │  │  │     │        │        │        │     │           │        │  │  │     │  └─ identifiers
      │  │  │     │        │        │        │     │           │        │  │  │     └─ right
      │  │  │     │        │        │        │     │           │        │  │  │        ├─ type: Identifier
      │  │  │     │        │        │        │     │           │        │  │  │        └─ name: tokenBalance_
      │  │  │     │        │        │        │     │           │        │  │  └─ isArray: false
      │  │  │     │        │        │        │     │           │        │  └─ right
      │  │  │     │        │        │        │     │           │        │     ├─ type: FunctionCall
      │  │  │     │        │        │        │     │           │        │     ├─ expression
      │  │  │     │        │        │        │     │           │        │     │  ├─ type: ElementaryTypeName
      │  │  │     │        │        │        │     │           │        │     │  ├─ name: uint256
      │  │  │     │        │        │        │     │           │        │     │  └─ stateMutability
      │  │  │     │        │        │        │     │           │        │     ├─ arguments
      │  │  │     │        │        │        │     │           │        │     │  └─ 0
      │  │  │     │        │        │        │     │           │        │     │     ├─ type: Identifier
      │  │  │     │        │        │        │     │           │        │     │     └─ name: netAmount_
      │  │  │     │        │        │        │     │           │        │     ├─ names
      │  │  │     │        │        │        │     │           │        │     └─ identifiers
      │  │  │     │        │        │        │     │           │        ├─ trueBody
      │  │  │     │        │        │        │     │           │        │  ├─ type: Block
      │  │  │     │        │        │        │     │           │        │  └─ statements
      │  │  │     │        │        │        │     │           │        │     └─ 0
      │  │  │     │        │        │        │     │           │        │        ├─ type: RevertStatement
      │  │  │     │        │        │        │     │           │        │        └─ revertCall
      │  │  │     │        │        │        │     │           │        │           ├─ type: FunctionCall
      │  │  │     │        │        │        │     │           │        │           ├─ expression
      │  │  │     │        │        │        │     │           │        │           │  ├─ type: Identifier
      │  │  │     │        │        │        │     │           │        │           │  └─ name: FluidDexV2Error
      │  │  │     │        │        │        │     │           │        │           ├─ arguments
      │  │  │     │        │        │        │     │           │        │           │  └─ 0
      │  │  │     │        │        │        │     │           │        │           │     ├─ type: MemberAccess
      │  │  │     │        │        │        │     │           │        │           │     ├─ expression
      │  │  │     │        │        │        │     │           │        │           │     │  ├─ type: Identifier
      │  │  │     │        │        │        │     │           │        │           │     │  └─ name: ErrorTypes
      │  │  │     │        │        │        │     │           │        │           │     └─ memberName: DexV2Main__BalanceCheckFailed
      │  │  │     │        │        │        │     │           │        │           ├─ names
      │  │  │     │        │        │        │     │           │        │           └─ identifiers
      │  │  │     │        │        │        │     │           │        └─ falseBody
      │  │  │     │        │        │        │     │           └─ falseBody
      │  │  │     │        │        │        │     │              ├─ type: ExpressionStatement
      │  │  │     │        │        │        │     │              └─ expression
      │  │  │     │        │        │        │     │                 ├─ type: FunctionCall
      │  │  │     │        │        │        │     │                 ├─ expression
      │  │  │     │        │        │        │     │                 │  ├─ type: MemberAccess
      │  │  │     │        │        │        │     │                 │  ├─ expression
      │  │  │     │        │        │        │     │                 │  │  ├─ type: Identifier
      │  │  │     │        │        │        │     │                 │  │  └─ name: SafeTransfer
      │  │  │     │        │        │        │     │                 │  └─ memberName: safeTransferFrom
      │  │  │     │        │        │        │     │                 ├─ arguments
      │  │  │     │        │        │        │     │                 │  ├─ 0
      │  │  │     │        │        │        │     │                 │  │  ├─ type: Identifier
      │  │  │     │        │        │        │     │                 │  │  └─ name: token_
      │  │  │     │        │        │        │     │                 │  ├─ 1
      │  │  │     │        │        │        │     │                 │  │  ├─ type: MemberAccess
      │  │  │     │        │        │        │     │                 │  │  ├─ expression
      │  │  │     │        │        │        │     │                 │  │  │  ├─ type: Identifier
      │  │  │     │        │        │        │     │                 │  │  │  └─ name: msg
      │  │  │     │        │        │        │     │                 │  │  └─ memberName: sender
      │  │  │     │        │        │        │     │                 │  ├─ 2
      │  │  │     │        │        │        │     │                 │  │  ├─ type: FunctionCall
      │  │  │     │        │        │        │     │                 │  │  ├─ expression
      │  │  │     │        │        │        │     │                 │  │  │  ├─ type: Identifier
      │  │  │     │        │        │        │     │                 │  │  │  └─ name: address
      │  │  │     │        │        │        │     │                 │  │  ├─ arguments
      │  │  │     │        │        │        │     │                 │  │  │  └─ 0
      │  │  │     │        │        │        │     │                 │  │  │     ├─ type: Identifier
      │  │  │     │        │        │        │     │                 │  │  │     └─ name: this
      │  │  │     │        │        │        │     │                 │  │  ├─ names
      │  │  │     │        │        │        │     │                 │  │  └─ identifiers
      │  │  │     │        │        │        │     │                 │  └─ 3
      │  │  │     │        │        │        │     │                 │     ├─ type: FunctionCall
      │  │  │     │        │        │        │     │                 │     ├─ expression
      │  │  │     │        │        │        │     │                 │     │  ├─ type: ElementaryTypeName
      │  │  │     │        │        │        │     │                 │     │  ├─ name: uint256
      │  │  │     │        │        │        │     │                 │     │  └─ stateMutability
      │  │  │     │        │        │        │     │                 │     ├─ arguments
      │  │  │     │        │        │        │     │                 │     │  └─ 0
      │  │  │     │        │        │        │     │                 │     │     ├─ type: Identifier
      │  │  │     │        │        │        │     │                 │     │     └─ name: netAmount_
      │  │  │     │        │        │        │     │                 │     ├─ names
      │  │  │     │        │        │        │     │                 │     └─ identifiers
      │  │  │     │        │        │        │     │                 ├─ names
      │  │  │     │        │        │        │     │                 └─ identifiers
      │  │  │     │        │        │        │     └─ 1
      │  │  │     │        │        │        │        ├─ type: IfStatement
      │  │  │     │        │        │        │        ├─ condition
      │  │  │     │        │        │        │        │  ├─ type: BinaryOperation
      │  │  │     │        │        │        │        │  ├─ operator: !=
      │  │  │     │        │        │        │        │  ├─ left
      │  │  │     │        │        │        │        │  │  ├─ type: Identifier
      │  │  │     │        │        │        │        │  │  └─ name: borrowAmount_
      │  │  │     │        │        │        │        │  └─ right
      │  │  │     │        │        │        │        │     ├─ type: NumberLiteral
      │  │  │     │        │        │        │        │     ├─ number: 0
      │  │  │     │        │        │        │        │     └─ subdenomination
      │  │  │     │        │        │        │        ├─ trueBody
      │  │  │     │        │        │        │        │  ├─ type: ExpressionStatement
      │  │  │     │        │        │        │        │  └─ expression
      │  │  │     │        │        │        │        │     ├─ type: BinaryOperation
      │  │  │     │        │        │        │        │     ├─ operator: +=
      │  │  │     │        │        │        │        │     ├─ left
      │  │  │     │        │        │        │        │     │  ├─ type: IndexAccess
      │  │  │     │        │        │        │        │     │  ├─ base
      │  │  │     │        │        │        │        │     │  │  ├─ type: IndexAccess
      │  │  │     │        │        │        │        │     │  │  ├─ base
      │  │  │     │        │        │        │        │     │  │  │  ├─ type: Identifier
      │  │  │     │        │        │        │        │     │  │  │  └─ name: _unaccountedBorrowAmount
      │  │  │     │        │        │        │        │     │  │  └─ index
      │  │  │     │        │        │        │        │     │  │     ├─ type: Identifier
      │  │  │     │        │        │        │        │     │  │     └─ name: BASE_SLOT
      │  │  │     │        │        │        │        │     │  └─ index
      │  │  │     │        │        │        │        │     │     ├─ type: Identifier
      │  │  │     │        │        │        │        │     │     └─ name: token_
      │  │  │     │        │        │        │        │     └─ right
      │  │  │     │        │        │        │        │        ├─ type: Identifier
      │  │  │     │        │        │        │        │        └─ name: borrowAmount_
      │  │  │     │        │        │        │        └─ falseBody
      │  │  │     │        │        │        └─ falseBody
      │  │  │     │        │        │           ├─ type: IfStatement
      │  │  │     │        │        │           ├─ condition
      │  │  │     │        │        │           │  ├─ type: BinaryOperation
      │  │  │     │        │        │           │  ├─ operator: <
      │  │  │     │        │        │           │  ├─ left
      │  │  │     │        │        │           │  │  ├─ type: Identifier
      │  │  │     │        │        │           │  │  └─ name: netAmount_
      │  │  │     │        │        │           │  └─ right
      │  │  │     │        │        │           │     ├─ type: NumberLiteral
      │  │  │     │        │        │           │     ├─ number: 0
      │  │  │     │        │        │           │     └─ subdenomination
      │  │  │     │        │        │           ├─ trueBody
      │  │  │     │        │        │           │  ├─ type: Block
      │  │  │     │        │        │           │  └─ statements
      │  │  │     │        │        │           │     ├─ 0
      │  │  │     │        │        │           │     │  ├─ type: IfStatement
      │  │  │     │        │        │           │     │  ├─ condition
      │  │  │     │        │        │           │     │  │  ├─ type: BinaryOperation
      │  │  │     │        │        │           │     │  │  ├─ operator: !=
      │  │  │     │        │        │           │     │  │  ├─ left
      │  │  │     │        │        │           │     │  │  │  ├─ type: Identifier
      │  │  │     │        │        │           │     │  │  │  └─ name: borrowAmount_
      │  │  │     │        │        │           │     │  │  └─ right
      │  │  │     │        │        │           │     │  │     ├─ type: NumberLiteral
      │  │  │     │        │        │           │     │  │     ├─ number: 0
      │  │  │     │        │        │           │     │  │     └─ subdenomination
      │  │  │     │        │        │           │     │  ├─ trueBody
      │  │  │     │        │        │           │     │  │  ├─ type: ExpressionStatement
      │  │  │     │        │        │           │     │  │  └─ expression
      │  │  │     │        │        │           │     │  │     ├─ type: BinaryOperation
      │  │  │     │        │        │           │     │  │     ├─ operator: +=
      │  │  │     │        │        │           │     │  │     ├─ left
      │  │  │     │        │        │           │     │  │     │  ├─ type: IndexAccess
      │  │  │     │        │        │           │     │  │     │  ├─ base
      │  │  │     │        │        │           │     │  │     │  │  ├─ type: IndexAccess
      │  │  │     │        │        │           │     │  │     │  │  ├─ base
      │  │  │     │        │        │           │     │  │     │  │  │  ├─ type: Identifier
      │  │  │     │        │        │           │     │  │     │  │  │  └─ name: _unaccountedBorrowAmount
      │  │  │     │        │        │           │     │  │     │  │  └─ index
      │  │  │     │        │        │           │     │  │     │  │     ├─ type: Identifier
      │  │  │     │        │        │           │     │  │     │  │     └─ name: BASE_SLOT
      │  │  │     │        │        │           │     │  │     │  └─ index
      │  │  │     │        │        │           │     │  │     │     ├─ type: Identifier
      │  │  │     │        │        │           │     │  │     │     └─ name: token_
      │  │  │     │        │        │           │     │  │     └─ right
      │  │  │     │        │        │           │     │  │        ├─ type: Identifier
      │  │  │     │        │        │           │     │  │        └─ name: borrowAmount_
      │  │  │     │        │        │           │     │  └─ falseBody
      │  │  │     │        │        │           │     ├─ 1
      │  │  │     │        │        │           │     │  ├─ type: ExpressionStatement
      │  │  │     │        │        │           │     │  └─ expression
      │  │  │     │        │        │           │     │     ├─ type: BinaryOperation
      │  │  │     │        │        │           │     │     ├─ operator: +=
      │  │  │     │        │        │           │     │     ├─ left
      │  │  │     │        │        │           │     │     │  ├─ type: IndexAccess
      │  │  │     │        │        │           │     │     │  ├─ base
      │  │  │     │        │        │           │     │     │  │  ├─ type: IndexAccess
      │  │  │     │        │        │           │     │     │  │  ├─ base
      │  │  │     │        │        │           │     │     │  │  │  ├─ type: IndexAccess
      │  │  │     │        │        │           │     │     │  │  │  ├─ base
      │  │  │     │        │        │           │     │     │  │  │  │  ├─ type: Identifier
      │  │  │     │        │        │           │     │     │  │  │  │  └─ name: _userStoredTokenAmount
      │  │  │     │        │        │           │     │     │  │  │  └─ index
      │  │  │     │        │        │           │     │     │  │  │     ├─ type: Identifier
      │  │  │     │        │        │           │     │     │  │  │     └─ name: BASE_SLOT
      │  │  │     │        │        │           │     │     │  │  └─ index
      │  │  │     │        │        │           │     │     │  │     ├─ type: Identifier
      │  │  │     │        │        │           │     │     │  │     └─ name: to_
      │  │  │     │        │        │           │     │     │  └─ index
      │  │  │     │        │        │           │     │     │     ├─ type: Identifier
      │  │  │     │        │        │           │     │     │     └─ name: token_
      │  │  │     │        │        │           │     │     └─ right
      │  │  │     │        │        │           │     │        ├─ type: FunctionCall
      │  │  │     │        │        │           │     │        ├─ expression
      │  │  │     │        │        │           │     │        │  ├─ type: ElementaryTypeName
      │  │  │     │        │        │           │     │        │  ├─ name: uint256
      │  │  │     │        │        │           │     │        │  └─ stateMutability
      │  │  │     │        │        │           │     │        ├─ arguments
      │  │  │     │        │        │           │     │        │  └─ 0
      │  │  │     │        │        │           │     │        │     ├─ type: UnaryOperation
      │  │  │     │        │        │           │     │        │     ├─ operator: -
      │  │  │     │        │        │           │     │        │     ├─ subExpression
      │  │  │     │        │        │           │     │        │     │  ├─ type: Identifier
      │  │  │     │        │        │           │     │        │     │  └─ name: netAmount_
      │  │  │     │        │        │           │     │        │     └─ isPrefix: true
      │  │  │     │        │        │           │     │        ├─ names
      │  │  │     │        │        │           │     │        └─ identifiers
      │  │  │     │        │        │           │     └─ 2
      │  │  │     │        │        │           │        ├─ type: EmitStatement
      │  │  │     │        │        │           │        └─ eventCall
      │  │  │     │        │        │           │           ├─ type: FunctionCall
      │  │  │     │        │        │           │           ├─ expression
      │  │  │     │        │        │           │           │  ├─ type: Identifier
      │  │  │     │        │        │           │           │  └─ name: LogSettle
      │  │  │     │        │        │           │           ├─ arguments
      │  │  │     │        │        │           │           │  ├─ 0
      │  │  │     │        │        │           │           │  │  ├─ type: FunctionCall
      │  │  │     │        │        │           │           │  │  ├─ expression
      │  │  │     │        │        │           │           │  │  │  ├─ type: Identifier
      │  │  │     │        │        │           │           │  │  │  └─ name: address
      │  │  │     │        │        │           │           │  │  ├─ arguments
      │  │  │     │        │        │           │           │  │  │  └─ 0
      │  │  │     │        │        │           │           │  │  │     ├─ type: NumberLiteral
      │  │  │     │        │        │           │           │  │  │     ├─ number: 0
      │  │  │     │        │        │           │           │  │  │     └─ subdenomination
      │  │  │     │        │        │           │           │  │  ├─ names
      │  │  │     │        │        │           │           │  │  └─ identifiers
      │  │  │     │        │        │           │           │  ├─ 1
      │  │  │     │        │        │           │           │  │  ├─ type: Identifier
      │  │  │     │        │        │           │           │  │  └─ name: token_
      │  │  │     │        │        │           │           │  ├─ 2
      │  │  │     │        │        │           │           │  │  ├─ type: NumberLiteral
      │  │  │     │        │        │           │           │  │  ├─ number: 0
      │  │  │     │        │        │           │           │  │  └─ subdenomination
      │  │  │     │        │        │           │           │  ├─ 3
      │  │  │     │        │        │           │           │  │  ├─ type: NumberLiteral
      │  │  │     │        │        │           │           │  │  ├─ number: 0
      │  │  │     │        │        │           │           │  │  └─ subdenomination
      │  │  │     │        │        │           │           │  ├─ 4
      │  │  │     │        │        │           │           │  │  ├─ type: UnaryOperation
      │  │  │     │        │        │           │           │  │  ├─ operator: -
      │  │  │     │        │        │           │           │  │  ├─ subExpression
      │  │  │     │        │        │           │           │  │  │  ├─ type: Identifier
      │  │  │     │        │        │           │           │  │  │  └─ name: netAmount_
      │  │  │     │        │        │           │           │  │  └─ isPrefix: true
      │  │  │     │        │        │           │           │  └─ 5
      │  │  │     │        │        │           │           │     ├─ type: Identifier
      │  │  │     │        │        │           │           │     └─ name: to_
      │  │  │     │        │        │           │           ├─ names
      │  │  │     │        │        │           │           └─ identifiers
      │  │  │     │        │        │           └─ falseBody
      │  │  │     │        │        │              ├─ type: Block
      │  │  │     │        │        │              └─ statements
      │  │  │     │        │        │                 └─ 0
      │  │  │     │        │        │                    ├─ type: IfStatement
      │  │  │     │        │        │                    ├─ condition
      │  │  │     │        │        │                    │  ├─ type: BinaryOperation
      │  │  │     │        │        │                    │  ├─ operator: !=
      │  │  │     │        │        │                    │  ├─ left
      │  │  │     │        │        │                    │  │  ├─ type: Identifier
      │  │  │     │        │        │                    │  │  └─ name: borrowAmount_
      │  │  │     │        │        │                    │  └─ right
      │  │  │     │        │        │                    │     ├─ type: NumberLiteral
      │  │  │     │        │        │                    │     ├─ number: 0
      │  │  │     │        │        │                    │     └─ subdenomination
      │  │  │     │        │        │                    ├─ trueBody
      │  │  │     │        │        │                    │  ├─ type: ExpressionStatement
      │  │  │     │        │        │                    │  └─ expression
      │  │  │     │        │        │                    │     ├─ type: BinaryOperation
      │  │  │     │        │        │                    │     ├─ operator: +=
      │  │  │     │        │        │                    │     ├─ left
      │  │  │     │        │        │                    │     │  ├─ type: IndexAccess
      │  │  │     │        │        │                    │     │  ├─ base
      │  │  │     │        │        │                    │     │  │  ├─ type: IndexAccess
      │  │  │     │        │        │                    │     │  │  ├─ base
      │  │  │     │        │        │                    │     │  │  │  ├─ type: Identifier
      │  │  │     │        │        │                    │     │  │  │  └─ name: _unaccountedBorrowAmount
      │  │  │     │        │        │                    │     │  │  └─ index
      │  │  │     │        │        │                    │     │  │     ├─ type: Identifier
      │  │  │     │        │        │                    │     │  │     └─ name: BASE_SLOT
      │  │  │     │        │        │                    │     │  └─ index
      │  │  │     │        │        │                    │     │     ├─ type: Identifier
      │  │  │     │        │        │                    │     │     └─ name: token_
      │  │  │     │        │        │                    │     └─ right
      │  │  │     │        │        │                    │        ├─ type: Identifier
      │  │  │     │        │        │                    │        └─ name: borrowAmount_
      │  │  │     │        │        │                    └─ falseBody
      │  │  │     │        │        └─ falseBody
      │  │  │     │        └─ falseBody
      │  │  │     ├─ 12
      │  │  │     │  ├─ type: IfStatement
      │  │  │     │  ├─ condition
      │  │  │     │  │  ├─ type: BinaryOperation
      │  │  │     │  │  ├─ operator: >
      │  │  │     │  │  ├─ left
      │  │  │     │  │  │  ├─ type: Identifier
      │  │  │     │  │  │  └─ name: netAmount_
      │  │  │     │  │  └─ right
      │  │  │     │  │     ├─ type: NumberLiteral
      │  │  │     │  │     ├─ number: 0
      │  │  │     │  │     └─ subdenomination
      │  │  │     │  ├─ trueBody
      │  │  │     │  │  ├─ type: ExpressionStatement
      │  │  │     │  │  └─ expression
      │  │  │     │  │     ├─ type: FunctionCall
      │  │  │     │  │     ├─ expression
      │  │  │     │  │     │  ├─ type: Identifier
      │  │  │     │  │     │  └─ name: _updateSettledAmountsOnStorage
      │  │  │     │  │     ├─ arguments
      │  │  │     │  │     │  ├─ 0
      │  │  │     │  │     │  │  ├─ type: Identifier
      │  │  │     │  │     │  │  └─ name: token_
      │  │  │     │  │     │  ├─ 1
      │  │  │     │  │     │  │  ├─ type: Identifier
      │  │  │     │  │     │  │  └─ name: supplyAmount_
      │  │  │     │  │     │  ├─ 2
      │  │  │     │  │     │  │  ├─ type: Identifier
      │  │  │     │  │     │  │  └─ name: borrowAmount_
      │  │  │     │  │     │  └─ 3
      │  │  │     │  │     │     ├─ type: Identifier
      │  │  │     │  │     │     └─ name: storeAmount_
      │  │  │     │  │     ├─ names
      │  │  │     │  │     └─ identifiers
      │  │  │     │  └─ falseBody
      │  │  │     └─ 13
      │  │  │        ├─ type: EmitStatement
      │  │  │        └─ eventCall
      │  │  │           ├─ type: FunctionCall
      │  │  │           ├─ expression
      │  │  │           │  ├─ type: Identifier
      │  │  │           │  └─ name: LogSettle
      │  │  │           ├─ arguments
      │  │  │           │  ├─ 0
      │  │  │           │  │  ├─ type: MemberAccess
      │  │  │           │  │  ├─ expression
      │  │  │           │  │  │  ├─ type: Identifier
      │  │  │           │  │  │  └─ name: msg
      │  │  │           │  │  └─ memberName: sender
      │  │  │           │  ├─ 1
      │  │  │           │  │  ├─ type: Identifier
      │  │  │           │  │  └─ name: token_
      │  │  │           │  ├─ 2
      │  │  │           │  │  ├─ type: Identifier
      │  │  │           │  │  └─ name: supplyAmount_
      │  │  │           │  ├─ 3
      │  │  │           │  │  ├─ type: Identifier
      │  │  │           │  │  └─ name: borrowAmount_
      │  │  │           │  ├─ 4
      │  │  │           │  │  ├─ type: Identifier
      │  │  │           │  │  └─ name: storeAmount_
      │  │  │           │  └─ 5
      │  │  │           │     ├─ type: Identifier
      │  │  │           │     └─ name: to_
      │  │  │           ├─ names
      │  │  │           └─ identifiers
      │  │  ├─ visibility: external
      │  │  ├─ modifiers
      │  │  │  ├─ 0
      │  │  │  │  ├─ type: ModifierInvocation
      │  │  │  │  ├─ name: _onlyAfterOperationStarted
      │  │  │  │  └─ arguments
      │  │  │  └─ 1
      │  │  │     ├─ type: ModifierInvocation
      │  │  │     ├─ name: _reentrancyLock
      │  │  │     └─ arguments
      │  │  ├─ override
      │  │  ├─ isConstructor: false
      │  │  ├─ isReceiveEther: false
      │  │  ├─ isFallback: false
      │  │  ├─ isVirtual: false
      │  │  └─ stateMutability: payable
      │  ├─ 4
      │  │  ├─ type: FunctionDefinition
      │  │  ├─ name: operateAdmin
      │  │  ├─ parameters
      │  │  │  ├─ 0
      │  │  │  │  ├─ type: VariableDeclaration
      │  │  │  │  ├─ typeName
      │  │  │  │  │  ├─ type: ElementaryTypeName
      │  │  │  │  │  ├─ name: uint256
      │  │  │  │  │  └─ stateMutability
      │  │  │  │  ├─ name: dexType_
      │  │  │  │  ├─ identifier
      │  │  │  │  │  ├─ type: Identifier
      │  │  │  │  │  └─ name: dexType_
      │  │  │  │  ├─ storageLocation
      │  │  │  │  ├─ isStateVar: false
      │  │  │  │  ├─ isIndexed: false
      │  │  │  │  └─ expression
      │  │  │  ├─ 1
      │  │  │  │  ├─ type: VariableDeclaration
      │  │  │  │  ├─ typeName
      │  │  │  │  │  ├─ type: ElementaryTypeName
      │  │  │  │  │  ├─ name: uint256
      │  │  │  │  │  └─ stateMutability
      │  │  │  │  ├─ name: implementationId_
      │  │  │  │  ├─ identifier
      │  │  │  │  │  ├─ type: Identifier
      │  │  │  │  │  └─ name: implementationId_
      │  │  │  │  ├─ storageLocation
      │  │  │  │  ├─ isStateVar: false
      │  │  │  │  ├─ isIndexed: false
      │  │  │  │  └─ expression
      │  │  │  └─ 2
      │  │  │     ├─ type: VariableDeclaration
      │  │  │     ├─ typeName
      │  │  │     │  ├─ type: ElementaryTypeName
      │  │  │     │  ├─ name: bytes
      │  │  │     │  └─ stateMutability
      │  │  │     ├─ name: data_
      │  │  │     ├─ identifier
      │  │  │     │  ├─ type: Identifier
      │  │  │     │  └─ name: data_
      │  │  │     ├─ storageLocation: memory
      │  │  │     ├─ isStateVar: false
      │  │  │     ├─ isIndexed: false
      │  │  │     └─ expression
      │  │  ├─ returnParameters
      │  │  │  └─ 0
      │  │  │     ├─ type: VariableDeclaration
      │  │  │     ├─ typeName
      │  │  │     │  ├─ type: ElementaryTypeName
      │  │  │     │  ├─ name: bytes
      │  │  │     │  └─ stateMutability
      │  │  │     ├─ name: returnData_
      │  │  │     ├─ identifier
      │  │  │     │  ├─ type: Identifier
      │  │  │     │  └─ name: returnData_
      │  │  │     ├─ storageLocation: memory
      │  │  │     ├─ isStateVar: false
      │  │  │     ├─ isIndexed: false
      │  │  │     └─ expression
      │  │  ├─ body
      │  │  │  ├─ type: Block
      │  │  │  └─ statements
      │  │  │     ├─ 0
      │  │  │     │  ├─ type: VariableDeclarationStatement
      │  │  │     │  ├─ variables
      │  │  │     │  │  └─ 0
      │  │  │     │  │     ├─ type: VariableDeclaration
      │  │  │     │  │     ├─ typeName
      │  │  │     │  │     │  ├─ type: ElementaryTypeName
      │  │  │     │  │     │  ├─ name: address
      │  │  │     │  │     │  └─ stateMutability
      │  │  │     │  │     ├─ name: dexAdminImplementationAddress_
      │  │  │     │  │     ├─ identifier
      │  │  │     │  │     │  ├─ type: Identifier
      │  │  │     │  │     │  └─ name: dexAdminImplementationAddress_
      │  │  │     │  │     ├─ storageLocation
      │  │  │     │  │     ├─ isStateVar: false
      │  │  │     │  │     ├─ isIndexed: false
      │  │  │     │  │     └─ expression
      │  │  │     │  └─ initialValue
      │  │  │     │     ├─ type: IndexAccess
      │  │  │     │     ├─ base
      │  │  │     │     │  ├─ type: IndexAccess
      │  │  │     │     │  ├─ base
      │  │  │     │     │  │  ├─ type: IndexAccess
      │  │  │     │     │  │  ├─ base
      │  │  │     │     │  │  │  ├─ type: Identifier
      │  │  │     │     │  │  │  └─ name: _dexTypeToAdminImplementation
      │  │  │     │     │  │  └─ index
      │  │  │     │     │  │     ├─ type: Identifier
      │  │  │     │     │  │     └─ name: BASE_SLOT
      │  │  │     │     │  └─ index
      │  │  │     │     │     ├─ type: Identifier
      │  │  │     │     │     └─ name: dexType_
      │  │  │     │     └─ index
      │  │  │     │        ├─ type: Identifier
      │  │  │     │        └─ name: implementationId_
      │  │  │     ├─ 1
      │  │  │     │  ├─ type: IfStatement
      │  │  │     │  ├─ condition
      │  │  │     │  │  ├─ type: BinaryOperation
      │  │  │     │  │  ├─ operator: ==
      │  │  │     │  │  ├─ left
      │  │  │     │  │  │  ├─ type: Identifier
      │  │  │     │  │  │  └─ name: dexAdminImplementationAddress_
      │  │  │     │  │  └─ right
      │  │  │     │  │     ├─ type: FunctionCall
      │  │  │     │  │     ├─ expression
      │  │  │     │  │     │  ├─ type: Identifier
      │  │  │     │  │     │  └─ name: address
      │  │  │     │  │     ├─ arguments
      │  │  │     │  │     │  └─ 0
      │  │  │     │  │     │     ├─ type: NumberLiteral
      │  │  │     │  │     │     ├─ number: 0
      │  │  │     │  │     │     └─ subdenomination
      │  │  │     │  │     ├─ names
      │  │  │     │  │     └─ identifiers
      │  │  │     │  ├─ trueBody
      │  │  │     │  │  ├─ type: Block
      │  │  │     │  │  └─ statements
      │  │  │     │  │     └─ 0
      │  │  │     │  │        ├─ type: RevertStatement
      │  │  │     │  │        └─ revertCall
      │  │  │     │  │           ├─ type: FunctionCall
      │  │  │     │  │           ├─ expression
      │  │  │     │  │           │  ├─ type: Identifier
      │  │  │     │  │           │  └─ name: FluidDexV2Error
      │  │  │     │  │           ├─ arguments
      │  │  │     │  │           │  └─ 0
      │  │  │     │  │           │     ├─ type: MemberAccess
      │  │  │     │  │           │     ├─ expression
      │  │  │     │  │           │     │  ├─ type: Identifier
      │  │  │     │  │           │     │  └─ name: ErrorTypes
      │  │  │     │  │           │     └─ memberName: DexV2Main__AdminImplementationNotSet
      │  │  │     │  │           ├─ names
      │  │  │     │  │           └─ identifiers
      │  │  │     │  └─ falseBody
      │  │  │     ├─ 2
      │  │  │     │  ├─ type: VariableDeclarationStatement
      │  │  │     │  ├─ variables
      │  │  │     │  │  └─ 0
      │  │  │     │  │     ├─ type: VariableDeclaration
      │  │  │     │  │     ├─ typeName
      │  │  │     │  │     │  ├─ type: ElementaryTypeName
      │  │  │     │  │     │  ├─ name: bool
      │  │  │     │  │     │  └─ stateMutability
      │  │  │     │  │     ├─ name: success_
      │  │  │     │  │     ├─ identifier
      │  │  │     │  │     │  ├─ type: Identifier
      │  │  │     │  │     │  └─ name: success_
      │  │  │     │  │     ├─ storageLocation
      │  │  │     │  │     ├─ isStateVar: false
      │  │  │     │  │     ├─ isIndexed: false
      │  │  │     │  │     └─ expression
      │  │  │     │  └─ initialValue
      │  │  │     ├─ 3
      │  │  │     │  ├─ type: ExpressionStatement
      │  │  │     │  └─ expression
      │  │  │     │     ├─ type: BinaryOperation
      │  │  │     │     ├─ operator: =
      │  │  │     │     ├─ left
      │  │  │     │     │  ├─ type: TupleExpression
      │  │  │     │     │  ├─ components
      │  │  │     │     │  │  ├─ 0
      │  │  │     │     │  │  │  ├─ type: Identifier
      │  │  │     │     │  │  │  └─ name: success_
      │  │  │     │     │  │  └─ 1
      │  │  │     │     │  │     ├─ type: Identifier
      │  │  │     │     │  │     └─ name: returnData_
      │  │  │     │     │  └─ isArray: false
      │  │  │     │     └─ right
      │  │  │     │        ├─ type: FunctionCall
      │  │  │     │        ├─ expression
      │  │  │     │        │  ├─ type: MemberAccess
      │  │  │     │        │  ├─ expression
      │  │  │     │        │  │  ├─ type: Identifier
      │  │  │     │        │  │  └─ name: dexAdminImplementationAddress_
      │  │  │     │        │  └─ memberName: delegatecall
      │  │  │     │        ├─ arguments
      │  │  │     │        │  └─ 0
      │  │  │     │        │     ├─ type: Identifier
      │  │  │     │        │     └─ name: data_
      │  │  │     │        ├─ names
      │  │  │     │        └─ identifiers
      │  │  │     ├─ 4
      │  │  │     │  ├─ type: IfStatement
      │  │  │     │  ├─ condition
      │  │  │     │  │  ├─ type: UnaryOperation
      │  │  │     │  │  ├─ operator: !
      │  │  │     │  │  ├─ subExpression
      │  │  │     │  │  │  ├─ type: Identifier
      │  │  │     │  │  │  └─ name: success_
      │  │  │     │  │  └─ isPrefix: true
      │  │  │     │  ├─ trueBody
      │  │  │     │  │  ├─ type: Block
      │  │  │     │  │  └─ statements
      │  │  │     │  │     └─ 0
      │  │  │     │  │        ├─ type: InlineAssemblyStatement
      │  │  │     │  │        ├─ language
      │  │  │     │  │        ├─ flags
      │  │  │     │  │        └─ body
      │  │  │     │  │           ├─ type: AssemblyBlock
      │  │  │     │  │           └─ operations
      │  │  │     │  │              └─ 0
      │  │  │     │  │                 ├─ type: AssemblyCall
      │  │  │     │  │                 ├─ functionName: revert
      │  │  │     │  │                 └─ arguments
      │  │  │     │  │                    ├─ 0
      │  │  │     │  │                    │  ├─ type: AssemblyCall
      │  │  │     │  │                    │  ├─ functionName: add
      │  │  │     │  │                    │  └─ arguments
      │  │  │     │  │                    │     ├─ 0
      │  │  │     │  │                    │     │  ├─ type: AssemblyCall
      │  │  │     │  │                    │     │  ├─ functionName: returnData_
      │  │  │     │  │                    │     │  └─ arguments
      │  │  │     │  │                    │     └─ 1
      │  │  │     │  │                    │        ├─ type: DecimalNumber
      │  │  │     │  │                    │        └─ value: 32
      │  │  │     │  │                    └─ 1
      │  │  │     │  │                       ├─ type: AssemblyCall
      │  │  │     │  │                       ├─ functionName: mload
      │  │  │     │  │                       └─ arguments
      │  │  │     │  │                          └─ 0
      │  │  │     │  │                             ├─ type: AssemblyCall
      │  │  │     │  │                             ├─ functionName: returnData_
      │  │  │     │  │                             └─ arguments
      │  │  │     │  └─ falseBody
      │  │  │     └─ 5
      │  │  │        ├─ type: EmitStatement
      │  │  │        └─ eventCall
      │  │  │           ├─ type: FunctionCall
      │  │  │           ├─ expression
      │  │  │           │  ├─ type: Identifier
      │  │  │           │  └─ name: LogOperateAdmin
      │  │  │           ├─ arguments
      │  │  │           │  ├─ 0
      │  │  │           │  │  ├─ type: MemberAccess
      │  │  │           │  │  ├─ expression
      │  │  │           │  │  │  ├─ type: Identifier
      │  │  │           │  │  │  └─ name: msg
      │  │  │           │  │  └─ memberName: sender
      │  │  │           │  ├─ 1
      │  │  │           │  │  ├─ type: Identifier
      │  │  │           │  │  └─ name: dexType_
      │  │  │           │  └─ 2
      │  │  │           │     ├─ type: Identifier
      │  │  │           │     └─ name: implementationId_
      │  │  │           ├─ names
      │  │  │           └─ identifiers
      │  │  ├─ visibility: external
      │  │  ├─ modifiers
      │  │  │  └─ 0
      │  │  │     ├─ type: ModifierInvocation
      │  │  │     ├─ name: onlyAuths
      │  │  │     └─ arguments
      │  │  ├─ override
      │  │  ├─ isConstructor: false
      │  │  ├─ isReceiveEther: false
      │  │  ├─ isFallback: false
      │  │  ├─ isVirtual: false
      │  │  └─ stateMutability
      │  ├─ 5
      │  │  ├─ type: FunctionDefinition
      │  │  ├─ name: liquidityCallback
      │  │  ├─ parameters
      │  │  │  ├─ 0
      │  │  │  │  ├─ type: VariableDeclaration
      │  │  │  │  ├─ typeName
      │  │  │  │  │  ├─ type: ElementaryTypeName
      │  │  │  │  │  ├─ name: address
      │  │  │  │  │  └─ stateMutability
      │  │  │  │  ├─ name: token_
      │  │  │  │  ├─ identifier
      │  │  │  │  │  ├─ type: Identifier
      │  │  │  │  │  └─ name: token_
      │  │  │  │  ├─ storageLocation
      │  │  │  │  ├─ isStateVar: false
      │  │  │  │  ├─ isIndexed: false
      │  │  │  │  └─ expression
      │  │  │  ├─ 1
      │  │  │  │  ├─ type: VariableDeclaration
      │  │  │  │  ├─ typeName
      │  │  │  │  │  ├─ type: ElementaryTypeName
      │  │  │  │  │  ├─ name: uint
      │  │  │  │  │  └─ stateMutability
      │  │  │  │  ├─ name: amount_
      │  │  │  │  ├─ identifier
      │  │  │  │  │  ├─ type: Identifier
      │  │  │  │  │  └─ name: amount_
      │  │  │  │  ├─ storageLocation
      │  │  │  │  ├─ isStateVar: false
      │  │  │  │  ├─ isIndexed: false
      │  │  │  │  └─ expression
      │  │  │  └─ 2
      │  │  │     ├─ type: VariableDeclaration
      │  │  │     ├─ typeName
      │  │  │     │  ├─ type: ElementaryTypeName
      │  │  │     │  ├─ name: bytes
      │  │  │     │  └─ stateMutability
      │  │  │     ├─ name: data_
      │  │  │     ├─ identifier
      │  │  │     │  ├─ type: Identifier
      │  │  │     │  └─ name: data_
      │  │  │     ├─ storageLocation: calldata
      │  │  │     ├─ isStateVar: false
      │  │  │     ├─ isIndexed: false
      │  │  │     └─ expression
      │  │  ├─ returnParameters
      │  │  ├─ body
      │  │  │  ├─ type: Block
      │  │  │  └─ statements
      │  │  │     ├─ 0
      │  │  │     │  ├─ type: IfStatement
      │  │  │     │  ├─ condition
      │  │  │     │  │  ├─ type: BinaryOperation
      │  │  │     │  │  ├─ operator: !=
      │  │  │     │  │  ├─ left
      │  │  │     │  │  │  ├─ type: MemberAccess
      │  │  │     │  │  │  ├─ expression
      │  │  │     │  │  │  │  ├─ type: Identifier
      │  │  │     │  │  │  │  └─ name: msg
      │  │  │     │  │  │  └─ memberName: sender
      │  │  │     │  │  └─ right
      │  │  │     │  │     ├─ type: FunctionCall
      │  │  │     │  │     ├─ expression
      │  │  │     │  │     │  ├─ type: Identifier
      │  │  │     │  │     │  └─ name: address
      │  │  │     │  │     ├─ arguments
      │  │  │     │  │     │  └─ 0
      │  │  │     │  │     │     ├─ type: Identifier
      │  │  │     │  │     │     └─ name: LIQUIDITY
      │  │  │     │  │     ├─ names
      │  │  │     │  │     └─ identifiers
      │  │  │     │  ├─ trueBody
      │  │  │     │  │  ├─ type: Block
      │  │  │     │  │  └─ statements
      │  │  │     │  │     └─ 0
      │  │  │     │  │        ├─ type: RevertStatement
      │  │  │     │  │        └─ revertCall
      │  │  │     │  │           ├─ type: FunctionCall
      │  │  │     │  │           ├─ expression
      │  │  │     │  │           │  ├─ type: Identifier
      │  │  │     │  │           │  └─ name: FluidDexV2Error
      │  │  │     │  │           ├─ arguments
      │  │  │     │  │           │  └─ 0
      │  │  │     │  │           │     ├─ type: MemberAccess
      │  │  │     │  │           │     ├─ expression
      │  │  │     │  │           │     │  ├─ type: Identifier
      │  │  │     │  │           │     │  └─ name: ErrorTypes
      │  │  │     │  │           │     └─ memberName: DexV2Main__UnauthorizedLiquidityCallback
      │  │  │     │  │           ├─ names
      │  │  │     │  │           └─ identifiers
      │  │  │     │  └─ falseBody
      │  │  │     ├─ 1
      │  │  │     │  ├─ type: VariableDeclarationStatement
      │  │  │     │  ├─ variables
      │  │  │     │  │  ├─ 0
      │  │  │     │  │  │  ├─ type: VariableDeclaration
      │  │  │     │  │  │  ├─ name: dexIdentifier_
      │  │  │     │  │  │  ├─ identifier
      │  │  │     │  │  │  │  ├─ type: Identifier
      │  │  │     │  │  │  │  └─ name: dexIdentifier_
      │  │  │     │  │  │  ├─ typeName
      │  │  │     │  │  │  │  ├─ type: ElementaryTypeName
      │  │  │     │  │  │  │  ├─ name: bytes32
      │  │  │     │  │  │  │  └─ stateMutability
      │  │  │     │  │  │  ├─ storageLocation
      │  │  │     │  │  │  ├─ isStateVar: false
      │  │  │     │  │  │  ├─ isIndexed: false
      │  │  │     │  │  │  └─ expression
      │  │  │     │  │  └─ 1
      │  │  │     │  │     ├─ type: VariableDeclaration
      │  │  │     │  │     ├─ name: actionIdentifier_
      │  │  │     │  │     ├─ identifier
      │  │  │     │  │     │  ├─ type: Identifier
      │  │  │     │  │     │  └─ name: actionIdentifier_
      │  │  │     │  │     ├─ typeName
      │  │  │     │  │     │  ├─ type: ElementaryTypeName
      │  │  │     │  │     │  ├─ name: bytes32
      │  │  │     │  │     │  └─ stateMutability
      │  │  │     │  │     ├─ storageLocation
      │  │  │     │  │     ├─ isStateVar: false
      │  │  │     │  │     ├─ isIndexed: false
      │  │  │     │  │     └─ expression
      │  │  │     │  └─ initialValue
      │  │  │     │     ├─ type: FunctionCall
      │  │  │     │     ├─ expression
      │  │  │     │     │  ├─ type: MemberAccess
      │  │  │     │     │  ├─ expression
      │  │  │     │     │  │  ├─ type: Identifier
      │  │  │     │     │  │  └─ name: abi
      │  │  │     │     │  └─ memberName: decode
      │  │  │     │     ├─ arguments
      │  │  │     │     │  ├─ 0
      │  │  │     │     │  │  ├─ type: Identifier
      │  │  │     │     │  │  └─ name: data_
      │  │  │     │     │  └─ 1
      │  │  │     │     │     ├─ type: TupleExpression
      │  │  │     │     │     ├─ components
      │  │  │     │     │     │  ├─ 0
      │  │  │     │     │     │  │  ├─ type: ElementaryTypeName
      │  │  │     │     │     │  │  ├─ name: bytes32
      │  │  │     │     │     │  │  └─ stateMutability
      │  │  │     │     │     │  └─ 1
      │  │  │     │     │     │     ├─ type: ElementaryTypeName
      │  │  │     │     │     │     ├─ name: bytes32
      │  │  │     │     │     │     └─ stateMutability
      │  │  │     │     │     └─ isArray: false
      │  │  │     │     ├─ names
      │  │  │     │     └─ identifiers
      │  │  │     ├─ 2
      │  │  │     │  ├─ type: IfStatement
      │  │  │     │  ├─ condition
      │  │  │     │  │  ├─ type: BinaryOperation
      │  │  │     │  │  ├─ operator: !=
      │  │  │     │  │  ├─ left
      │  │  │     │  │  │  ├─ type: Identifier
      │  │  │     │  │  │  └─ name: dexIdentifier_
      │  │  │     │  │  └─ right
      │  │  │     │  │     ├─ type: Identifier
      │  │  │     │  │     └─ name: DEXV2_IDENTIFIER
      │  │  │     │  ├─ trueBody
      │  │  │     │  │  ├─ type: Block
      │  │  │     │  │  └─ statements
      │  │  │     │  │     └─ 0
      │  │  │     │  │        ├─ type: RevertStatement
      │  │  │     │  │        └─ revertCall
      │  │  │     │  │           ├─ type: FunctionCall
      │  │  │     │  │           ├─ expression
      │  │  │     │  │           │  ├─ type: Identifier
      │  │  │     │  │           │  └─ name: FluidDexV2Error
      │  │  │     │  │           ├─ arguments
      │  │  │     │  │           │  └─ 0
      │  │  │     │  │           │     ├─ type: MemberAccess
      │  │  │     │  │           │     ├─ expression
      │  │  │     │  │           │     │  ├─ type: Identifier
      │  │  │     │  │           │     │  └─ name: ErrorTypes
      │  │  │     │  │           │     └─ memberName: DexV2Main__InvalidDexIdentifier
      │  │  │     │  │           ├─ names
      │  │  │     │  │           └─ identifiers
      │  │  │     │  └─ falseBody
      │  │  │     └─ 3
      │  │  │        ├─ type: IfStatement
      │  │  │        ├─ condition
      │  │  │        │  ├─ type: BinaryOperation
      │  │  │        │  ├─ operator: ==
      │  │  │        │  ├─ left
      │  │  │        │  │  ├─ type: Identifier
      │  │  │        │  │  └─ name: actionIdentifier_
      │  │  │        │  └─ right
      │  │  │        │     ├─ type: Identifier
      │  │  │        │     └─ name: SETTLE_ACTION_IDENTIFIER
      │  │  │        ├─ trueBody
      │  │  │        │  ├─ type: Block
      │  │  │        │  └─ statements
      │  │  │        │     ├─ 0
      │  │  │        │     │  ├─ type: VariableDeclarationStatement
      │  │  │        │     │  ├─ variables
      │  │  │        │     │  │  ├─ 0
      │  │  │        │     │  │  ├─ 1
      │  │  │        │     │  │  ├─ 2
      │  │  │        │     │  │  │  ├─ type: VariableDeclaration
      │  │  │        │     │  │  │  ├─ name: amountToSend_
      │  │  │        │     │  │  │  ├─ identifier
      │  │  │        │     │  │  │  │  ├─ type: Identifier
      │  │  │        │     │  │  │  │  └─ name: amountToSend_
      │  │  │        │     │  │  │  ├─ typeName
      │  │  │        │     │  │  │  │  ├─ type: ElementaryTypeName
      │  │  │        │     │  │  │  │  ├─ name: uint256
      │  │  │        │     │  │  │  │  └─ stateMutability
      │  │  │        │     │  │  │  ├─ storageLocation
      │  │  │        │     │  │  │  ├─ isStateVar: false
      │  │  │        │     │  │  │  ├─ isIndexed: false
      │  │  │        │     │  │  │  └─ expression
      │  │  │        │     │  │  ├─ 3
      │  │  │        │     │  │  │  ├─ type: VariableDeclaration
      │  │  │        │     │  │  │  ├─ name: isCallback_
      │  │  │        │     │  │  │  ├─ identifier
      │  │  │        │     │  │  │  │  ├─ type: Identifier
      │  │  │        │     │  │  │  │  └─ name: isCallback_
      │  │  │        │     │  │  │  ├─ typeName
      │  │  │        │     │  │  │  │  ├─ type: ElementaryTypeName
      │  │  │        │     │  │  │  │  ├─ name: bool
      │  │  │        │     │  │  │  │  └─ stateMutability
      │  │  │        │     │  │  │  ├─ storageLocation
      │  │  │        │     │  │  │  ├─ isStateVar: false
      │  │  │        │     │  │  │  ├─ isIndexed: false
      │  │  │        │     │  │  │  └─ expression
      │  │  │        │     │  │  └─ 4
      │  │  │        │     │  │     ├─ type: VariableDeclaration
      │  │  │        │     │  │     ├─ name: from_
      │  │  │        │     │  │     ├─ identifier
      │  │  │        │     │  │     │  ├─ type: Identifier
      │  │  │        │     │  │     │  └─ name: from_
      │  │  │        │     │  │     ├─ typeName
      │  │  │        │     │  │     │  ├─ type: ElementaryTypeName
      │  │  │        │     │  │     │  ├─ name: address
      │  │  │        │     │  │     │  └─ stateMutability
      │  │  │        │     │  │     ├─ storageLocation
      │  │  │        │     │  │     ├─ isStateVar: false
      │  │  │        │     │  │     ├─ isIndexed: false
      │  │  │        │     │  │     └─ expression
      │  │  │        │     │  └─ initialValue
      │  │  │        │     │     ├─ type: FunctionCall
      │  │  │        │     │     ├─ expression
      │  │  │        │     │     │  ├─ type: MemberAccess
      │  │  │        │     │     │  ├─ expression
      │  │  │        │     │     │  │  ├─ type: Identifier
      │  │  │        │     │     │  │  └─ name: abi
      │  │  │        │     │     │  └─ memberName: decode
      │  │  │        │     │     ├─ arguments
      │  │  │        │     │     │  ├─ 0
      │  │  │        │     │     │  │  ├─ type: Identifier
      │  │  │        │     │     │  │  └─ name: data_
      │  │  │        │     │     │  └─ 1
      │  │  │        │     │     │     ├─ type: TupleExpression
      │  │  │        │     │     │     ├─ components
      │  │  │        │     │     │     │  ├─ 0
      │  │  │        │     │     │     │  │  ├─ type: ElementaryTypeName
      │  │  │        │     │     │     │  │  ├─ name: bytes32
      │  │  │        │     │     │     │  │  └─ stateMutability
      │  │  │        │     │     │     │  ├─ 1
      │  │  │        │     │     │     │  │  ├─ type: ElementaryTypeName
      │  │  │        │     │     │     │  │  ├─ name: bytes32
      │  │  │        │     │     │     │  │  └─ stateMutability
      │  │  │        │     │     │     │  ├─ 2
      │  │  │        │     │     │     │  │  ├─ type: ElementaryTypeName
      │  │  │        │     │     │     │  │  ├─ name: uint256
      │  │  │        │     │     │     │  │  └─ stateMutability
      │  │  │        │     │     │     │  ├─ 3
      │  │  │        │     │     │     │  │  ├─ type: ElementaryTypeName
      │  │  │        │     │     │     │  │  ├─ name: bool
      │  │  │        │     │     │     │  │  └─ stateMutability
      │  │  │        │     │     │     │  └─ 4
      │  │  │        │     │     │     │     ├─ type: Identifier
      │  │  │        │     │     │     │     └─ name: address
      │  │  │        │     │     │     └─ isArray: false
      │  │  │        │     │     ├─ names
      │  │  │        │     │     └─ identifiers
      │  │  │        │     ├─ 1
      │  │  │        │     │  ├─ type: IfStatement
      │  │  │        │     │  ├─ condition
      │  │  │        │     │  │  ├─ type: BinaryOperation
      │  │  │        │     │  │  ├─ operator: <
      │  │  │        │     │  │  ├─ left
      │  │  │        │     │  │  │  ├─ type: Identifier
      │  │  │        │     │  │  │  └─ name: amountToSend_
      │  │  │        │     │  │  └─ right
      │  │  │        │     │  │     ├─ type: Identifier
      │  │  │        │     │  │     └─ name: amount_
      │  │  │        │     │  ├─ trueBody
      │  │  │        │     │  │  ├─ type: Block
      │  │  │        │     │  │  └─ statements
      │  │  │        │     │  │     └─ 0
      │  │  │        │     │  │        ├─ type: RevertStatement
      │  │  │        │     │  │        └─ revertCall
      │  │  │        │     │  │           ├─ type: FunctionCall
      │  │  │        │     │  │           ├─ expression
      │  │  │        │     │  │           │  ├─ type: Identifier
      │  │  │        │     │  │           │  └─ name: FluidDexV2Error
      │  │  │        │     │  │           ├─ arguments
      │  │  │        │     │  │           │  └─ 0
      │  │  │        │     │  │           │     ├─ type: MemberAccess
      │  │  │        │     │  │           │     ├─ expression
      │  │  │        │     │  │           │     │  ├─ type: Identifier
      │  │  │        │     │  │           │     │  └─ name: ErrorTypes
      │  │  │        │     │  │           │     └─ memberName: DexV2Main__AmountToSendInsufficient
      │  │  │        │     │  │           ├─ names
      │  │  │        │     │  │           └─ identifiers
      │  │  │        │     │  └─ falseBody
      │  │  │        │     └─ 2
      │  │  │        │        ├─ type: IfStatement
      │  │  │        │        ├─ condition
      │  │  │        │        │  ├─ type: Identifier
      │  │  │        │        │  └─ name: isCallback_
      │  │  │        │        ├─ trueBody
      │  │  │        │        │  ├─ type: ExpressionStatement
      │  │  │        │        │  └─ expression
      │  │  │        │        │     ├─ type: FunctionCall
      │  │  │        │        │     ├─ expression
      │  │  │        │        │     │  ├─ type: MemberAccess
      │  │  │        │        │     │  ├─ expression
      │  │  │        │        │     │  │  ├─ type: FunctionCall
      │  │  │        │        │     │  │  ├─ expression
      │  │  │        │        │     │  │  │  ├─ type: Identifier
      │  │  │        │        │     │  │  │  └─ name: IDexV2Callbacks
      │  │  │        │        │     │  │  ├─ arguments
      │  │  │        │        │     │  │  │  └─ 0
      │  │  │        │        │     │  │  │     ├─ type: Identifier
      │  │  │        │        │     │  │  │     └─ name: from_
      │  │  │        │        │     │  │  ├─ names
      │  │  │        │        │     │  │  └─ identifiers
      │  │  │        │        │     │  └─ memberName: dexCallback
      │  │  │        │        │     ├─ arguments
      │  │  │        │        │     │  ├─ 0
      │  │  │        │        │     │  │  ├─ type: Identifier
      │  │  │        │        │     │  │  └─ name: token_
      │  │  │        │        │     │  ├─ 1
      │  │  │        │        │     │  │  ├─ type: FunctionCall
      │  │  │        │        │     │  │  ├─ expression
      │  │  │        │        │     │  │  │  ├─ type: Identifier
      │  │  │        │        │     │  │  │  └─ name: address
      │  │  │        │        │     │  │  ├─ arguments
      │  │  │        │        │     │  │  │  └─ 0
      │  │  │        │        │     │  │  │     ├─ type: Identifier
      │  │  │        │        │     │  │  │     └─ name: LIQUIDITY
      │  │  │        │        │     │  │  ├─ names
      │  │  │        │        │     │  │  └─ identifiers
      │  │  │        │        │     │  └─ 2
      │  │  │        │        │     │     ├─ type: Identifier
      │  │  │        │        │     │     └─ name: amountToSend_
      │  │  │        │        │     ├─ names
      │  │  │        │        │     └─ identifiers
      │  │  │        │        └─ falseBody
      │  │  │        │           ├─ type: ExpressionStatement
      │  │  │        │           └─ expression
      │  │  │        │              ├─ type: FunctionCall
      │  │  │        │              ├─ expression
      │  │  │        │              │  ├─ type: MemberAccess
      │  │  │        │              │  ├─ expression
      │  │  │        │              │  │  ├─ type: Identifier
      │  │  │        │              │  │  └─ name: SafeTransfer
      │  │  │        │              │  └─ memberName: safeTransferFrom
      │  │  │        │              ├─ arguments
      │  │  │        │              │  ├─ 0
      │  │  │        │              │  │  ├─ type: Identifier
      │  │  │        │              │  │  └─ name: token_
      │  │  │        │              │  ├─ 1
      │  │  │        │              │  │  ├─ type: Identifier
      │  │  │        │              │  │  └─ name: from_
      │  │  │        │              │  ├─ 2
      │  │  │        │              │  │  ├─ type: FunctionCall
      │  │  │        │              │  │  ├─ expression
      │  │  │        │              │  │  │  ├─ type: Identifier
      │  │  │        │              │  │  │  └─ name: address
      │  │  │        │              │  │  ├─ arguments
      │  │  │        │              │  │  │  └─ 0
      │  │  │        │              │  │  │     ├─ type: Identifier
      │  │  │        │              │  │  │     └─ name: LIQUIDITY
      │  │  │        │              │  │  ├─ names
      │  │  │        │              │  │  └─ identifiers
      │  │  │        │              │  └─ 3
      │  │  │        │              │     ├─ type: Identifier
      │  │  │        │              │     └─ name: amountToSend_
      │  │  │        │              ├─ names
      │  │  │        │              └─ identifiers
      │  │  │        └─ falseBody
      │  │  │           ├─ type: IfStatement
      │  │  │           ├─ condition
      │  │  │           │  ├─ type: BinaryOperation
      │  │  │           │  ├─ operator: ==
      │  │  │           │  ├─ left
      │  │  │           │  │  ├─ type: Identifier
      │  │  │           │  │  └─ name: actionIdentifier_
      │  │  │           │  └─ right
      │  │  │           │     ├─ type: Identifier
      │  │  │           │     └─ name: REBALANCE_ACTION_IDENTIFIER
      │  │  │           ├─ trueBody
      │  │  │           │  ├─ type: Block
      │  │  │           │  └─ statements
      │  │  │           │     └─ 0
      │  │  │           │        ├─ type: IfStatement
      │  │  │           │        ├─ condition
      │  │  │           │        │  ├─ type: BinaryOperation
      │  │  │           │        │  ├─ operator: ==
      │  │  │           │        │  ├─ left
      │  │  │           │        │  │  ├─ type: Identifier
      │  │  │           │        │  │  └─ name: token_
      │  │  │           │        │  └─ right
      │  │  │           │        │     ├─ type: Identifier
      │  │  │           │        │     └─ name: NATIVE_TOKEN
      │  │  │           │        ├─ trueBody
      │  │  │           │        │  ├─ type: Block
      │  │  │           │        │  └─ statements
      │  │  │           │        │     └─ 0
      │  │  │           │        │        ├─ type: RevertStatement
      │  │  │           │        │        └─ revertCall
      │  │  │           │        │           ├─ type: FunctionCall
      │  │  │           │        │           ├─ expression
      │  │  │           │        │           │  ├─ type: Identifier
      │  │  │           │        │           │  └─ name: FluidDexV2Error
      │  │  │           │        │           ├─ arguments
      │  │  │           │        │           │  └─ 0
      │  │  │           │        │           │     ├─ type: MemberAccess
      │  │  │           │        │           │     ├─ expression
      │  │  │           │        │           │     │  ├─ type: Identifier
      │  │  │           │        │           │     │  └─ name: ErrorTypes
      │  │  │           │        │           │     └─ memberName: DexV2Main__NativeTokenRequiresMsgValue
      │  │  │           │        │           ├─ names
      │  │  │           │        │           └─ identifiers
      │  │  │           │        └─ falseBody
      │  │  │           │           ├─ type: ExpressionStatement
      │  │  │           │           └─ expression
      │  │  │           │              ├─ type: FunctionCall
      │  │  │           │              ├─ expression
      │  │  │           │              │  ├─ type: MemberAccess
      │  │  │           │              │  ├─ expression
      │  │  │           │              │  │  ├─ type: Identifier
      │  │  │           │              │  │  └─ name: SafeTransfer
      │  │  │           │              │  └─ memberName: safeTransfer
      │  │  │           │              ├─ arguments
      │  │  │           │              │  ├─ 0
      │  │  │           │              │  │  ├─ type: Identifier
      │  │  │           │              │  │  └─ name: token_
      │  │  │           │              │  ├─ 1
      │  │  │           │              │  │  ├─ type: FunctionCall
      │  │  │           │              │  │  ├─ expression
      │  │  │           │              │  │  │  ├─ type: Identifier
      │  │  │           │              │  │  │  └─ name: address
      │  │  │           │              │  │  ├─ arguments
      │  │  │           │              │  │  │  └─ 0
      │  │  │           │              │  │  │     ├─ type: Identifier
      │  │  │           │              │  │  │     └─ name: LIQUIDITY
      │  │  │           │              │  │  ├─ names
      │  │  │           │              │  │  └─ identifiers
      │  │  │           │              │  └─ 2
      │  │  │           │              │     ├─ type: Identifier
      │  │  │           │              │     └─ name: amount_
      │  │  │           │              ├─ names
      │  │  │           │              └─ identifiers
      │  │  │           └─ falseBody
      │  │  │              ├─ type: Block
      │  │  │              └─ statements
      │  │  │                 └─ 0
      │  │  │                    ├─ type: RevertStatement
      │  │  │                    └─ revertCall
      │  │  │                       ├─ type: FunctionCall
      │  │  │                       ├─ expression
      │  │  │                       │  ├─ type: Identifier
      │  │  │                       │  └─ name: FluidDexV2Error
      │  │  │                       ├─ arguments
      │  │  │                       │  └─ 0
      │  │  │                       │     ├─ type: MemberAccess
      │  │  │                       │     ├─ expression
      │  │  │                       │     │  ├─ type: Identifier
      │  │  │                       │     │  └─ name: ErrorTypes
      │  │  │                       │     └─ memberName: DexV2Main__InvalidActionIdentifier
      │  │  │                       ├─ names
      │  │  │                       └─ identifiers
      │  │  ├─ visibility: external
      │  │  ├─ modifiers
      │  │  ├─ override
      │  │  ├─ isConstructor: false
      │  │  ├─ isReceiveEther: false
      │  │  ├─ isFallback: false
      │  │  ├─ isVirtual: false
      │  │  └─ stateMutability
      │  ├─ 6
      │  │  ├─ type: FunctionDefinition
      │  │  ├─ name: readFromStorage
      │  │  ├─ parameters
      │  │  │  └─ 0
      │  │  │     ├─ type: VariableDeclaration
      │  │  │     ├─ typeName
      │  │  │     │  ├─ type: ElementaryTypeName
      │  │  │     │  ├─ name: bytes32
      │  │  │     │  └─ stateMutability
      │  │  │     ├─ name: slot_
      │  │  │     ├─ identifier
      │  │  │     │  ├─ type: Identifier
      │  │  │     │  └─ name: slot_
      │  │  │     ├─ storageLocation
      │  │  │     ├─ isStateVar: false
      │  │  │     ├─ isIndexed: false
      │  │  │     └─ expression
      │  │  ├─ returnParameters
      │  │  │  └─ 0
      │  │  │     ├─ type: VariableDeclaration
      │  │  │     ├─ typeName
      │  │  │     │  ├─ type: ElementaryTypeName
      │  │  │     │  ├─ name: uint256
      │  │  │     │  └─ stateMutability
      │  │  │     ├─ name: result_
      │  │  │     ├─ identifier
      │  │  │     │  ├─ type: Identifier
      │  │  │     │  └─ name: result_
      │  │  │     ├─ storageLocation
      │  │  │     ├─ isStateVar: false
      │  │  │     ├─ isIndexed: false
      │  │  │     └─ expression
      │  │  ├─ body
      │  │  │  ├─ type: Block
      │  │  │  └─ statements
      │  │  │     └─ 0
      │  │  │        ├─ type: InlineAssemblyStatement
      │  │  │        ├─ language
      │  │  │        ├─ flags
      │  │  │        └─ body
      │  │  │           ├─ type: AssemblyBlock
      │  │  │           └─ operations
      │  │  │              └─ 0
      │  │  │                 ├─ type: AssemblyAssignment
      │  │  │                 ├─ names
      │  │  │                 │  └─ 0
      │  │  │                 │     ├─ type: Identifier
      │  │  │                 │     └─ name: result_
      │  │  │                 └─ expression
      │  │  │                    ├─ type: AssemblyCall
      │  │  │                    ├─ functionName: sload
      │  │  │                    └─ arguments
      │  │  │                       └─ 0
      │  │  │                          ├─ type: AssemblyCall
      │  │  │                          ├─ functionName: slot_
      │  │  │                          └─ arguments
      │  │  ├─ visibility: public
      │  │  ├─ modifiers
      │  │  ├─ override
      │  │  ├─ isConstructor: false
      │  │  ├─ isReceiveEther: false
      │  │  ├─ isFallback: false
      │  │  ├─ isVirtual: false
      │  │  └─ stateMutability: view
      │  ├─ 7
      │  │  ├─ type: FunctionDefinition
      │  │  ├─ name: readFromTransientStorage
      │  │  ├─ parameters
      │  │  │  └─ 0
      │  │  │     ├─ type: VariableDeclaration
      │  │  │     ├─ typeName
      │  │  │     │  ├─ type: ElementaryTypeName
      │  │  │     │  ├─ name: bytes32
      │  │  │     │  └─ stateMutability
      │  │  │     ├─ name: slot_
      │  │  │     ├─ identifier
      │  │  │     │  ├─ type: Identifier
      │  │  │     │  └─ name: slot_
      │  │  │     ├─ storageLocation
      │  │  │     ├─ isStateVar: false
      │  │  │     ├─ isIndexed: false
      │  │  │     └─ expression
      │  │  ├─ returnParameters
      │  │  │  └─ 0
      │  │  │     ├─ type: VariableDeclaration
      │  │  │     ├─ typeName
      │  │  │     │  ├─ type: ElementaryTypeName
      │  │  │     │  ├─ name: uint256
      │  │  │     │  └─ stateMutability
      │  │  │     ├─ name: result_
      │  │  │     ├─ identifier
      │  │  │     │  ├─ type: Identifier
      │  │  │     │  └─ name: result_
      │  │  │     ├─ storageLocation
      │  │  │     ├─ isStateVar: false
      │  │  │     ├─ isIndexed: false
      │  │  │     └─ expression
      │  │  ├─ body
      │  │  │  ├─ type: Block
      │  │  │  └─ statements
      │  │  │     └─ 0
      │  │  │        ├─ type: InlineAssemblyStatement
      │  │  │        ├─ language
      │  │  │        ├─ flags
      │  │  │        └─ body
      │  │  │           ├─ type: AssemblyBlock
      │  │  │           └─ operations
      │  │  │              └─ 0
      │  │  │                 ├─ type: AssemblyAssignment
      │  │  │                 ├─ names
      │  │  │                 │  └─ 0
      │  │  │                 │     ├─ type: Identifier
      │  │  │                 │     └─ name: result_
      │  │  │                 └─ expression
      │  │  │                    ├─ type: AssemblyCall
      │  │  │                    ├─ functionName: tload
      │  │  │                    └─ arguments
      │  │  │                       └─ 0
      │  │  │                          ├─ type: AssemblyCall
      │  │  │                          ├─ functionName: slot_
      │  │  │                          └─ arguments
      │  │  ├─ visibility: public
      │  │  ├─ modifiers
      │  │  ├─ override
      │  │  ├─ isConstructor: false
      │  │  ├─ isReceiveEther: false
      │  │  ├─ isFallback: false
      │  │  ├─ isVirtual: false
      │  │  └─ stateMutability: view
      │  └─ 8
      │     ├─ type: FunctionDefinition
      │     ├─ name
      │     ├─ parameters
      │     ├─ returnParameters
      │     ├─ body
      │     │  ├─ type: Block
      │     │  └─ statements
      │     ├─ visibility: external
      │     ├─ modifiers
      │     ├─ override
      │     ├─ isConstructor: false
      │     ├─ isReceiveEther: true
      │     ├─ isFallback: false
      │     ├─ isVirtual: false
      │     └─ stateMutability: payable
      └─ kind: contract

