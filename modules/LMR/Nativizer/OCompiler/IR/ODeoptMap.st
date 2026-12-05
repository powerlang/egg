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
    stack. A nil value means the slot holds nil. A deopt map is an IR node
    (OValue) but not an instruction: it is in no basic block and stands
    right after its send, which it answers as prev (and its block as
    basicBlock), so walks over uses see its values live across the send. It
    uses its values like an instruction does, so replacing a value updates
    the state, and its send counts them as used right after it: the register
    allocator keeps them alive across the call and OSpillLiveness keeps the
    slots of spilled ones live at the send. A state reads a spilled value
    from its slot, so it never needs it in a register (needsRegister). A
    send without a deopt map holds an empty one (isEmpty).
    OptimizingVisitor creates the state of each send with its environment
    and operand stack.
"

Class {
	#name : #ODeoptMap,
	#superclass : #OValue,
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
ODeoptMap >> at: anInteger put: anInstruction [
	values at: anInteger put: anInstruction.
	anInstruction addUse: self at: anInteger
]

{ #category : #accessing }
ODeoptMap >> atOperand: anInteger put: anInstruction [
	values at: anInteger put: anInstruction
]

{ #category : #accessing }
ODeoptMap >> basicBlock [
	^send basicBlock
]

{ #category : #initialization }
ODeoptMap >> initialize [
	values := #()
]

{ #category : #testing }
ODeoptMap >> isEmpty [
	^values isEmpty
]

{ #category : #accessing }
ODeoptMap >> localCount [
	| count |
	count := 1 + self argumentCount + method tempCount.
	^method hasEnvironment ifTrue: [count + 1] ifFalse: [count]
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

{ #category : #accessing }
ODeoptMap >> prev [
	"a state stands right after its send"
	^send
]

{ #category : #accessing }
ODeoptMap >> removeUses [
	values withIndexDo: [:value :index |
		value ifNotNil: [value removeUse: self at: index]]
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

{ #category : #testing }
ODeoptMap >> usesResultOf: anInstruction [
	^values anySatisfy: [:value | value == anInstruction]
]

{ #category : #enumerating }
ODeoptMap >> valuesDo: aBlock [
	values do: [:value | value ifNotNil: [aBlock value: value]]
]
