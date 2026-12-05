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
ODeoptMapTest >> maxOf: anInteger [
	^3 max: anInteger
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
ODeoptMapTest >> testInlinedMapsHaveCallers [
	| nativizer maps inner frames outer |
	nativizer := OptimizingNativizer new
		environment: self environment;
		method: self class >> #maxOf:;
		yourself.
	nativizer
		decompose;
		inferTypes;
		inlineExactSends.
	maps := self statesIn: nativizer firstBlock.
	inner := maps detect: [:map | map method selector == #max:].
	frames := inner frames.
	outer := frames last.
	self
		assert: frames size equals: 2;
		assert: frames first sendId equals: 2;
		assert: outer method selector equals: #maxOf:;
		assert: outer sendId equals: 1;
		assert: outer receiver name equals: #self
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
			assert: state frame receiver name equals: #self;
			assert: state frame arguments size equals: 1;
			assert: state frame arguments first name equals: #arg1]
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
	self assert: baz frame stack size equals: 2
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
		assert: foo frame temporaries equals: #(nil nil);
		assert: bar frame temporaries first selector equals: #foo;
		assert: bar frame temporaries last equals: nil;
		assert: baz frame temporaries equals: #(nil nil)
]

{ #category : #private }
ODeoptMapTest >> verifyDepthsOf: aCompiledMethod [
	| depths base |
	depths := self depthsOf: aCompiledMethod.
	base := aCompiledMethod tempCount + 2.
	(self statesOf: aCompiledMethod) do: [:state | | depth |
		depth := depths at: state sendId.
		self assert: state frame stack size + base equals: depth]
]
