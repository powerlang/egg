"
    Copyright (c) 2026, Javier Pimás.
    See (MIT) license in root directory.

    Finds whether each spill slot of an optimized frame holds an object or a
    native word at each message send.

    The optimizing compiler can keep native words, such as raw pointers or
    untagged integers, in spill slots (see OSpillLiveness). If the GC took
    one of them for an object reference, it would follow or move garbage.
    So the frame map of each send tells, for every live slot, whether the GC
    must scan it (an object) or skip it (a native word). OFrameMapper uses
    this answer together with the liveness.

    This is a forward analysis over the basic blocks. Before it runs,
    OFrameMapper hands it, with stores:, the spill stores the register
    allocator inserted: a dictionary from each store instruction to the slot
    it writes. The walk looks every instruction up there to know whether it
    stores into a slot. Execution starts at analyze:, which takes the
    method's first block, visits the blocks in reverse post-order (a block
    before the blocks it jumps to), and walks each one from its first
    instruction to its last: a store sets the kind of its slot from the
    representation of the stored value's type (kindOf:, see OType), and a
    send saves a copy of the current kinds in kinds. A block starts with the
    kinds at the end of its predecessors, kept in out. If two of them give
    one slot different kinds, the GC would have no single answer, so that is
    an error (the allocator gives each spilled value its own slot, so it
    does not happen today). In a loop, a block needs a predecessor that was
    not walked yet, so the walk is repeated until no kinds change. Answers
    are read with kindOf:at:.
"

Class {
	#name : #OFrameSegmenter,
	#superclass : #Object,
	#instVars : [
		'stores',
		'out',
		'kinds',
		'current'
	],
	#category : #OCompiler
}

{ #category : #analyzing }
OFrameSegmenter >> analyze: entry [
	| blocks |
	blocks := entry withSuccessorsPostOrder reversed.
	blocks do: [:block | out at: block put: Dictionary new].
	[self propagate: blocks] whileTrue
]

{ #category : #initialization }
OFrameSegmenter >> initialize [
	out := IdentityDictionary new.
	kinds := IdentityDictionary new
]

{ #category : #accessing }
OFrameSegmenter >> kindOf: anInstruction [
	^anInstruction type representation isObject
		ifTrue: [FrameMap objectSlot]
		ifFalse: [FrameMap nativeSlot]
]

{ #category : #accessing }
OFrameSegmenter >> kindOf: slot at: aMessageSend [
	| known |
	known := kinds at: aMessageSend.
	^known at: slot
]

{ #category : #private }
OFrameSegmenter >> merge: kind at: slot [
	| previous |
	previous := current at: slot ifAbsent: [kind].
	previous = kind
		ifFalse: [self error: 'a spill slot holds both objects and natives'].
	current at: slot put: kind
]

{ #category : #private }
OFrameSegmenter >> mergeOut: aBasicBlock [
	| outgoing |
	outgoing := out at: aBasicBlock.
	outgoing keysAndValuesDo: [:slot :kind | self merge: kind at: slot]
]

{ #category : #private }
OFrameSegmenter >> propagate: blocks [
	| changed |
	changed := false.
	blocks do: [:block | (self update: block) ifTrue: [changed := true]].
	^changed
]

{ #category : #accessing }
OFrameSegmenter >> stores: writes [
	stores := writes
]

{ #category : #private }
OFrameSegmenter >> update: aBasicBlock [
	| previous |
	current := Dictionary new.
	aBasicBlock predecessors do: [:pred | self mergeOut: pred].
	aBasicBlock instructionsDo: [:inst | self visit: inst].
	previous := out at: aBasicBlock.
	current = previous ifTrue: [^false].
	out at: aBasicBlock put: current.
	^true
]

{ #category : #private }
OFrameSegmenter >> visit: anInstruction [
	anInstruction isMessageSend
		ifTrue: [kinds at: anInstruction put: current copy].
	stores at: anInstruction ifPresent: [:slot | | kind |
		kind := self kindOf: anInstruction right.
		current at: slot put: kind]
]
