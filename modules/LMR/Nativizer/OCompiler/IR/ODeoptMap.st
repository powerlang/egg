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

    method is the CompiledMethod, sendId the id of the source send
    (SScript>>sendIds), which also names its template ResumePoint. values
    holds, in template frame order, the receiver, the arguments, the
    temporaries, the environment if the method has one, and then the operand
    stack. OptimizingVisitor fills the operand stack,
    OptimizingVariableBinder the receiver, the arguments and the
    temporaries whose value is needed after the send. A nil value
    means the slot holds nil. A deopt map is an
    instruction that OptimizingVisitor inserts right after its send; the
    send and the state point to each other (deoptMap and send). Being
    in the instruction list, the state is an ordinary later user of its
    values: they stay alive across the send, replacing one updates the
    state, and every pass visits it with visitDeoptMap:. It emits no code
    and is never removed as unused (canHaveSideEffects). It reads a spilled
    value from its slot, so it never needs it in a register (needsRegister)
    and the register allocator records that read for OSpillLiveness. A send
    the source has no state for (one made by an optimization) holds nil.
    Dissolving a send dissolves its state too
    (dissolveAssociatedDeoptMap).
"

Class {
	#name : #ODeoptMap,
	#superclass : #OInstruction,
	#instVars : [
		'method',
		'sendId',
		'values',
		'send'
	],
	#category : #IR
}

{ #category : #'instance creation' }
ODeoptMap class >> on: aCompiledMethod at: anInteger [
	^self new method: aCompiledMethod sendId: anInteger
]

{ #category : #accessing }
ODeoptMap >> argumentCount [
	^method argumentCount
]

{ #category : #accessing }
ODeoptMap >> arguments [
	^values copyFrom: 2 to: self argumentCount + 1
]

{ #category : #accessing }
ODeoptMap >> at: anInteger put: anInstruction [
	values at: anInteger put: anInstruction.
	anInstruction addUse: self at: anInteger
]

{ #category : #accessing }
ODeoptMap >> atOperand: anInteger [
	^values at: anInteger
]

{ #category : #accessing }
ODeoptMap >> atOperand: anInteger put: anInstruction [
	values at: anInteger put: anInstruction
]

{ #category : #visiting }
ODeoptMap >> basicAcceptVisitor: aVisitor [
	^aVisitor visitDeoptMap: self
]

{ #category : #printing }
ODeoptMap >> basicPrintString [
	^String streamContents: [:s |
		s nextPutAll: '[state #'; print: sendId.
		self operandsDo: [:value | s space; nextPutAll: value primitivePrintString].
		s nextPut: $]]
]

{ #category : #testing }
ODeoptMap >> belongsTo: aCompiledMethod [
	^method == aCompiledMethod
]

{ #category : #accessing }
ODeoptMap >> clearTemporaryAt: anInteger [
	| index |
	index := self argumentCount + 1 + anInteger.
	(values at: index) removeUse: self at: index.
	values at: index put: nil
]

{ #category : #testing }
ODeoptMap >> hasValue [
	^false
]

{ #category : #accessing }
ODeoptMap >> localCount [
	| count |
	count := 1 + self argumentCount + method tempCount.
	^method hasEnvironment ifTrue: [count + 1] ifFalse: [count]
]

{ #category : #accessing }
ODeoptMap >> method [
	^method
]

{ #category : #accessing }
ODeoptMap >> method: aCompiledMethod sendId: anInteger [
	method := aCompiledMethod.
	sendId := anInteger
]

{ #category : #testing }
ODeoptMap >> needsRegister [
	^false
]

{ #category : #enumerating }
ODeoptMap >> operandsDo: aBlock [
	values do: [:value | value ifNotNil: [aBlock value: value]]
]

{ #category : #printing }
ODeoptMap >> primitivePrintString [
	^'{state}'
]

{ #category : #printing }
ODeoptMap >> printStringUsing: names [
	^String streamContents: [:s |
		s nextPutAll: 'state #'; print: sendId.
		self operandsDo: [:value | | name |
			name := names at: value ifAbsent: ['missing'].
			s space; nextPutAll: name]]
]

{ #category : #accessing }
ODeoptMap >> receiver [
	^values first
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
	^sendId
]

{ #category : #accessing }
ODeoptMap >> stack [
	^values allButFirst: self localCount
]

{ #category : #accessing }
ODeoptMap >> stack: aCollection environment: anInstruction [
	| count |
	count := self localCount.
	values := Array new: count + aCollection size.
	aCollection withIndexDo: [:value :index | self at: count + index put: value].
	anInstruction ifNotNil: [self at: count put: anInstruction]
]

{ #category : #accessing }
ODeoptMap >> temporaries [
	| start |
	start := self argumentCount + 2.
	^values copyFrom: start to: start + method tempCount - 1
]

{ #category : #accessing }
ODeoptMap >> temporaryAt: anInteger [
	^values at: self argumentCount + 1 + anInteger
]

{ #category : #accessing }
ODeoptMap >> temporaryAt: anInteger put: anInstruction [
	self at: self argumentCount + 1 + anInteger put: anInstruction
]

{ #category : #testing }
ODeoptMap >> usesResultOf: anInstruction [
	^values anySatisfy: [:value | value == anInstruction]
]

