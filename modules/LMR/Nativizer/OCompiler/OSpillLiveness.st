"
    Copyright (c) 2026, Javier Pimás.
    See (MIT) license in root directory.

    Finds which spill slots of an optimized frame are live at each message
    send.

    The GC can run during any send, and then it walks the frames on the
    stack. When the register allocator runs out of registers, it keeps
    values in stack slots of the frame (spill slots) and loads them back
    later. At a send, a slot whose value is loaded again after the send
    returns is live: the GC must keep its value. Any other slot is dead and
    may hold a stale value, so the GC must not look at it. OFrameMapper uses
    this answer to build the frame map of each send.

    This is a classic backward liveness analysis over the basic blocks.
    Before it runs, OFrameMapper hands it, with loads:stores:, the spill
    loads and stores the register allocator inserted: two dictionaries from
    each such instruction to the slot it reads or writes. The walk looks
    every instruction up there to know whether it touches a slot. Execution
    starts at analyze:, which takes the method's first block, visits the
    blocks in post-order (a block after the blocks it jumps to), and walks
    each one from its last instruction to its first: a load makes its slot
    live, a store makes it dead, and a send saves a copy of the live slots
    in live. A block's walk starts with the union of the slots live at the
    start of its successors, kept in liveIn. In a loop, a block needs a
    successor that was not walked yet, so the walk is repeated until no
    block gains a live slot. Answers are read with isLive:at: and sendsDo:.
    A send's frame state (OFrameState) also reads, after the send, the
    slots of its spilled values: spilled maps each spilled value to its
    slot, and keepFrameOf: makes those slots live at the send.
"

Class {
	#name : #OSpillLiveness,
	#superclass : #Object,
	#instVars : [
		'loads',
		'stores',
		'liveIn',
		'live',
		'current',
		'spilled'
	],
	#category : #OCompiler
}

{ #category : #private }
OSpillLiveness >> addLiveIn: aBasicBlock [
	| slots |
	slots := liveIn at: aBasicBlock.
	current addAll: slots
]

{ #category : #analyzing }
OSpillLiveness >> analyze: entry [
	| blocks |
	blocks := entry withSuccessorsPostOrder.
	blocks do: [:block | liveIn at: block put: Set new].
	[self propagate: blocks] whileTrue
]

{ #category : #initialization }
OSpillLiveness >> initialize [
	liveIn := IdentityDictionary new.
	live := IdentityDictionary new.
	spilled := IdentityDictionary new
]

{ #category : #testing }
OSpillLiveness >> isLive: slot at: aMessageSend [
	| slots |
	slots := live at: aMessageSend.
	^slots includes: slot
]

{ #category : #private }
OSpillLiveness >> keepFrameOf: aMessageSend [
	aMessageSend frameState valuesDo: [:value |
		spilled at: value ifPresent: [:slot | current add: slot]]
]

{ #category : #accessing }
OSpillLiveness >> loads: reads stores: writes [
	loads := reads.
	stores := writes
]

{ #category : #private }
OSpillLiveness >> propagate: blocks [
	| changed |
	changed := false.
	blocks do: [:block | (self update: block) ifTrue: [changed := true]].
	^changed
]

{ #category : #enumerating }
OSpillLiveness >> sendsDo: aBlock [
	live keysDo: aBlock
]

{ #category : #accessing }
OSpillLiveness >> spilled: aDictionary [
	spilled := aDictionary
]

{ #category : #private }
OSpillLiveness >> update: aBasicBlock [
	| previous |
	current := Set new.
	aBasicBlock successorsDo: [:successor | self addLiveIn: successor].
	aBasicBlock instructionsAsCollection
		reverseDo: [:inst | self visit: inst].
	previous := liveIn at: aBasicBlock.
	current size > previous size ifFalse: [^false].
	liveIn at: aBasicBlock put: current.
	^true
]

{ #category : #private }
OSpillLiveness >> visit: anInstruction [
	anInstruction isMessageSend ifTrue: [
		self keepFrameOf: anInstruction.
		live at: anInstruction put: current copy].
	stores at: anInstruction ifPresent: [:slot | current remove: slot ifAbsent: []].
	loads at: anInstruction ifPresent: [:slot | current add: slot]
]
