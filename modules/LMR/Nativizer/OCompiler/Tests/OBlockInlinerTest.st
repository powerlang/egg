"
    Copyright (c) 2026, Javier Pimás.
    See (MIT) license in root directory.
"

Class {
	#name : #OBlockInlinerTest,
	#superclass : #TestCase,
	#category : #'LMR.Nativizer.OCompiler.Tests'
}

{ #category : #private }
OBlockInlinerTest >> isLoopSend: anInstruction [
	^anInstruction isMessageSend and: [#(#+ #<=) includes: anInstruction selector]
]

{ #category : #private }
OBlockInlinerTest >> loopSendsOf: aCompiledMethod [
	| environment nativizer instructions |
	environment := NativizationEnvironment new platform: NativizationPlatform host.
	nativizer := OptimizingNativizer new
		environment: environment;
		method: aCompiledMethod;
		yourself.
	nativizer decompose.
	instructions := OrderedCollection new.
	nativizer firstBlock instructionsWithSuccessorsDo: [:inst | instructions add: inst].
	^instructions select: [:inst | self isLoopSend: inst]
]

{ #category : #snippets }
OBlockInlinerTest >> repeats: anObject [
	anObject size timesRepeat: [anObject foo].
	^nil
]

{ #category : #tests }
OBlockInlinerTest >> testTimesRepeatCountsDown [
	| sends test step |
	sends := self loopSendsOf: self class >> #repeats:.
	test := sends detect: [:send | send selector == #<=].
	step := sends detect: [:send | send selector == #+].
	self
		assert: test receiver isConstant;
		assert: test receiver value equals: 1;
		assert: step arguments first value equals: -1
]
