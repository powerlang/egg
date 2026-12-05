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
		'checkedSelectors',
		'checks',
		'inference'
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
	instruction dissolveReplacingWith: callsite
]

{ #category : #private }
OptimizingInstructionFragmenter >> fragmentChecked: instruction [
	| test |
	(self hasFastPath: instruction)
		ifFalse: [^self fragmentGenericMessage: instruction].
	test := self tagTestOf: instruction.
	(test isNil and: [(self overflows: instruction selector) not])
		ifTrue: [^self fragmentOperation: instruction].
	self fragmentChecked: instruction testing: test
]

{ #category : #private }
OptimizingInstructionFragmenter >> fragmentChecked: aMessageSend testing: anInstruction [
	| block operation join slow |
	block := aMessageSend basicBlock.
	operation := self insertOperation: aMessageSend.
	join := block splitAfter: aMessageSend.
	slow := block splitAfter: operation.
	anInstruction ifNotNil: [self split: anInstruction to: slow].
	self join: join with: operation and: aMessageSend.
	self fragmentGenericMessage: aMessageSend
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
		reversePostOrderDo: [:block | self fragmentInstructionsOf: block].
	inference inferFrom: aBasicBlock.
	checks do: [:send | self fragmentChecked: send]
]

{ #category : #unclassified }
OptimizingInstructionFragmenter >> fragmentInstructionsOf: block [
	block firstInstruction acceptVisitor: self
]

{ #category : #unclassified }
OptimizingInstructionFragmenter >> fragmentMark: instruction [
	| receiver address mask |
	receiver := instruction receiver.
	address := OUnaryOperation receiver: receiver name: #_markAddress.
	mask := OUnaryOperation receiver: receiver name: #_markMask.
	instruction
		beforeInsert: address;
		beforeInsert: mask.
	self replace: instruction withVariable: address with: mask
]

{ #category : #unclassified }
OptimizingInstructionFragmenter >> fragmentMarkStore: instruction [
	instruction replaceAllUsesWith: instruction receiver.
	self fragmentMark: instruction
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
				argument dissolveReplacingWith: new.
				argument := new prev]
			ifFalse: [
				next := argument prev.
				argument dissolve.
				argument := next].
		position := position + 1]
]

{ #category : #private }
OptimizingInstructionFragmenter >> fragmentOperation: instruction [
	| selector |
	selector := self selectorFor: instruction selector.
	self perform: selector with: instruction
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
	new := OUnaryOperation receiver: receiver name: instruction selector.
	instruction dissolveReplacingWith: new
]

{ #category : #private }
OptimizingInstructionFragmenter >> hasBoxedNumber: instruction [
	^instruction operands anySatisfy: [:operand |
		operand isConstant and: [operand value isNumber and: [operand value isSmallInteger not]]]
]

{ #category : #private }
OptimizingInstructionFragmenter >> hasFastPath: aMessageSend [
	(aMessageSend operands anySatisfy: [:operand | operand isConstant and: [operand producesSmallInteger not]])
		ifTrue: [^false].
	(#(< <= = != >= > bitAnd: bitOr:) includes: aMessageSend selector) ifTrue: [^true].
	^(self overflows: aMessageSend selector)
		and: [aMessageSend operands anySatisfy: [:operand | operand isConstant not]]
]

{ #category : #accessing }
OptimizingInstructionFragmenter >> inference: anOptimizingTypeInference [
	inference := anOptimizingTypeInference
]

{ #category : #unclassified }
OptimizingInstructionFragmenter >> initialize [
	checks := OrderedCollection new.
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
		at: #_beSeen put: #MarkStore:;
		at: #_beUnseen put: #MarkStore:;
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
		at: #_hasBeenSeen put: #Mark:;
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

{ #category : #private }
OptimizingInstructionFragmenter >> insertAnd: aCollection before: anInstruction [
	| and |
	and := self send: #bitAnd: to: aCollection first with: {aCollection second}.
	^self insertOperation: and before: anInstruction
]

{ #category : #unclassified }
OptimizingInstructionFragmenter >> insertCopyResultAfter: anInstruction [
	"replacing all uses also redirects the copy's own receiver"
	| copy |
	copy := OUnaryOperation receiver: anInstruction name: #copyResult.
	anInstruction
		afterInsert: copy;
		replaceAllUsesWith: copy.
	copy replaceOperand: #receiver with: anInstruction
]

{ #category : #private }
OptimizingInstructionFragmenter >> insertOperation: instruction [
	| arguments send |
	arguments := instruction arguments copy.
	send := self send: instruction selector to: instruction receiver with: arguments.
	^self insertOperation: send before: instruction
]

{ #category : #private }
OptimizingInstructionFragmenter >> insertOperation: aMessageSend before: anInstruction [
	| fragment |
	anInstruction beforeInsert: aMessageSend.
	fragment := self selectorFor: aMessageSend selector.
	self perform: fragment with: aMessageSend.
	^anInstruction prev
]

{ #category : #unclassified }
OptimizingInstructionFragmenter >> insertPush: anInstruction before: instruction [
	| push |
	push := OUnaryOperation receiver: anInstruction name: #push.
	instruction beforeInsert: push.
	^push
]

{ #category : #private }
OptimizingInstructionFragmenter >> isPowerOfTwo: anObject [
	^anObject isSmallInteger and: [anObject > 0 and: [(anObject bitAnd: anObject - 1) = 0]]
]

{ #category : #private }
OptimizingInstructionFragmenter >> join: aBasicBlock with: anInstruction and: aMessageSend [
	| fast slow parameter |
	fast := anInstruction basicBlock.
	slow := aMessageSend basicBlock.
	(self overflows: anInstruction name)
		ifTrue: [fast endWithJumpTrueTo: slow skipping: aBasicBlock if: anInstruction]
		ifFalse: [fast endWithJumpTo: aBasicBlock].
	slow endWithJumpTo: aBasicBlock.
	parameter := aBasicBlock newParameter.
	aMessageSend replaceAllUsesWith: parameter.
	parameter addVariable: anInstruction from: fast; addVariable: aMessageSend from: slow
]

{ #category : #testing }
OptimizingInstructionFragmenter >> lowers: aSymbol [
	^messages includesKey: aSymbol
]

{ #category : #private }
OptimizingInstructionFragmenter >> overflows: aSymbol [
	^#(+ - *) includes: aSymbol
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
	instruction dissolveReplacingWith: new.
	^new
]

{ #category : #unclassified }
OptimizingInstructionFragmenter >> selectorFor: name [
	^(#fragment , (messages at: name ifAbsent: [#GenericMessage:])) asSymbol
]

{ #category : #private }
OptimizingInstructionFragmenter >> send: selector to: anInstruction with: aCollection [
	^OMessageSend receiver: anInstruction selector: selector arguments: aCollection
]

{ #category : #private }
OptimizingInstructionFragmenter >> split: anInstruction to: aBasicBlock [
	| block fast |
	block := anInstruction basicBlock.
	fast := block splitAfter: anInstruction.
	block endWithJumpFalseTo: aBasicBlock skipping: fast if: anInstruction
]

{ #category : #private }
OptimizingInstructionFragmenter >> tagTestOf: instruction [
	| unknown tagged test |
	unknown := instruction operands reject: [:operand | operand producesSmallInteger].
	unknown isEmpty ifTrue: [^nil].
	tagged := unknown size = 1
		ifTrue: [unknown first]
		ifFalse: [self insertAnd: unknown before: instruction].
	test := self send: #_isSmallInteger to: tagged with: #().
	^self insertOperation: test before: instruction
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
OptimizingInstructionFragmenter >> visitDeoptMap: instruction [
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
	(instruction isSuper or: [self hasBoxedNumber: instruction])
		ifTrue: [^self fragmentGenericMessage: instruction].
	(checkedSelectors includes: instruction selector)
		ifTrue: [^checks add: instruction].
	self fragmentOperation: instruction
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

