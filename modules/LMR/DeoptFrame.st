"
    Copyright (c) 2026, Javier Pimás.
    See (MIT) license in root directory.

    Describes, for one message send of an optimized method, where to find
    the contents of the template JIT frame of one (possibly inlined) method
    while the send is active.

    Optimized code may have to continue in template JIT code (deopt), which
    keeps the receiver, arguments, temporaries, environment and pending
    operands of each method in frame slots. Only the compiler knows where
    optimized code keeps those values at each send, so the FrameMap of
    each send of an optimized method has the frames active at the send,
    innermost first (FrameMap>>frames).

    method is the CompiledMethod and sendId the send's pre-order id among
    the sends of the method's AST; the template JIT gives the method a
    ResumePoint under the same id, where its code goes on with the send's
    result in R. slots and constants describe the template frame's values
    in order: receiver, arguments, temporaries, the environment if the
    method has one, and the operand stack (see ODeoptFrame). A slot above
    zero is a slot of the optimized frame, counted like the FrameMap kinds;
    zero means the value is the constant at the same index of constants
    (nil for a dead temporary). OFrameMapper builds them and puts them in
    the FrameMap.
"

Class {
	#name : #DeoptFrame,
	#superclass : #Object,
	#instVars : [
		'method',
		'sendId',
		'slots',
		'constants'
	],
	#category : #Kernel
}

{ #category : #'instance creation' }
DeoptFrame class >> on: aCompiledMethod at: anInteger size: count [
	^self new method: aCompiledMethod sendId: anInteger size: count
]

{ #category : #accessing }
DeoptFrame >> at: anInteger putConstant: anObject [
	slots at: anInteger put: 0.
	constants at: anInteger put: anObject
]

{ #category : #accessing }
DeoptFrame >> at: anInteger putSlot: slot [
	slots at: anInteger put: slot
]

{ #category : #accessing }
DeoptFrame >> constantAt: anInteger [
	^constants at: anInteger
]

{ #category : #testing }
DeoptFrame >> isConstantAt: anInteger [
	^(slots at: anInteger) = 0
]

{ #category : #accessing }
DeoptFrame >> method [
	^method
]

{ #category : #accessing }
DeoptFrame >> method: aCompiledMethod sendId: anInteger size: count [
	method := aCompiledMethod.
	sendId := anInteger.
	slots := Array new: count.
	constants := Array new: count
]

{ #category : #accessing }
DeoptFrame >> sendId [
	^sendId
]

{ #category : #accessing }
DeoptFrame >> slotAt: anInteger [
	^slots at: anInteger
]

{ #category : #accessing }
DeoptFrame >> valueCount [
	^slots size
]
