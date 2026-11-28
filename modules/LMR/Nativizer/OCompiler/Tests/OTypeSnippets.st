"
    Copyright (c) 2026, Javier Pimás.
    See (MIT) license in root directory.
"

Class {
	#name : #OTypeSnippets,
	#superclass : #Object,
	#category : #'LMR.Nativizer.OCompiler.Tests'
}

{ #category : #snippets }
OTypeSnippets class >> instance [
	^self basicNew
]

{ #category : #snippets }
OTypeSnippets >> constant [
	^3
]

{ #category : #snippets }
OTypeSnippets >> loop: aBoolean [
	| value |
	value := 1.
	[aBoolean] whileTrue: [value := nil].
	^value
]

{ #category : #snippets }
OTypeSnippets >> native: anObject [
	^anObject _asNative
]

{ #category : #snippets }
OTypeSnippets >> oneOrNil: aBoolean [
	^aBoolean ifTrue: [1] ifFalse: [nil]
]

{ #category : #snippets }
OTypeSnippets >> pointer: anObject [
	^anObject _asPointer
]

{ #category : #snippets }
OTypeSnippets >> receiver [
	^self
]

{ #category : #snippets }
OTypeSnippets >> tagTest: anObject [
	^anObject _isSmallInteger
]

{ #category : #snippets }
OTypeSnippets >> union: aBoolean [
	^aBoolean ifTrue: [1] ifFalse: [2]
]
