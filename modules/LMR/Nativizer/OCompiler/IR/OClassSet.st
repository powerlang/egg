"
    Copyright (c) 2026, Javier Pimás.
    See (MIT) license in root directory.
"

Class {
	#name : #OClassSet,
	#superclass : #Object,
	#category : #IR
}

{ #category : #comparing }
OClassSet >> = anObject [
	^self class == anObject class
]

{ #category : #comparing }
OClassSet >> hash [
	^self class hash
]
