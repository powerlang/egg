"
    Copyright (c) 2026, Javier Pimás.
    See (MIT) license in root directory.
"

Class {
	#name : #ORemoveUnusedTest,
	#superclass : #TestCase,
	#category : #'LMR.Nativizer.OCompiler.Tests'
}

{ #category : #private }
ORemoveUnusedTest >> namesAfterRemovingUnusedIn: aCompiledMethod [
	| environment nativizer names |
	environment := NativizationEnvironment new platform: NativizationPlatform aarch64_darwin.
	nativizer := OptimizingNativizer new environment: environment; method: aCompiledMethod; yourself.
	nativizer decompose; inferTypes; fragmentInstructions; removeUnusedOperations.
	names := OrderedCollection new.
	nativizer firstBlock instructionsWithSuccessorsDo: [:instruction |
		instruction isPrimitiveOperation ifTrue: [names add: instruction name]].
	^names
]

{ #category : #snippets }
ORemoveUnusedTest >> storeAfterLoad: anObject [
	anObject _byteAt: 1.
	anObject _byteAt: 1 put: 2
]

{ #category : #tests }
ORemoveUnusedTest >> testRemovesLoadsButNotStores [
	| names load store |
	names := self namesAfterRemovingUnusedIn: self class >> #storeAfterLoad:.
	load := names includes: #_byteAt:.
	store := names includes: #_byteAt:put:.
	self deny: load; assert: store
]
