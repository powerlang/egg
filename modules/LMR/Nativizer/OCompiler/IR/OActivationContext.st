"
    Copyright (c) 2020 Aucerna.
    See (MIT) license in root directory.
"

Class {
	#name : #OActivationContext,
	#superclass : #OLoadImplicit,
	#instVars : [
		'hasFrame',
		'temporaries',
		'storesPreviousSelf',
		'loadsOwnNativeCode',
		'keepsEnvironment'
	],
	#category : #IR
}

{ #category : #'instance creation' }
OActivationContext class >> new [
	^self basicNew initialize
]

{ #category : #accessing }
OActivationContext >> doSavePreviousSelf [
	storesPreviousSelf := true
]

{ #category : #accessing }
OActivationContext >> doKeepEnvironment [
	keepsEnvironment := true
]

{ #category : #accessing }
OActivationContext >> doLoadOwnNativeCode [
	loadsOwnNativeCode := true
]

{ #category : #accessing }
OActivationContext >> loadsOwnNativeCode [
	^loadsOwnNativeCode
]

{ #category : #accessing }
OActivationContext >> fixedSlots [
	^keepsEnvironment ifTrue: [3] ifFalse: [2]
]

{ #category : #accessing }
OActivationContext >> hasFrame [
	^hasFrame
]

{ #category : #accessing }
OActivationContext >> haveFrame [
	hasFrame := true
]

{ #category : #accessing }
OActivationContext >> initialize [
	super initialize.
	hasFrame := false.
	storesPreviousSelf := false.
	loadsOwnNativeCode := false.
	keepsEnvironment := false
]

{ #category : #testing }
OActivationContext >> keepsEnvironment [
	^keepsEnvironment
]

{ #category : #accessing }
OActivationContext >> savesPreviousSelf [
	^storesPreviousSelf
]

{ #category : #accessing }
OActivationContext >> spills [
	^temporaries + 2 - self fixedSlots
]

{ #category : #accessing }
OActivationContext >> temporaries [
	^temporaries
]

{ #category : #accessing }
OActivationContext >> temporaries: aNumber [
	temporaries := aNumber.
	aNumber > 0 ifTrue: [self haveFrame]
]

{ #category : #testing }
OActivationContext >> isFrame [
	^true
]
