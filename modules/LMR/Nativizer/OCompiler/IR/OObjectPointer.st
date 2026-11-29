"
    Copyright (c) 2026, Javier Pimás.
    See (MIT) license in root directory.
"

Class {
	#name : #OObjectPointer,
	#superclass : #ORepresentation,
	#category : #IR
}

{ #category : #testing }
OObjectPointer >> isObject [
	^true
]

{ #category : #operations }
OObjectPointer >> join: aRepresentation [
	^aRepresentation joinObjectPointer: self
]

{ #category : #private }
OObjectPointer >> joinObjectPointer: aRepresentation [
	^self
]

{ #category : #private }
OObjectPointer >> joinTaggedInteger: aRepresentation [
	^self
]

{ #category : #printing }
OObjectPointer >> printOn: aStream [
	aStream nextPutAll: 'oop'
]
