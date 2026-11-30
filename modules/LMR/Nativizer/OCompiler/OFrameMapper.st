"
    Copyright (c) 2026, Javier Pimás.
    See (MIT) license in root directory.

    Builds the FrameMap of each message send in an optimized method.

    The GC can run during any send, and then it walks the frames on the
    stack. A slot of an optimized frame may hold an object, which the GC
    must scan and update when the object moves, a native word, which it
    must skip, or a dead value, which it must ignore. Only the compiler
    knows which is which, and the answer changes from one send to the next,
    so each send gets its own map: FrameMap deadSlot, objectSlot or
    nativeSlot for each slot.

    The register allocator reports what the map needs while it allocates:
    load:from: and store:into: record the instructions that read and write
    each spill slot (in loads and stores), and save:around: records the
    values it keeps in registers pushed around each send (in saved).
    Execution starts at mapFrom:, which OptimizingNativizer>>allocate calls
    after allocation, once it has set the activation record (record).
    mapFrom: gets the method's first block and hands it to OSpillLiveness
    and OFrameSegmenter, which each walk the blocks in the order they need;
    it keeps them in liveness and segmenter, and maps every send they saw.
    A map lists the frame's fixed slots (self, native code and, if any,
    environment), which always hold objects; then the spill slots, as many
    as the record reserves (its spills), each dead unless live at the send
    and then of the kind of its value; then the caller's self, if the
    method saves it (see FrameMap); and last the saved registers, each of
    the kind of its value. The map is kept in the OMessageSend, from where
    OptimizingCodeEmitter copies it into the SendSite it emits.
"

Class {
	#name : #OFrameMapper,
	#superclass : #Object,
	#instVars : [
		'loads',
		'stores',
		'saved',
		'record',
		'liveness',
		'segmenter'
	],
	#category : #OCompiler
}

{ #category : #accessing }
OFrameMapper >> activationRecord: anActivationContext [
	record := anActivationContext
]

{ #category : #private }
OFrameMapper >> addSavedOf: aMessageSend to: kinds [
	| values |
	values := saved at: aMessageSend ifAbsent: [#()].
	values collect: [:value | segmenter kindOf: value] in: kinds
]

{ #category : #private }
OFrameMapper >> addSpillsOf: aMessageSend to: kinds [
	| slots |
	slots := self spillSlots.
	slots collect: [:slot | self kindOf: slot at: aMessageSend] in: kinds
]

{ #category : #initialization }
OFrameMapper >> initialize [
	loads := IdentityDictionary new.
	stores := IdentityDictionary new.
	saved := IdentityDictionary new
]

{ #category : #private }
OFrameMapper >> kindOf: slot at: aMessageSend [
	(liveness isLive: slot at: aMessageSend) ifFalse: [^FrameMap deadSlot].
	^segmenter kindOf: slot at: aMessageSend
]

{ #category : #recording }
OFrameMapper >> load: read from: slot [
	loads at: read put: slot
]

{ #category : #private }
OFrameMapper >> map: aMessageSend [
	| kinds map |
	kinds := OrderedCollection new.
	record fixedSlots timesRepeat: [kinds add: FrameMap objectSlot].
	self addSpillsOf: aMessageSend to: kinds.
	record savesPreviousSelf ifTrue: [kinds add: FrameMap objectSlot].
	self addSavedOf: aMessageSend to: kinds.
	map := FrameMap withAll: kinds.
	aMessageSend frameMap: map
]

{ #category : #mapping }
OFrameMapper >> mapFrom: entry [
	liveness := OSpillLiveness new
		loads: loads
		stores: stores;
		spilled: self spilledValues;
		yourself.
	segmenter := OFrameSegmenter new stores: stores.
	liveness analyze: entry.
	segmenter analyze: entry.
	liveness sendsDo: [:send | self map: send]
]

{ #category : #recording }
OFrameMapper >> save: values around: aMessageSend [
	saved at: aMessageSend put: values
]

{ #category : #private }
OFrameMapper >> spillSlots [
	| first last |
	first := record fixedSlots + 1.
	last := first + record spills - 1.
	^first to: last
]

{ #category : #private }
OFrameMapper >> spilledValues [
	| values |
	values := IdentityDictionary new.
	stores keysAndValuesDo: [:store :slot | values at: store right put: slot].
	^values
]

{ #category : #recording }
OFrameMapper >> store: write into: slot [
	stores at: write put: slot
]
