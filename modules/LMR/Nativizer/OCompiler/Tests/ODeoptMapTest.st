"
    Copyright (c) 2026, Javier Pimás.
    See (MIT) license in root directory.
"

Class {
	#name : #ODeoptMapTest,
	#superclass : #TestCase,
	#category : #'LMR.Nativizer.OCompiler.Tests'
}

{ #category : #snippets }
ODeoptMapTest >> binary: anObject [
	^(anObject foo + anObject bar) * 2 - (self baz: anObject quux)
]

{ #category : #snippets }
ODeoptMapTest >> cascade: anObject [
	^anObject foo; bar: anObject baz; yourself
]

{ #category : #private }
ODeoptMapTest >> depthsOf: aCompiledMethod [
	| nativizer points depths |
	nativizer := self environment newTemplateJIT.
	nativizer nativize: aCompiledMethod.
	points := nativizer resumePoints.
	depths := Dictionary new.
	points do: [:point | depths at: point id put: point depth].
	^depths
]

{ #category : #private }
ODeoptMapTest >> environment [
	^NativizationEnvironment new
		platform: NativizationPlatform host;
		addLinker: LookupLinker new;
		yourself
]

{ #category : #snippets }
ODeoptMapTest >> keywords: anObject [
	^anObject foo: anObject bar baz: (anObject quux: 3)
]

{ #category : #snippets }
ODeoptMapTest >> loops: anObject [
	1 to: anObject size do: [:i | anObject foo: i].
	anObject size timesRepeat: [anObject bar].
	^anObject baz
]

{ #category : #snippets }
ODeoptMapTest >> pending: anObject [
	^anObject foo: anObject size bar: anObject baz
]

{ #category : #private }
ODeoptMapTest >> sendsIn: aBasicBlock [
	| instructions |
	instructions := OrderedCollection new.
	aBasicBlock instructionsWithSuccessorsDo: [:inst | instructions add: inst].
	^instructions select: [:inst | inst isMessageSend]
]

{ #category : #private }
ODeoptMapTest >> statesIn: aBasicBlock [
	| sends noted |
	sends := self sendsIn: aBasicBlock.
	noted := sends select: [:send | send deoptMap notNil].
	^noted collect: [:send | send deoptMap]
]

{ #category : #private }
ODeoptMapTest >> statesOf: aCompiledMethod [
	| nativizer |
	nativizer := OptimizingNativizer new
		environment: self environment;
		method: aCompiledMethod;
		yourself.
	nativizer decompose.
	^self statesIn: nativizer firstBlock
]

{ #category : #snippets }
ODeoptMapTest >> temporaries: anObject [
	| first second |
	first := anObject foo.
	second := first bar.
	^second baz: first
]

{ #category : #tests }
ODeoptMapTest >> testInlinedSendsHaveStates [
	| nativizer sends |
	nativizer := OptimizingNativizer new
		environment: self environment;
		method: self class >> #loops:;
		yourself.
	sends := self sendsIn: nativizer firstBlock.
	self assert: (sends conform: [:send | send deoptMap notNil])
]

{ #category : #tests }
ODeoptMapTest >> testLoopTemporaries [
	| states foo |
	states := self statesOf: self class >> #loops:.
	foo := states detect: [:state | state send selector == #foo:].
	self assert: (foo temporaryAt: 1) isBlockParameter
]

{ #category : #tests }
ODeoptMapTest >> testReceiverAndArguments [
	| states |
	states := self statesOf: self class >> #keywords:.
	self deny: states isEmpty.
	states do: [:state |
		self
			assert: state receiver name equals: #self;
			assert: state arguments size equals: 1;
			assert: state arguments first name equals: #arg1]
]

{ #category : #tests }
ODeoptMapTest >> testStacksMatchTemplateDepths [
	#(#binary: #cascade: #keywords: #temporaries:) do: [:selector |
		self verifyDepthsOf: self class >> selector]
]

{ #category : #tests }
ODeoptMapTest >> testStateFollowsSend [
	| states |
	states := self statesOf: self class >> #pending:.
	self deny: states isEmpty.
	states do: [:state | self assert: state prev == state send]
]

{ #category : #tests }
ODeoptMapTest >> testStatesKeepValuesAlive [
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

{ #category : #tests }
ODeoptMapTest >> testTemporaries [
	| states foo bar baz |
	states := self statesOf: self class >> #temporaries:.
	foo := states first.
	bar := states at: 2.
	baz := states last.
	self
		assert: states size equals: 3;
		assert: foo temporaries equals: #(nil nil);
		assert: bar temporaries first selector equals: #foo;
		assert: bar temporaries last equals: nil;
		assert: baz temporaries equals: #(nil nil)
]

{ #category : #private }
ODeoptMapTest >> verifyDepthsOf: aCompiledMethod [
	| depths base |
	depths := self depthsOf: aCompiledMethod.
	base := aCompiledMethod tempCount + 2.
	(self statesOf: aCompiledMethod) do: [:state | | depth |
		depth := depths at: state sendId.
		self assert: state stack size + base equals: depth]
]
