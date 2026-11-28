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
		'environment'
	],
	#category : #OCompiler
}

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

{ #category : #accessing }
OptimizingMethodInliner >> environment: aNativizationEnvironment [
	environment := aNativizationEnvironment
]

{ #category : #unclassified }
OptimizingMethodInliner >> firstBlock: aBasicBlock [
	firstBlock := aBasicBlock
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
OptimizingMethodInliner >> inlineMessages [
	self inlineMessagesIn: firstBlock
]

{ #category : #unclassified }
OptimizingMethodInliner >> inlineMethod: aMessageSend in: block [
	| method nativizer initialBlock |
	method := self inlinedMethodFor: aMessageSend.
	nativizer := OptimizingNativizer on: method.
	initialBlock := nativizer
		environment: environment;
		abi: abi;
		inlinedMethods: methods;
		decompose;
		firstBlock.
	self bindVariablesOf: initialBlock with: aMessageSend.
	^block inline: initialBlock replacing: aMessageSend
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
		and: [self selectors includes: instruction selector]]
]

