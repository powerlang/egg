"
    Copyright (c) 2026, Javier Pimás.
    See (MIT) license in root directory.
"

Class {
	#name : #SendSequence,
	#superclass : #Object,
	#classVars : [
		'Current'
	],
	#category : #LMR
}

{ #category : #accessing }
SendSequence class >> current [
	^Current
]

{ #category : #initialization }
SendSequence class >> initializeFor: platformName [
	Current := nil.
	{ARM64SendSequence. AMD64SendSequence} do: [:class |
		(class handles: platformName) ifTrue: [Current := class new]]
]

{ #category : #decoding }
SendSequence >> literalIndexOfSendReturningTo: offset in: aByteArray [
	self subclassResponsibility
]

{ #category : #encoding }
SendSequence >> sendThroughLiteral: index [
	self subclassResponsibility
]
