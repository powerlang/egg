"
    Copyright (c) 2026, Javier Pimás.
    See (MIT) license in root directory.

    What an optimized frame must tell, at one of its sends, to be turned
    into the template JIT frame of the same method.

    Deoptimization turns activations of optimized code into activations of
    the method's template JIT code. Activations stack up as sends are made,
    so the ones to convert are stopped at a send site, and send sites are
    the points where a deopt map is needed. The template frame keeps the
    receiver, arguments, temporaries, environment and pending operands in
    slots, while the optimized frame keeps them as IR values, or drops them
    once dead. A deopt map says which IR value each template slot holds at
    one OMessageSend.

    frames has an ODeoptFrame for each template frame to create (see
    below); the first one is the frame of the method where the send is.
    A frame holds its values, in template frame order: the receiver, the
    arguments, the temporaries, the environment if the method has one, and
    then the operand stack. OptimizingVisitor fills the operand stack,
    OptimizingVariableBinder the receiver, the arguments and the
    temporaries whose value is needed after the send. A nil value
    means the slot holds nil. A deopt map is an
    instruction that OptimizingVisitor inserts right after its send; the
    send and the map point to each other (deoptMap and send). Being
    in the instruction list, the map is an ordinary later user of its
    values: they stay alive across the send, replacing one updates the
    map, and every pass visits it with visitDeoptMap:. It emits no code
    and is never removed as unused (canHaveSideEffects). It reads a spilled
    value from its slot, so it never needs it in a register (needsRegister)
    and the register allocator records that read for OSpillLiveness. A send
    the source has no map for (one made by an optimization) holds nil.
    Dissolving a send dissolves its map too
    (dissolveAssociatedDeoptMap).

    A send can be inside a method that OptimizingMethodInliner inlined.
    A deoptimization at that send must create one template frame for each
    method in the chain of inlined methods, from the send site to the
    outer frame, so the map has one ODeoptFrame for each of them: first
    the frame of the method where the send is, last the outer frame. For
    example, if maxOf: x does ^3 max: x and max: is inlined, the map of
    the send of > inside max: has two frames, first the one of max: and
    then the one of maxOf:. The operands of the map are the values of all
    its frames, and each use is named by the frame and the index of the
    value in it (put:in:at:, atOperand:). When the inliner inlines a
    method, each map of the inlined method gets a copy of every frame of
    the map of the replaced send (inlinedIn:).
"

Class {
	#name : #ODeoptMap,
	#superclass : #OInstruction,
	#instVars : [
		'frames',
		'send'
	],
	#category : #IR
}

{ #category : #'instance creation' }
ODeoptMap class >> on: aCompiledMethod at: anInteger [
	| frame |
	frame := ODeoptFrame on: aCompiledMethod at: anInteger.
	^self new frame: frame
]

{ #category : #inlining }
ODeoptMap >> addCopyOf: aDeoptFrame [
	| copy |
	copy := aDeoptFrame copy.
	frames := frames copyWith: copy.
	copy values withIndexDo: [:value :index | self addUseOf: value at: copy -> index]
]

{ #category : #private }
ODeoptMap >> addUseOf: anInstruction at: anAssociation [
	anInstruction ifNotNil: [:value | value addUse: self at: anAssociation]
]

{ #category : #accessing }
ODeoptMap >> argumentCount [
	^self frame argumentCount
]

{ #category : #accessing }
ODeoptMap >> at: anInteger put: anInstruction [
	self put: anInstruction in: self frame at: anInteger
]

{ #category : #accessing }
ODeoptMap >> atOperand: anAssociation [
	^anAssociation key at: anAssociation value
]

{ #category : #accessing }
ODeoptMap >> atOperand: anAssociation put: anInstruction [
	anAssociation key at: anAssociation value put: anInstruction
]

{ #category : #visiting }
ODeoptMap >> basicAcceptVisitor: aVisitor [
	^aVisitor visitDeoptMap: self
]

{ #category : #printing }
ODeoptMap >> basicPrintString [
	^String streamContents: [:s |
		s nextPutAll: '[map #'; print: self sendId.
		self operandsDo: [:value | s space; nextPutAll: value primitivePrintString].
		s nextPut: $]]
]

{ #category : #testing }
ODeoptMap >> belongsTo: aCompiledMethod [
	^self method == aCompiledMethod
]

{ #category : #accessing }
ODeoptMap >> clearTemporaryAt: anInteger [
	| frame index value |
	frame := self frame.
	index := frame temporaryIndex: anInteger.
	value := frame at: index.
	value removeUse: self at: frame -> index.
	frame at: index put: nil
]

{ #category : #copying }
ODeoptMap >> copyAt: anInteger [
	| frame copy |
	frame := self frame.
	copy := ODeoptMap on: self method at: anInteger.
	copy stack: frame stack environment: frame environment.
	^copy
]

{ #category : #accessing }
ODeoptMap >> frame [
	^frames first
]

{ #category : #accessing }
ODeoptMap >> frame: aDeoptFrame [
	frames := Array with: aDeoptFrame
]

{ #category : #accessing }
ODeoptMap >> frames [
	^frames
]

{ #category : #testing }
ODeoptMap >> hasValue [
	^false
]

{ #category : #inlining }
ODeoptMap >> inlinedIn: aDeoptMap [
	aDeoptMap frames do: [:frame | self addCopyOf: frame]
]

{ #category : #accessing }
ODeoptMap >> method [
	^self frame method
]

{ #category : #testing }
ODeoptMap >> needsRegister [
	^false
]

{ #category : #enumerating }
ODeoptMap >> operandsDo: aBlock [
	frames do: [:frame | frame valuesDo: aBlock]
]

{ #category : #printing }
ODeoptMap >> primitivePrintString [
	^'{map}'
]

{ #category : #printing }
ODeoptMap >> printStringUsing: names [
	^String streamContents: [:s |
		s nextPutAll: 'map #'; print: self sendId.
		self operandsDo: [:value | | name |
			name := names at: value ifAbsent: ['missing'].
			s space; nextPutAll: name]]
]

{ #category : #accessing }
ODeoptMap >> put: anInstruction in: aDeoptFrame at: anInteger [
	aDeoptFrame at: anInteger put: anInstruction.
	self addUseOf: anInstruction at: aDeoptFrame -> anInteger
]

{ #category : #accessing }
ODeoptMap >> send [
	^send
]

{ #category : #accessing }
ODeoptMap >> send: aMessageSend [
	send := aMessageSend
]

{ #category : #accessing }
ODeoptMap >> sendId [
	^self frame sendId
]

{ #category : #accessing }
ODeoptMap >> stack: aCollection environment: anInstruction [
	| frame count |
	frame := self frame.
	count := frame localCount.
	frame size: count + aCollection size.
	aCollection withIndexDo: [:value :index | self put: value in: frame at: count + index].
	self put: anInstruction in: frame at: count
]

{ #category : #accessing }
ODeoptMap >> temporaryAt: anInteger [
	^self frame temporaryAt: anInteger
]

{ #category : #accessing }
ODeoptMap >> temporaryAt: anInteger put: anInstruction [
	| frame index |
	frame := self frame.
	index := frame temporaryIndex: anInteger.
	self put: anInstruction in: frame at: index
]

{ #category : #testing }
ODeoptMap >> usesResultOf: anInstruction [
	^frames anySatisfy: [:frame | frame values includes: anInstruction]
]

