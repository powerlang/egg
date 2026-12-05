"
    Copyright (c) 2026, Javier Pimás.
    See (MIT) license in root directory.

    Gives each IR value a type (see OType) and stores it in the value's node.

    Most instructions get their type from what they are: a literal has its
    class, self has the method's class, a primitive like _isSmallInteger
    always answers a Boolean, and an ordinary message send can answer anything.

    Block parameters are different. When control flow merges, each jump into
    the block passes its own value for each parameter, so the parameter may
    hold any of them. Its type must cover them all: it allows every class that
    any of those values may have. For example, if one jump passes 0 and
    another passes nil, the parameter is SmallInteger or UndefinedObject.

    Blocks are visited so that a block comes after the blocks that jump to it,
    except in loops: when the loop start is visited, the jump back from the
    loop end has not been seen yet, so it is left out. Hence the whole pass is
    repeated until no type changes; each repetition can only add classes.
"

Class {
	#name : #OptimizingTypeInference,
	#superclass : #Object,
	#instVars : [
		'receiver',
		'operations',
		'typed'
	],
	#category : #OCompiler
}

{ #category : #private }
OptimizingTypeInference >> infer: anInstruction [
	| type |
	type := anInstruction basicAcceptVisitor: self.
	((typed includes: anInstruction) and: [type = anInstruction type]) ifTrue: [^false].
	typed add: anInstruction.
	anInstruction type: type.
	^true
]

{ #category : #private }
OptimizingTypeInference >> inferBlock: aBasicBlock [
	| changed |
	changed := false.
	aBasicBlock
		parametersDo: [:parameter | (self infer: parameter) ifTrue: [changed := true]];
		instructionsDo: [:instruction | (self infer: instruction) ifTrue: [changed := true]].
	typed add: aBasicBlock.
	^changed
]

{ #category : #private }
OptimizingTypeInference >> inferBlocks: aCollection [
	| changed |
	changed := false.
	aCollection do: [:block | (self inferBlock: block) ifTrue: [changed := true]].
	^changed
]

{ #category : #inferring }
OptimizingTypeInference >> inferFrom: aBasicBlock [
	| blocks |
	blocks := aBasicBlock withSuccessorsPostOrder reversed.
	typed := IdentitySet new.
	[self inferBlocks: blocks] whileTrue
]

{ #category : #initialization }
OptimizingTypeInference >> initialize [
	| integer boolean native |
	integer := OType smallInteger.
	boolean := OType classes: {Boolean}.
	native := OType native.
	operations := Dictionary new.
	#(+ - * // \\ & bitAnd: bitOr: bitShift: _asPointer _asSmallInteger _basicFlags _byteAt: _largeSize _smallSize)
		do: [:name | operations at: name put: integer].
	#(< <= = == != >= > _hasBeenSeen _isSmallInteger) do: [:name | operations at: name put: boolean].
	#(_asNative _basicULongAt: _markAddress _markMask) do: [:name | operations at: name put: native]
]

{ #category : #accessing }
OptimizingTypeInference >> method: aCompiledMethod [
	receiver := OType classes: {aCompiledMethod classBinding}
]

{ #category : #private }
OptimizingTypeInference >> typeOfArgument: aSymbol [
	^aSymbol == #self ifTrue: [receiver] ifFalse: [OType any]
]

{ #category : #private }
OptimizingTypeInference >> typeOfOperation: aSymbol [
	^operations at: aSymbol ifAbsent: [OType any]
]

{ #category : #visiting }
OptimizingTypeInference >> visitBinaryWithConstant: anInstruction [
	^self typeOfOperation: anInstruction name
]

{ #category : #visiting }
OptimizingTypeInference >> visitBinaryWithVariable: anInstruction [
	^self typeOfOperation: anInstruction name
]

{ #category : #visiting }
OptimizingTypeInference >> visitBlockParameter: aBlockParameter [
	| types |
	types := OrderedCollection new.
	aBlockParameter variablesWithBlocksDo: [:value :block |
		(typed includes: block) ifTrue: [types add: value type]].
	types isEmpty ifTrue: [^OType any].
	^types inject: types first into: [:union :type | union union: type]
]

{ #category : #visiting }
OptimizingTypeInference >> visitDefineArgument: anInstruction [
	^self typeOfArgument: anInstruction name
]

{ #category : #visiting }
OptimizingTypeInference >> visitDeoptMap: aDeoptMap [
	^OType any
]

{ #category : #visiting }
OptimizingTypeInference >> visitJump: anInstruction [
	^OType any
]

{ #category : #visiting }
OptimizingTypeInference >> visitJumpFalse: anInstruction [
	^OType any
]

{ #category : #visiting }
OptimizingTypeInference >> visitJumpTrue: anInstruction [
	^OType any
]

{ #category : #visiting }
OptimizingTypeInference >> visitLoadConstant: anInstruction [
	^OType of: anInstruction value
]

{ #category : #visiting }
OptimizingTypeInference >> visitLoadImplicit: anInstruction [
	^self typeOfArgument: anInstruction name
]

{ #category : #visiting }
OptimizingTypeInference >> visitMessageSend: aMessageSend [
	| selector |
	selector := aMessageSend selector.
	(#(basicNew basicNew: primitiveNew primitiveNew:) includes: selector)
		ifTrue: [^OType on: aMessageSend receiver type classes instanceSide].
	selector first = $_ ifFalse: [^OType any].
	^self typeOfOperation: selector
]

{ #category : #visiting }
OptimizingTypeInference >> visitReturn: anInstruction [
	^OType any
]

{ #category : #visiting }
OptimizingTypeInference >> visitTernary: anInstruction [
	^self typeOfOperation: anInstruction name
]

{ #category : #visiting }
OptimizingTypeInference >> visitUnary: anInstruction [
	(#(copy copyResult) includes: anInstruction name)
		ifTrue: [^anInstruction receiver type].
	^self typeOfOperation: anInstruction name
]
