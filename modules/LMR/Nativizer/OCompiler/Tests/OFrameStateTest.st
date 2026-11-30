"
    Copyright (c) 2026, Javier Pimás.
    See (MIT) license in root directory.
"

Class {
	#name : #OFrameStateTest,
	#superclass : #TestCase,
	#category : #'LMR.Nativizer.OCompiler.Tests'
}

{ #category : #private }
OFrameStateTest >> depthsOf: aCompiledMethod [
	| nativizer points depths |
	nativizer := self environment newTemplateJIT.
	nativizer nativize: aCompiledMethod.
	points := nativizer resumePoints.
	depths := Dictionary new.
	points do: [:point | depths at: point id put: point depth].
	^depths
]

{ #category : #private }
OFrameStateTest >> environment [
	^NativizationEnvironment new
		platform: NativizationPlatform host;
		addLinker: LookupLinker new;
		yourself
]

{ #category : #private }
OFrameStateTest >> hasFrameState: anInstruction [
	^anInstruction isMessageSend and: [anInstruction frameState isEmpty not]
]

{ #category : #snippets }
OFrameStateTest >> keywords: anObject [
	^anObject foo: anObject bar baz: (anObject quux: 3)
]

{ #category : #snippets }
OFrameStateTest >> pending: anObject [
	^anObject foo: anObject size bar: anObject baz
]

{ #category : #private }
OFrameStateTest >> statesIn: aBasicBlock [
	| instructions sends |
	instructions := OrderedCollection new.
	aBasicBlock instructionsWithSuccessorsDo: [:inst | instructions add: inst].
	sends := instructions select: [:inst | self hasFrameState: inst].
	^sends collect: [:send | send frameState]
]

{ #category : #private }
OFrameStateTest >> statesOf: aCompiledMethod [
	| nativizer |
	nativizer := OptimizingNativizer new
		environment: self environment;
		method: aCompiledMethod;
		yourself.
	nativizer decompose.
	^self statesIn: nativizer firstBlock
]

{ #category : #snippets }
OFrameStateTest >> temporaries: anObject [
	| first second |
	first := anObject foo.
	second := first bar.
	^second baz
]

{ #category : #tests }
OFrameStateTest >> testStacksMatchTemplateDepths [
	#(#keywords: #temporaries:) do: [:selector |
		self verifyDepthsOf: self class >> selector]
]

{ #category : #tests }
OFrameStateTest >> testStatesKeepValuesAlive [
	| linker nativizer states baz |
	linker := CompositeMessageLinker new
		add: InlineMessageLinker new;
		add: LookupLinker new;
		yourself.
	nativizer := OptimizingNativizer new
		environment: self environment;
		messageLinker: linker;
		method: self class >> #pending:;
		yourself.
	nativizer nativize.
	states := self statesIn: nativizer firstBlock.
	baz := states detect: [:state | state sendId = 3].
	self assert: baz stack size equals: 2
]

{ #category : #private }
OFrameStateTest >> verifyDepthsOf: aCompiledMethod [
	| depths base |
	depths := self depthsOf: aCompiledMethod.
	base := aCompiledMethod tempCount + 2.
	(self statesOf: aCompiledMethod) do: [:state | | depth |
		depth := depths at: state sendId.
		self assert: state stack size + base equals: depth]
]
