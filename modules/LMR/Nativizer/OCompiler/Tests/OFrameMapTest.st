"
    Copyright (c) 2026, Javier Pimás.
    See (MIT) license in root directory.
"

Class {
	#name : #OFrameMapTest,
	#superclass : #TestCase,
	#category : #'LMR.Nativizer.OCompiler.Tests'
}

{ #category : #snippets }
OFrameMapTest >> dropsReceiver: anObject [
	anObject bar foo.
	^nil
]

{ #category : #snippets }
OFrameMapTest >> joins: anObject with: aBoolean [
	| joined a b c d e f g h i j k |
	joined := aBoolean ifTrue: [anObject _basicAt: 1] ifFalse: [anObject _basicAt: 2].
	a := anObject _basicAt: 1.
	b := anObject _basicAt: 2.
	c := anObject _basicAt: 3.
	d := anObject _basicAt: 4.
	e := anObject _basicAt: 5.
	f := anObject _basicAt: 6.
	g := anObject _basicAt: 7.
	h := anObject _basicAt: 8.
	i := anObject _basicAt: 9.
	j := anObject _basicAt: 10.
	k := anObject _basicAt: 11.
	anObject
		_basicAt: 1 put: a;
		_basicAt: 2 put: b;
		_basicAt: 3 put: c;
		_basicAt: 4 put: d;
		_basicAt: 5 put: e;
		_basicAt: 6 put: f;
		_basicAt: 7 put: g;
		_basicAt: 8 put: h;
		_basicAt: 9 put: i;
		_basicAt: 10 put: j;
		_basicAt: 11 put: k;
		foo.
	^joined
]

{ #category : #snippets }
OFrameMapTest >> keepsNative: anObject [
	| native |
	native := anObject _basicULongAt: 1.
	anObject foo.
	^native _asObject
]

{ #category : #snippets }
OFrameMapTest >> keepsReceiver: anObject [
	anObject bar foo: 3.
	^nil
]

{ #category : #snippets }
OFrameMapTest >> loopsForever [
	[true] whileTrue: [self foo]
]

{ #category : #private }
OFrameMapTest >> map: selector of: nativizer [
	| code site |
	code := nativizer nativize.
	site := code sendSites detect: [:each | each selector == selector].
	^site frameMap kinds
]

{ #category : #private }
OFrameMapTest >> nativizerFor: aCompiledMethod [
	| environment linker |
	environment := NativizationEnvironment new platform: NativizationPlatform aarch64_darwin.
	linker := CompositeMessageLinker new
		add: InlineMessageLinker new;
		add: LookupLinker new;
		yourself.
	^OptimizingNativizer new
		environment: environment;
		messageLinker: linker;
		method: aCompiledMethod;
		yourself
]

{ #category : #private }
OFrameMapTest >> objectSlotsAt: selector of: nativizer [
	| map |
	map := self map: selector of: nativizer.
	^map occurrencesOf: FrameMap objectSlot
]

{ #category : #snippets }
OFrameMapTest >> savesBoth: anObject [
	| first second |
	first := anObject _basicAt: 1.
	second := anObject _basicAt: 2.
	anObject foo.
	first _basicAt: 1 put: second.
	^first
]

{ #category : #snippets }
OFrameMapTest >> spillsBeforeSend: anObject [
	| a b c d e f g h i j k l |
	a := anObject _basicAt: 1.
	b := anObject _basicAt: 2.
	c := anObject _basicAt: 3.
	d := anObject _basicAt: 4.
	e := anObject _basicAt: 5.
	f := anObject _basicAt: 6.
	g := anObject _basicAt: 7.
	h := anObject _basicAt: 8.
	i := anObject _basicAt: 9.
	j := anObject _basicAt: 10.
	k := anObject _basicAt: 11.
	l := anObject _basicAt: 12.
	anObject
		_basicAt: 1 put: a;
		_basicAt: 2 put: b;
		_basicAt: 3 put: c;
		_basicAt: 4 put: d;
		_basicAt: 5 put: e;
		_basicAt: 6 put: f;
		_basicAt: 7 put: g;
		_basicAt: 8 put: h;
		_basicAt: 9 put: i;
		_basicAt: 10 put: j;
		_basicAt: 11 put: k;
		_basicAt: 12 put: l;
		foo.
	^anObject
]

{ #category : #tests }
OFrameMapTest >> testDeadSpills [
	| nativizer map spills slots live |
	nativizer := self nativizerFor: OFrameMapTest >> #spillsBeforeSend:.
	map := self map: #foo of: nativizer.
	spills := nativizer firstBlock activationRecord spills.
	slots := map copyFrom: 3 to: 2 + spills.
	live := slots asArray reject: [:each | each = FrameMap deadSlot].
	self
		assert: spills > 0;
		assert: live equals: {FrameMap objectSlot}
]

{ #category : #tests }
OFrameMapTest >> testEndlessLoopSavesSelf [
	| nativizer map |
	nativizer := self nativizerFor: OFrameMapTest >> #loopsForever.
	map := self map: #foo of: nativizer.
	self assert: map size equals: 3
]

{ #category : #tests }
OFrameMapTest >> testJoinedSpill [
	| nativizer map |
	nativizer := self nativizerFor: OFrameMapTest >> #joins:with:.
	map := self map: #foo of: nativizer.
	self assert: (map at: 3) equals: FrameMap objectSlot
]

{ #category : #tests }
OFrameMapTest >> testMapKeepsValue [
	| dropped kept before after |
	dropped := self nativizerFor: OFrameMapTest >> #dropsReceiver:.
	kept := self nativizerFor: OFrameMapTest >> #keepsReceiver:.
	before := self objectSlotsAt: #foo of: dropped.
	after := self objectSlotsAt: #foo: of: kept.
	self assert: after equals: before + 1
]

{ #category : #tests }
OFrameMapTest >> testNativeAcrossSend [
	| nativizer map |
	nativizer := self nativizerFor: OFrameMapTest >> #keepsNative:.
	map := self map: #foo of: nativizer.
	self
		assert: (map at: 1) equals: FrameMap objectSlot;
		assert: (map at: 2) equals: FrameMap objectSlot;
		assert: (map includes: FrameMap nativeSlot)
]

{ #category : #tests }
OFrameMapTest >> testSavedRegisters [
	| nativizer map saved |
	nativizer := self nativizerFor: OFrameMapTest >> #savesBoth:.
	map := self map: #foo of: nativizer.
	saved := map copyFrom: map size - 1 to: map size.
	self
		assert: (saved at: 1) equals: FrameMap objectSlot;
		assert: (saved at: 2) equals: FrameMap objectSlot
]
