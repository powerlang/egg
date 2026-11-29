"
    Copyright (c) 2026, Javier Pimás.
    See (MIT) license in root directory.
"

Class {
	#name : #OType,
	#superclass : #Object,
	#instVars : [
		'classes',
		'representation'
	],
	#category : #IR
}

{ #category : #'instance creation' }
OType class >> any [
	^self on: OAnyClass new
]

{ #category : #'instance creation' }
OType class >> classes: aCollection [
	| set |
	set := OKnownClasses new classes: aCollection asSet.
	^self on: set
]

{ #category : #'instance creation' }
OType class >> exactly: aCollection [
	| exact |
	exact := OExactClasses new classes: aCollection asSet.
	^self on: exact
]

{ #category : #'instance creation' }
OType class >> native [
	^self on: OAnyClass new representation: ONativeWord new
]

{ #category : #'instance creation' }
OType class >> of: anObject [
	^self exactly: {anObject class}
]

{ #category : #'instance creation' }
OType class >> on: aClassSet [
	^self on: aClassSet representation: aClassSet representation
]

{ #category : #'instance creation' }
OType class >> on: aClassSet representation: aRepresentation [
	^self new classes: aClassSet; representation: aRepresentation; yourself
]

{ #category : #'instance creation' }
OType class >> smallInteger [
	^self exactly: {SmallInteger}
]

{ #category : #comparing }
OType >> = anObject [
	^self class == anObject class
		and: [classes = anObject classes and: [representation = anObject representation]]
]

{ #category : #accessing }
OType >> classes [
	^classes
]

{ #category : #accessing }
OType >> classes: aClassSet [
	classes := aClassSet
]

{ #category : #accessing }
OType >> exactClass [
	^classes exactClass
]

{ #category : #comparing }
OType >> hash [
	^classes hashWith: representation
]

{ #category : #testing }
OType >> isSmallInteger [
	^representation isTagged
]

{ #category : #printing }
OType >> printOn: aStream [
	aStream print: classes; space; print: representation
]

{ #category : #accessing }
OType >> representation [
	^representation
]

{ #category : #accessing }
OType >> representation: aRepresentation [
	representation := aRepresentation
]

{ #category : #operations }
OType >> union: aType [
	| set kind |
	set := classes union: aType classes.
	kind := representation join: aType representation.
	^self class on: set representation: kind
]
