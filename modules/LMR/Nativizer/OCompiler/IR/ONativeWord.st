"
    Copyright (c) 2026, Javier Pimás.
    See (MIT) license in root directory.
"

Class {
	#name : #ONativeWord,
	#superclass : #ORepresentation,
	#category : #IR
}

{ #category : #operations }
ONativeWord >> join: aRepresentation [
	^aRepresentation joinNativeWord: self
]

{ #category : #private }
ONativeWord >> joinNativeWord: aRepresentation [
	^self
]

{ #category : #printing }
ONativeWord >> printOn: aStream [
	aStream nextPutAll: 'native'
]
