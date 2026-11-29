"
    Copyright (c) 2020 Aucerna.
    See (MIT) license in root directory.
"

Class {
	#name : #OActivationContext,
	#superclass : #OLoadImplicit,
	#instVars : [
		'hasFrame',
		'spills',
		'minimumSpills',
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
	keepsEnvironment := false.
	spills := 0.
	minimumSpills := 0
]

{ #category : #testing }
OActivationContext >> keepsEnvironment [
	^keepsEnvironment
]

{ #category : #accessing }
OActivationContext >> minimumSpills: anInteger [
	minimumSpills := anInteger
]

{ #category : #accessing }
OActivationContext >> savesPreviousSelf [
	^storesPreviousSelf
]

{ #category : #accessing }
OActivationContext >> spills [
	^spills max: minimumSpills
]

{ #category : #accessing }
OActivationContext >> spills: anInteger [
	spills := anInteger.
	(spills > 0 or: [keepsEnvironment]) ifTrue: [self haveFrame]
]

{ #category : #testing }
OActivationContext >> isFrame [
	^true
]
