"
    Copyright (c) 2026, Javier Pimás.
    See (MIT) license in root directory.
"

Class {
	#name : #OAnyClass,
	#superclass : #OClassSet,
	#category : #IR
}

{ #category : #converting }
OAnyClass >> instanceSide [
	^self
]

{ #category : #printing }
OAnyClass >> printOn: aStream [
	aStream nextPutAll: 'any'
]

{ #category : #accessing }
OAnyClass >> representation [
	^OObjectPointer new
]

{ #category : #operations }
OAnyClass >> union: aClassSet [
	^self
]

{ #category : #private }
OAnyClass >> unionWithAll: aSet [
	^self
]

{ #category : #private }
OAnyClass >> unionWithExact: aSet [
	^self
]
