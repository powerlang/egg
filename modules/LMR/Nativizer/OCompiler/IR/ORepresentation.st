"
    Copyright (c) 2026, Javier Pimás.
    See (MIT) license in root directory.
"

Class {
	#name : #ORepresentation,
	#superclass : #Object,
	#category : #IR
}

{ #category : #comparing }
ORepresentation >> = anObject [
	^self class == anObject class
]

{ #category : #comparing }
ORepresentation >> hash [
	^self class hash
]

{ #category : #testing }
ORepresentation >> isObject [
	^false
]

{ #category : #testing }
ORepresentation >> isTagged [
	^false
]

{ #category : #private }
ORepresentation >> joinNativeWord: aRepresentation [
	^OMixedRepresentation new
]

{ #category : #private }
ORepresentation >> joinObjectPointer: aRepresentation [
	^OMixedRepresentation new
]

{ #category : #private }
ORepresentation >> joinTaggedInteger: aRepresentation [
	^OMixedRepresentation new
]
