"
    Copyright (c) 2026, Javier Pimás.
    See (MIT) license in root directory.
"

Class {
	#name : #OMixedRepresentation,
	#superclass : #ORepresentation,
	#category : #IR
}

{ #category : #operations }
OMixedRepresentation >> join: aRepresentation [
	^self
]

{ #category : #printing }
OMixedRepresentation >> printOn: aStream [
	aStream nextPutAll: 'mixed'
]
