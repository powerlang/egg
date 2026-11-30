"
    Copyright (c) 2026, Javier Pimás.
    See (MIT) license in root directory.

    The message sends a value is live across.

    A value computed before a send and used after it is held in the frame
    while the send runs. OAddressRematerializer needs exactly those sends
    for each _asNative: the GC may move the object during any of them, and
    only there the address must be computed again.

    sendsAcross: takes the instruction that defines the value (definition)
    and walks backwards from each of its uses: through the instructions
    before the use, then from the end of each predecessor block, until it
    reaches the definition, which dominates every use. Sends passed on the
    way are kept in sends. A block parameter uses the value at the end of
    the predecessor it comes from, so the walk starts there. visited keeps
    the blocks already walked from their end, so loops are walked once.
"

Class {
	#name : #OLiveRange,
	#superclass : #Object,
	#instVars : [
		'definition',
		'sends',
		'visited'
	],
	#category : #OCompiler
}

{ #category : #'instance creation' }
OLiveRange class >> sendsAcross: anInstruction [
	^self new sendsAcross: anInstruction
]

{ #category : #initialization }
OLiveRange >> initialize [
	sends := OrderedCollection new.
	visited := IdentitySet new
]

{ #category : #private }
OLiveRange >> pass: anInstruction [
	anInstruction isMessageSend ifFalse: [^self].
	(sends includes: anInstruction) ifFalse: [sends add: anInstruction]
]

{ #category : #private }
OLiveRange >> reachesDefinitionFrom: anInstruction [
	anInstruction reverseDo: [:inst |
		inst == definition ifTrue: [^true].
		self pass: inst].
	^false
]

{ #category : #querying }
OLiveRange >> sendsAcross: anInstruction [
	definition := anInstruction.
	definition usesDo: [:use | self walkBackFrom: use].
	^sends
]

{ #category : #private }
OLiveRange >> walkBack: anInstruction in: aBasicBlock [
	(self reachesDefinitionFrom: anInstruction) ifTrue: [^self].
	aBasicBlock predecessors do: [:pred | self walkBackFromEndOf: pred]
]

{ #category : #private }
OLiveRange >> walkBackFrom: use [
	| user |
	user := use user.
	user isBlockParameter ifTrue: [^self walkBackFromEndOf: use name].
	self walkBack: user prev in: user basicBlock
]

{ #category : #private }
OLiveRange >> walkBackFromEndOf: aBasicBlock [
	(visited includes: aBasicBlock) ifTrue: [^self].
	visited add: aBasicBlock.
	self walkBack: aBasicBlock lastInstruction in: aBasicBlock
]
