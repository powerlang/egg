"
    Copyright (c) 2020 Aucerna.
    See (MIT) license in root directory.
"

Class {
	#name : #OptimizingMethodInliner,
	#superclass : #Object,
	#instVars : [
		'firstBlock',
		'methods',
		'abi',
		'environment',
		'fragmenter'
	],
	#category : #OCompiler
}

{ #category : #accessing }
OptimizingMethodInliner class >> maxInlinedSize [
	^40
]

{ #category : #unclassified }
OptimizingMethodInliner class >> on: basicBlock [
	^self basicNew firstBlock: basicBlock
]

{ #category : #unclassified }
OptimizingMethodInliner >> abi: anAbi [
	abi := anAbi
]

{ #category : #unclassified }
OptimizingMethodInliner >> bindVariablesOf: initialBlock with: aMessageSend [
	| values |
	values := OrderedCollection
		with: aMessageSend receiver
		withAll: aMessageSend arguments.
	initialBlock instructionsDo: [:instruction | 
		instruction isDefineArgument ifFalse: [^self].
		instruction name == #activationRecord ifFalse: [
			instruction replaceAllUsesWith: values first.
			values removeFirst].
		instruction dissolve]
]

{ #category : #private }
OptimizingMethodInliner >> canInline: initialBlock [
	| size |
	size := 0.
	initialBlock instructionsWithSuccessorsDo: [:inst | size := size + 1].
	^size <= self class maxInlinedSize
]

{ #category : #private }
OptimizingMethodInliner >> decomposed: aCompiledMethod [
	^(OptimizingNativizer on: aCompiledMethod)
		environment: environment;
		abi: abi;
		inlinedMethods: methods;
		decompose;
		firstBlock
]

{ #category : #accessing }
OptimizingMethodInliner >> environment: aNativizationEnvironment [
	environment := aNativizationEnvironment
]

{ #category : #private }
OptimizingMethodInliner >> exactMethodFor: anInstruction [
	| class selector method |
	(anInstruction isMessageSend and: [anInstruction isSuper not]) ifFalse: [^nil].
	class := anInstruction receiver type exactClass.
	class ifNil: [^nil].
	selector := anInstruction selector.
	(self isLowered: selector) ifTrue: [^nil].
	method := class instanceBehavior findMethodFor: selector.
	method ifNil: [^nil].
	^(self isInlinable: method) ifTrue: [method]
]

{ #category : #unclassified }
OptimizingMethodInliner >> firstBlock: aBasicBlock [
	firstBlock := aBasicBlock
]

{ #category : #accessing }
OptimizingMethodInliner >> fragmenter: anOptimizingInstructionFragmenter [
	fragmenter := anOptimizingInstructionFragmenter
]

{ #category : #unclassified }
OptimizingMethodInliner >> inlineAllMessages [
	firstBlock withSuccessorsPostOrder do: [:block | | current |
		current := block.
		block instructionsAsCollection do: [:instruction | 
			(self shouldInline: instruction)
				ifTrue: [current := self inlineMethod: instruction in: current]]]
]

{ #category : #unclassified }
OptimizingMethodInliner >> inlinedMethodFor: aMessageSend [
	^methods detect: [:m | m selector == aMessageSend selector]
]

{ #category : #unclassified }
OptimizingMethodInliner >> inlineExact: anInstruction in: aBasicBlock [
	| method initialBlock |
	method := self exactMethodFor: anInstruction.
	method ifNil: [^aBasicBlock].
	anInstruction deoptMap ifNil: [^aBasicBlock].
	initialBlock := self decomposed: method.
	(self canInline: initialBlock) ifFalse: [^aBasicBlock].
	self bindVariablesOf: initialBlock with: anInstruction.
	self inlineMapsOf: initialBlock into: anInstruction deoptMap.
	^aBasicBlock inline: initialBlock replacing: anInstruction
]

{ #category : #unclassified }
OptimizingMethodInliner >> inlineExactSends [
	firstBlock withSuccessorsPostOrder do: [:block | self inlineExactSendsIn: block]
]

{ #category : #private }
OptimizingMethodInliner >> inlineExactSendsIn: aBasicBlock [
	| current |
	current := aBasicBlock.
	aBasicBlock instructionsAsCollection do: [:inst |
		current := self inlineExact: inst in: current]
]

{ #category : #private }
OptimizingMethodInliner >> inlineMapOf: anInstruction into: aDeoptMap [
	anInstruction isMessageSend ifFalse: [^self].
	anInstruction deoptMap ifNotNil: [:map | map inlinedIn: aDeoptMap]
]

{ #category : #private }
OptimizingMethodInliner >> inlineMapsOf: initialBlock into: aDeoptMap [
	initialBlock instructionsWithSuccessorsDo: [:inst | self inlineMapOf: inst into: aDeoptMap]
]

{ #category : #unclassified }
OptimizingMethodInliner >> inlineMessages [
	self inlineMessagesIn: firstBlock
]

{ #category : #unclassified }
OptimizingMethodInliner >> inlineMethod: aMessageSend in: block [
	| initialBlock |
	initialBlock := self decomposed: (self inlinedMethodFor: aMessageSend).
	self bindVariablesOf: initialBlock with: aMessageSend.
	self inlineMapsOf: initialBlock into: aMessageSend deoptMap.
	^block inline: initialBlock replacing: aMessageSend
]

{ #category : #private }
OptimizingMethodInliner >> isInlinable: aCompiledMethod [
	(aCompiledMethod hasBlocks or: [aCompiledMethod hasSpecialABI]) ifTrue: [^false].
	aCompiledMethod primitiveNumber != 0 ifTrue: [^false].
	^(environment isModuleMethod: aCompiledMethod) not
]

{ #category : #private }
OptimizingMethodInliner >> isLowered: aSymbol [
	^aSymbol first = $_ or: [fragmenter lowers: aSymbol]
]

{ #category : #unclassified }
OptimizingMethodInliner >> methods: methodsToInline [
	methods := methodsToInline
]

{ #category : #unclassified }
OptimizingMethodInliner >> selectors [
	^methods collect: #selector
]

{ #category : #unclassified }
OptimizingMethodInliner >> shouldInline: instruction [
	^instruction isMessageSend
		and: [instruction isSuper not
		and: [instruction deoptMap notNil
		and: [self selectors includes: instruction selector]]]
]
