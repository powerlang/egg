"
    Copyright (c) 2026, Javier Pimás.
    See (MIT) license in root directory.

    One of the template frames that a deopt map describes, with its values.

    A deoptimization at a send inside an inlined method must create
    several template frames: one for each method in the chain of inlined
    methods, from the send site to the outer frame. The ODeoptMap of the
    send has one ODeoptFrame for each of them, and the values of all of
    them are the operands of the map. A value can be in more than one
    frame: for example, an argument that a method passes to a method
    inlined in it is in the frames of both.

    method is the CompiledMethod of the frame. sendId is the id of the
    send where the frame is stopped (SScript>>sendIds). The template JIT
    code of the method has a ResumePoint with the same id, which tells
    where in that code the frame continues when the send returns. values
    holds, in template frame order, the receiver, the arguments, the
    temporaries, the environment if the method has one, and then the
    operand stack; nil means the slot holds nil. A frame only stores its
    values: the map that has the frame stores them through put:in:at:,
    which also records the map as their user.
"

Class {
	#name : #ODeoptFrame,
	#superclass : #Object,
	#instVars : [
		'method',
		'sendId',
		'values'
	],
	#category : #IR
}

{ #category : #'instance creation' }
ODeoptFrame class >> on: aCompiledMethod at: anInteger [
	^self new method: aCompiledMethod sendId: anInteger
]

{ #category : #accessing }
ODeoptFrame >> argumentCount [
	^method argumentCount
]

{ #category : #accessing }
ODeoptFrame >> arguments [
	^values copyFrom: 2 to: self argumentCount + 1
]

{ #category : #accessing }
ODeoptFrame >> at: anInteger [
	^values at: anInteger
]

{ #category : #accessing }
ODeoptFrame >> at: anInteger put: anInstruction [
	values at: anInteger put: anInstruction
]

{ #category : #accessing }
ODeoptFrame >> environment [
	method hasEnvironment ifFalse: [^nil].
	^values at: self localCount
]

{ #category : #accessing }
ODeoptFrame >> localCount [
	| count |
	count := 1 + self argumentCount + method tempCount.
	^method hasEnvironment ifTrue: [count + 1] ifFalse: [count]
]

{ #category : #accessing }
ODeoptFrame >> method [
	^method
]

{ #category : #accessing }
ODeoptFrame >> method: aCompiledMethod sendId: anInteger [
	method := aCompiledMethod.
	sendId := anInteger.
	values := #()
]

{ #category : #copying }
ODeoptFrame >> postCopy [
	values := values copy
]

{ #category : #accessing }
ODeoptFrame >> receiver [
	^values first
]

{ #category : #accessing }
ODeoptFrame >> sendId [
	^sendId
]

{ #category : #accessing }
ODeoptFrame >> size: anInteger [
	values := Array new: anInteger
]

{ #category : #accessing }
ODeoptFrame >> stack [
	^values allButFirst: self localCount
]

{ #category : #accessing }
ODeoptFrame >> temporaries [
	| start |
	start := self argumentCount + 2.
	^values copyFrom: start to: start + method tempCount - 1
]

{ #category : #accessing }
ODeoptFrame >> temporaryAt: anInteger [
	| index |
	index := self temporaryIndex: anInteger.
	^values at: index
]

{ #category : #accessing }
ODeoptFrame >> temporaryIndex: anInteger [
	^self argumentCount + 1 + anInteger
]

{ #category : #accessing }
ODeoptFrame >> values [
	^values
]

{ #category : #enumerating }
ODeoptFrame >> valuesDo: aBlock [
	values do: [:value | value ifNotNil: [aBlock value: value]]
]
