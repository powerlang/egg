"
    Copyright (c) 2026, Javier Pimás.
    See (MIT) license in root directory.
"

Class {
	#name : #OTaggedInteger,
	#superclass : #ORepresentation,
	#category : #IR
}

{ #category : #testing }
OTaggedInteger >> isObject [
	^true
]

{ #category : #testing }
OTaggedInteger >> isTagged [
	^true
]

{ #category : #operations }
OTaggedInteger >> join: aRepresentation [
	^aRepresentation joinTaggedInteger: self
]

{ #category : #private }
OTaggedInteger >> joinObjectPointer: aRepresentation [
	^aRepresentation
]

{ #category : #private }
OTaggedInteger >> joinTaggedInteger: aRepresentation [
	^self
]

{ #category : #printing }
OTaggedInteger >> printOn: aStream [
	aStream nextPutAll: 'tagged'
]
