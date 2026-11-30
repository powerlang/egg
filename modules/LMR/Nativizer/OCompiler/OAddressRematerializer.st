"
    Copyright (c) 2026, Javier Pimás.
    See (MIT) license in root directory.

    Recomputes the native addresses of objects after each message send.

    _asNative answers the address of an object as a native word. The GC can
    run during any send and move the object. It updates the references to
    the object in the frame, but not the native words, so an address used
    after a send may point to where the object was before. Computing it
    again from the object after the send gives the right address.

    Execution starts at rematerializeFrom:, which OptimizingNativizer>>nativize
    calls with the method's first block before register allocation. It
    collects in natives the _asNative operations of objects that may move
    (SmallIntegers do not). For each one, OLiveRange answers the sends the
    value is live across; a copy goes after each of them, and an
    OptimizingSSAReconstructor (reconstructor) makes each use read the
    closest copy before it, joining copies with block parameters where
    paths meet. Copies left without uses, and the _asNative itself if
    unused, are removed. A copy uses the object, so the object is live
    across the send before it and the GC updates it.
"

Class {
	#name : #OAddressRematerializer,
	#superclass : #Object,
	#instVars : [
		'natives',
		'reconstructor'
	],
	#category : #OCompiler
}

{ #category : #initialization }
OAddressRematerializer >> initialize [
	natives := OrderedCollection new
]

{ #category : #private }
OAddressRematerializer >> isNative: anInstruction [
	^anInstruction isUnaryOperation
		and: [anInstruction name == #_asNative and: [anInstruction receiver producesSmallInteger not]]
]

{ #category : #private }
OAddressRematerializer >> note: anInstruction [
	(self isNative: anInstruction) ifTrue: [natives add: anInstruction]
]

{ #category : #private }
OAddressRematerializer >> rematerialize: native [
	| sends copies |
	sends := OLiveRange sendsAcross: native.
	sends isEmpty ifTrue: [^self].
	copies := sends collect: [:send | self rematerialize: native after: send].
	reconstructor setupFor: native with: copies; reconstructSSA.
	copies do: [:copy | copy dissolveIfUnused].
	native dissolveIfUnused
]

{ #category : #private }
OAddressRematerializer >> rematerialize: native after: send [
	| copy |
	copy := OUnaryOperation receiver: native receiver name: #_asNative.
	copy type: native type.
	send afterInsert: copy.
	^copy
]

{ #category : #rematerializing }
OAddressRematerializer >> rematerializeFrom: aBasicBlock [
	reconstructor := OptimizingSSAReconstructor new firstBlock: aBasicBlock.
	aBasicBlock instructionsWithSuccessorsDo: [:inst | self note: inst].
	natives do: [:native | self rematerialize: native]
]
