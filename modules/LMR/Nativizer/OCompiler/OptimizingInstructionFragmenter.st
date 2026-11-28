"
    Copyright (c) 2020 Aucerna.
    See (MIT) license in root directory.
"

Class {
	#name : #OptimizingInstructionFragmenter,
	#superclass : #Object,
	#instVars : [
		'method',
		'messages',
		'firstBlock',
		'abi',
		'checkedSelectors'
	],
	#category : #OCompiler
}

{ #category : #unclassified }
OptimizingInstructionFragmenter class >> new [
	^self basicNew initialize
]

{ #category : #unclassified }
OptimizingInstructionFragmenter >> abi: anAbi [
	abi := anAbi
]

{ #category : #unclassified }
OptimizingInstructionFragmenter >> activationRecord [
	^firstBlock firstInstruction
]

{ #category : #accessing }
OptimizingInstructionFragmenter >> checkedSelectors: aCollection [
	checkedSelectors := aCollection
]

{ #category : #unclassified }
OptimizingInstructionFragmenter >> firstBlock: aBasicBlock [
	firstBlock := aBasicBlock
]

{ #category : #unclassified }
OptimizingInstructionFragmenter >> fragmentActivationRecordDeclarationIn: aBasicBlock [
	| declaration implicit |
	declaration := aBasicBlock firstInstruction.
	implicit := OActivationContext named: #activationRecord.
	implicit source: abi regFP.
	method hasBlocks ifTrue: [implicit doKeepEnvironment].
	declaration dissolveReplacingWith: implicit
]

{ #category : #unclassified }
OptimizingInstructionFragmenter >> fragmentAnd: instruction [
	(instruction operands conform: [:operand | operand producesSmallInteger])
		ifFalse: [^self fragmentGenericMessage: instruction].
	self fragmentBinaryCommutative: instruction
]

{ #category : #unclassified }
OptimizingInstructionFragmenter >> fragmentArgumentsIn: aBasicBlock with: aCompiledMethod [
	method := aCompiledMethod.
	self
		fragmentActivationRecordDeclarationIn: aBasicBlock;
		fragmentSelfDeclarationIn: aBasicBlock;
		fragmentSpecialABIArgumentsIn: aBasicBlock;
		fragmentNormalArgumentsIn: aBasicBlock
]

{ #category : #unclassified }
OptimizingInstructionFragmenter >> fragmentBinaryCommutative: instruction [
	| left right |
	left := instruction receiver.
	right := instruction arguments first.
	right isConstant
		ifTrue: [^self replace: instruction withBinary: left withConstant: right].
	left isConstant
		ifTrue: [^self replace: instruction withBinary: right withConstant: left].
	self replace: instruction withVariable: left with: right
]

{ #category : #unclassified }
OptimizingInstructionFragmenter >> fragmentBinaryCompare: instruction [
	| left right new |
	left := instruction receiver.
	right := instruction arguments first.
	right isConstant
		ifTrue: [^self replace: instruction withBinary: left withConstant: right].
	left isConstant ifTrue: [
		new := self replace: instruction withBinary: right withConstant: left.
		^new invertOperation].
	self replace: instruction withVariable: left with: right
]

{ #category : #private }
OptimizingInstructionFragmenter >> fragmentBinaryNonCommutative: instruction [
	| left right |
	left := instruction receiver.
	right := instruction arguments first.
	right isConstant
		ifTrue: [^self replace: instruction withBinary: left withConstant: right].
	self replace: instruction withVariable: left with: right
]

{ #category : #unclassified }
OptimizingInstructionFragmenter >> fragmentCallSite: instruction [
	| callsite |
	callsite := OBinaryConstantOperation
		left: self activationRecord
		right: 2
		name: #_basicAt:.
	self activationRecord addUse: callsite at: #left.
	instruction dissolveReplacingWith: callsite
]

{ #category : #unclassified }
OptimizingInstructionFragmenter >> fragmentDivision: instruction [
	| divisor |
	divisor := instruction arguments first.
	(divisor isConstant and: [self isPowerOfTwo: divisor value])
		ifTrue: [^self replace: instruction withBinary: instruction receiver withConstant: divisor].
	self fragmentGenericMessage: instruction
]

{ #category : #unclassified }
OptimizingInstructionFragmenter >> fragmentGenericMessage: instruction [
	| arguments new |
	arguments := instruction arguments.
	new := arguments
		collect: [:argument | self insertPush: argument before: instruction].
	instruction arguments: new.
	arguments withIndexDo: [:argument :index |
		argument removeUse: instruction at: index; dissolveIfUnused].
	new withIndexDo: [:push :index | push addUse: instruction at: index].
	firstBlock activationRecord haveFrame
]

{ #category : #unclassified }
OptimizingInstructionFragmenter >> fragmentInstructionsFrom: aBasicBlock [
	self firstBlock: aBasicBlock.
	aBasicBlock
		reversePostOrderDo: [:block | self fragmentInstructionsOf: block]
]

{ #category : #unclassified }
OptimizingInstructionFragmenter >> fragmentInstructionsOf: block [
	block firstInstruction acceptVisitor: self
]

{ #category : #unclassified }
OptimizingInstructionFragmenter >> fragmentNormalArgumentsIn: aBasicBlock [
	| count argument position context |
	count := 0.
	context := aBasicBlock firstInstruction.
	argument := context next next.
	[argument isDefineArgument] whileTrue: [
		argument := argument next.
		count := count + 1].
	argument := argument prev.
	position := 0.
	[position < count] whileTrue: [| new next |
		argument isUsed
			ifTrue: [
				new := OBinaryConstantOperation
					left: context
					right: position + 3
					name: #_basicAt:.
				context addUse: new at: #left.
				argument dissolveReplacingWith: new.
				argument := new prev]
			ifFalse: [
				next := argument prev.
				argument dissolve.
				argument := next].
		position := position + 1]
]

{ #category : #unclassified }
OptimizingInstructionFragmenter >> fragmentPatchIndirectCallSiteTo: instruction [
	| nativeCode callsite patch |
	nativeCode := instruction arguments first.
	callsite := OBinaryConstantOperation
		left: self activationRecord
		right: 2
		name: #_basicAt:.
	patch := OTernaryOperation
		receiver: callsite
		left: 0
		right: nativeCode
		name: #_basicAt:put:.
	self activationRecord addUse: callsite at: #left.
	callsite addUse: patch at: #receiver.
	nativeCode addUse: patch at: #right.
	instruction dissolveReplacingWith: patch.
	patch beforeInsert: callsite
]

{ #category : #unclassified }
OptimizingInstructionFragmenter >> fragmentSelfDeclarationIn: aBasicBlock [
	| declaration implicit |
	declaration := aBasicBlock firstInstruction next.
	implicit := OLoadImplicit named: #self.
	declaration dissolveReplacingWith: implicit
]

{ #category : #private }
OptimizingInstructionFragmenter >> fragmentSpecialABIArgumentsIn: aBasicBlock [
	| literals i actual next load |
	literals := method literals.
	literals size = 0 ifTrue: [^self].
	(literals at: 1) == #loadsOwnNativeCode ifTrue: [
		aBasicBlock activationRecord doLoadOwnNativeCode.
		load := aBasicBlock detect: [:inst | inst isConstant].
		load dissolve.
		literals := literals copyFrom: 2].
	literals size = 0 ifTrue: [^self].
	(literals at: 1) == #savePreviousSelf ifTrue: [
		aBasicBlock activationRecord doSavePreviousSelf.
		load := aBasicBlock detect: [:inst | inst isConstant].
		load dissolve.
		literals := literals copyFrom: 2].
	literals size = 0 ifTrue: [^self].
	(literals at: 1) == #specialABIBegin ifFalse: [^self].
	i := 2.
	[(literals at: i) == #specialABIEnd]
		whileFalse: [| pair name regname register implicit argument receiver |
			pair := literals at: i.
			name := pair first.
			regname := pair last.
			register := self registerNamed: regname.
			name = #self
				ifTrue: [
					receiver := aBasicBlock
						detect: [:instruction | instruction isLoadImplicit
							and: [instruction name = #self]].
					receiver source: register]
				ifFalse: [
					implicit := (OLoadImplicit named: name) source: register.
					argument := aBasicBlock
						detect: [:instruction | instruction isDefineArgument
							and: [instruction name = name]].
					argument dissolveReplacingWith: implicit].
			i := i + 1].
	actual := aBasicBlock detect: [:inst | inst isConstant].
	[
		next := actual next.
		actual dissolve.
		actual isConstant and: [actual value == #specialABIEnd]]
		whileFalse: [actual := next]
]

{ #category : #unclassified }
OptimizingInstructionFragmenter >> fragmentTernary: instruction [
	| receiver left right new |
	receiver := instruction receiver.
	left := instruction arguments first.
	right := instruction arguments second.
	new := OTernaryOperation
		receiver: receiver
		left: left
		right: right
		name: instruction selector.
	receiver addUse: new at: #receiver.
	left addUse: new at: #left.
	right addUse: new at: #right.
	self
		ASSERT: (#(_basicAt:put: _basicULongAt:put:	_byteAt:put: _objectAtOffset:put:)
			includes: new name).
	instruction replaceAllUsesWith: right; dissolveReplacingWith: new
]

{ #category : #unclassified }
OptimizingInstructionFragmenter >> fragmentTransferControlTo: instruction [
	| receiver machine |
	receiver := instruction receiver.
	machine := instruction arguments first.
	self replace: instruction withVariable: receiver with: machine
]

{ #category : #unclassified }
OptimizingInstructionFragmenter >> fragmentUnary: instruction [
	| receiver new |
	receiver := instruction receiver.
	"	receiver isConstant ifTrue: [self halt]."
	new := OUnaryOperation new receiver: receiver; name: instruction selector.
	receiver addUse: new at: #receiver.
	instruction dissolveReplacingWith: new
]

{ #category : #private }
OptimizingInstructionFragmenter >> hasBoxedNumber: instruction [
	^instruction operands anySatisfy: [:operand |
		operand isConstant and: [operand value isNumber and: [operand value isSmallInteger not]]]
]

{ #category : #unclassified }
OptimizingInstructionFragmenter >> initialize [
	self initializeMessages
]

{ #category : #initialization }
OptimizingInstructionFragmenter >> initializeMessages [
	messages := Dictionary new
		at: #'+' put: #BinaryCommutative:;
		at: #'-' put: #BinaryNonCommutative:;
		at: #'*' put: #BinaryCommutative:;
		at: #'//' put: #Division:;
		at: #'\\' put: #Division:;
		at: #'<' put: #BinaryCompare:;
		at: #'<=' put: #BinaryCompare:;
		at: #'=' put: #BinaryCompare:;
		at: #'==' put: #BinaryCompare:;
		at: #'~=' put: #BinaryCompare:;
		at: #'!=' put: #BinaryCompare:;
		at: #'>=' put: #BinaryCompare:;
		at: #'>' put: #BinaryCompare:;
		at: #'&' put: #And:;
		at: #_asNative put: #Unary:;
		at: #_asObject put: #Unary:;
		at: #_asPointer put: #Unary:;
		at: #_asSmallInteger put: #Unary:;
		at: #bitAnd: put: #BinaryCommutative:;
		at: #bitOr: put: #BinaryCommutative:;
		at: #bitShift: put: #BinaryNonCommutative:;
		at: #_byteAt: put: #BinaryNonCommutative:;
		at: #_basicAt: put: #BinaryNonCommutative:;
		at: #_basicULongAt: put: #BinaryNonCommutative:;
		at: #_byteAt:put: put: #Ternary:;
		at: #_basicAt:put: put: #Ternary:;
		at: #_basicULongAt:put: put: #Ternary:;
		at: #_objectAtOffset:put: put: #Ternary:;
		at: #_basicFlags put: #Unary:;
		at: #_basicFlags: put: #BinaryNonCommutative:;
		at: #_smallSize put: #Unary:;
		at: #_smallSize: put: #BinaryNonCommutative:;
		at: #_largeSize put: #Unary:;
		at: #_largeSize: put: #BinaryNonCommutative:;
		at: #_isSmallInteger put: #Unary:;
		at: #_transferControlTo: put: #TransferControlTo:;
		at: #_callSite put: #CallSite:;
		at: #_patchIndirectCallSiteTo: put: #PatchIndirectCallSiteTo:;
		yourself
]

{ #category : #unclassified }
OptimizingInstructionFragmenter >> insertCopyResultAfter: anInstruction [
	| copy |
	copy := OUnaryOperation receiver: anInstruction name: #copyResult.
	anInstruction
		afterInsert: copy;
		replaceAllUsesWith: copy;
		addUse: copy at: #receiver
]

{ #category : #unclassified }
OptimizingInstructionFragmenter >> insertPush: anInstruction before: instruction [
	| push |
	push := OUnaryOperation receiver: anInstruction name: #push.
	anInstruction addUse: push at: #receiver.
	instruction beforeInsert: push.
	^push
]

{ #category : #private }
OptimizingInstructionFragmenter >> isPowerOfTwo: anObject [
	^anObject isSmallInteger and: [anObject > 0 and: [(anObject bitAnd: anObject - 1) = 0]]
]

{ #category : #private }
OptimizingInstructionFragmenter >> needsCheck: instruction [
	| selector |
	selector := instruction selector.
	(checkedSelectors includes: selector) ifFalse: [^false].
	(#(< <= = ~= != >= > bitAnd: bitOr:) includes: selector) ifFalse: [^true].
	^instruction operands anySatisfy: [:operand | operand producesSmallInteger not]
]

{ #category : #private }
OptimizingInstructionFragmenter >> registerNamed: regname [
	^abi perform: regname
]

{ #category : #unclassified }
OptimizingInstructionFragmenter >> replace: instruction withBinary: left withConstant: right [
	| constant new |
	constant := right value.
	new := OBinaryConstantOperation
		left: left
		right: constant
		name: instruction selector.
	left addUse: new at: #left.
	instruction dissolveReplacingWith: new.
	right dissolveIfUnused.
	^new
]

{ #category : #unclassified }
OptimizingInstructionFragmenter >> replace: instruction withVariable: left with: right [
	| new |
	new := OBinaryVariableOperation
		left: left
		right: right
		name: instruction selector.
	left addUse: new at: #left.
	right addUse: new at: #right.
	instruction dissolveReplacingWith: new.
	^new
]

{ #category : #unclassified }
OptimizingInstructionFragmenter >> selectorFor: name [
	^(#fragment , (messages at: name ifAbsent: [#GenericMessage:])) asSymbol
]

{ #category : #unclassified }
OptimizingInstructionFragmenter >> visitBinaryWithConstant: instruction [
	
]

{ #category : #unclassified }
OptimizingInstructionFragmenter >> visitBinaryWithVariable: instruction [
	
]

{ #category : #unclassified }
OptimizingInstructionFragmenter >> visitDefineArgument: instruction [
	
]

{ #category : #unclassified }
OptimizingInstructionFragmenter >> visitJump: instruction [
	
]

{ #category : #unclassified }
OptimizingInstructionFragmenter >> visitJumpFalse: instruction [
	
]

{ #category : #unclassified }
OptimizingInstructionFragmenter >> visitJumpTrue: instruction [
	
]

{ #category : #unclassified }
OptimizingInstructionFragmenter >> visitLoadConstant: instruction [
	
]

{ #category : #unclassified }
OptimizingInstructionFragmenter >> visitLoadImplicit: instruction [
	
]

{ #category : #unclassified }
OptimizingInstructionFragmenter >> visitMessageSend: instruction [
	| selector |
	(instruction isSuper or: [self hasBoxedNumber: instruction])
		ifTrue: [^self fragmentGenericMessage: instruction].
	(self needsCheck: instruction)
		ifTrue: [^self fragmentGenericMessage: instruction].
	selector := self selectorFor: instruction selector.
	self perform: selector with: instruction
]

{ #category : #unclassified }
OptimizingInstructionFragmenter >> visitReturn: instruction [
	
]

{ #category : #unclassified }
OptimizingInstructionFragmenter >> visitTernary: instruction [
	
]

{ #category : #unclassified }
OptimizingInstructionFragmenter >> visitUnary: instruction [
	
]

