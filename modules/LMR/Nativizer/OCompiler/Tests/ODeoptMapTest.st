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
ODeoptMapTest >> captures: anObject [
	| value |
	value := anObject foo.
	^[value bar]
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

{ #category : #private }
ODeoptMapTest >> mapsIn: aBasicBlock [
	| sends noted |
	sends := self sendsIn: aBasicBlock.
	noted := sends select: [:send | send deoptMap notNil].
	^noted collect: [:send | send deoptMap]
]

{ #category : #private }
ODeoptMapTest >> mapsOf: aCompiledMethod [
	| nativizer |
	nativizer := OptimizingNativizer new
		environment: self environment;
		method: aCompiledMethod;
		yourself.
	nativizer decompose.
	^self mapsIn: nativizer firstBlock
]

{ #category : #snippets }
ODeoptMapTest >> maxOf: anInteger [
	^3 max: anInteger
]

{ #category : #private }
ODeoptMapTest >> nativizerFor: aCompiledMethod [
	| linker |
	linker := CompositeMessageLinker new
		add: InlineMessageLinker new;
		add: LookupLinker new;
		yourself.
	^OptimizingNativizer new
		environment: self environment;
		messageLinker: linker;
		method: aCompiledMethod;
		yourself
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

{ #category : #snippets }
ODeoptMapTest >> temporaries: anObject [
	| first second |
	first := anObject foo.
	second := first bar.
	^second baz: first
]

{ #category : #tests }
ODeoptMapTest >> testClosureCreationHasMap [
	| method maps creation depths known |
	method := self class >> #captures:.
	maps := self mapsOf: method.
	creation := maps detect: [:map | map send selector == #newClosure].
	depths := self depthsOf: method.
	known := depths includesKey: creation sendId.
	self
		assert: creation sendId equals: 2;
		assert: known
]

{ #category : #tests }
ODeoptMapTest >> testEnvironmentAllocationHasMap [
	| method last maps allocation depths known |
	method := self class >> #captures:.
	last := method sexpressions sendIds size.
	maps := self mapsOf: method.
	allocation := maps detect: [:map | map send selector == #new:].
	depths := self depthsOf: method.
	known := depths includesKey: allocation sendId.
	self
		assert: allocation sendId equals: last;
		assert: allocation frame stack isEmpty;
		assert: known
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
	maps := self mapsIn: nativizer firstBlock.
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
ODeoptMapTest >> testInlinedSendsHaveMaps [
	| nativizer sends |
	nativizer := OptimizingNativizer new
		environment: self environment;
		method: self class >> #loops:;
		yourself.
	sends := self sendsIn: nativizer firstBlock.
	self assert: (sends conform: [:send | send deoptMap notNil])
]

{ #category : #tests }
ODeoptMapTest >> testLoopMapsHoldCounter [
	| maps bar |
	maps := self mapsOf: self class >> #loops:.
	bar := maps detect: [:map | map send selector == #bar].
	self assert: bar frame stack last isBlockParameter
]

{ #category : #tests }
ODeoptMapTest >> testLoopTemporaries [
	| maps foo |
	maps := self mapsOf: self class >> #loops:.
	foo := maps detect: [:map | map send selector == #foo:].
	self assert: (foo temporaryAt: 1) isBlockParameter
]

{ #category : #tests }
ODeoptMapTest >> testMapFollowsSend [
	| maps |
	maps := self mapsOf: self class >> #pending:.
	self deny: maps isEmpty.
	maps do: [:map | self assert: map prev == map send]
]

{ #category : #tests }
ODeoptMapTest >> testMapsKeepValuesAlive [
	| nativizer maps baz |
	nativizer := self nativizerFor: self class >> #pending:.
	nativizer nativize.
	maps := self mapsIn: nativizer firstBlock.
	baz := maps detect: [:map | map sendId = 3].
	self assert: baz frame stack size equals: 2
]

{ #category : #tests }
ODeoptMapTest >> testReceiverAndArguments [
	| maps |
	maps := self mapsOf: self class >> #keywords:.
	self deny: maps isEmpty.
	maps do: [:map |
		self
			assert: map frame receiver name equals: #self;
			assert: map frame arguments size equals: 1;
			assert: map frame arguments first name equals: #arg1]
]

{ #category : #tests }
ODeoptMapTest >> testSendsWithoutMapsAreNotInlined [
	| nativizer before max after |
	nativizer := OptimizingNativizer new
		environment: self environment;
		method: self class >> #maxOf:;
		yourself.
	nativizer decompose; inferTypes.
	before := self sendsIn: nativizer firstBlock.
	max := before detect: [:send | send selector == #max:].
	max dissolveAssociatedDeoptMap.
	nativizer inlineExactSends.
	after := self sendsIn: nativizer firstBlock.
	self assert: (after includes: max)
]

{ #category : #tests }
ODeoptMapTest >> testSitesDescribeFrames [
	| nativizer code bar frames frame indexes constants |
	nativizer := self nativizerFor: self class >> #temporaries:.
	code := nativizer nativize.
	bar := code sendSites detect: [:site | site selector == #bar].
	frames := bar frameMap frames.
	frame := frames first.
	indexes := 1 to: frame valueCount.
	constants := indexes collect: [:index | frame isConstantAt: index].
	self
		assert: frames size equals: 1;
		assert: frame method equals: self class >> #temporaries:;
		assert: frame sendId equals: 2;
		assert: constants asArray equals: #(false false false true)
]

{ #category : #tests }
ODeoptMapTest >> testStacksMatchTemplateDepths [
	#(#binary: #cascade: #keywords: #loops: #temporaries:) do: [:selector |
		self verifyDepthsOf: self class >> selector]
]

{ #category : #tests }
ODeoptMapTest >> testTemporaries [
	| maps foo bar baz |
	maps := self mapsOf: self class >> #temporaries:.
	foo := maps first.
	bar := maps at: 2.
	baz := maps last.
	self
		assert: maps size equals: 3;
		assert: foo frame temporaries equals: #(nil nil);
		assert: bar frame temporaries first selector equals: #foo;
		assert: bar frame temporaries last equals: nil;
		assert: baz frame temporaries equals: #(nil nil)
]

{ #category : #private }
ODeoptMapTest >> verifyDepthsOf: aCompiledMethod [
	| depths base maps |
	depths := self depthsOf: aCompiledMethod.
	base := aCompiledMethod tempCount + 2.
	maps := self mapsOf: aCompiledMethod.
	maps do: [:map | | depth |
		depth := depths at: map sendId.
		self assert: map frame stack size + base equals: depth]
]
