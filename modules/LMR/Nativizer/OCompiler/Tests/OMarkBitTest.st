"
    Copyright (c) 2026, Javier Pimás.
    See (MIT) license in root directory.

    Checks that optimized code reads and writes mark bits without sends.

    The mark bit of an object lives in a bitmap at the start of its 4 GB
    block, not in its header. A send per access would spill the live values
    and need a frame map, so the fragmenter lowers each access inline.

    copyMarkOf:to: is the snippet: it reads one mark and writes another, as
    the header copy that GCSpace>>shallowCopy: inlines. sendsLeftIn: runs the
    nativizer up to fragmentation and answers the sends that remain.
"

Class {
	#name : #OMarkBitTest,
	#superclass : #TestCase,
	#category : #'LMR.Nativizer.OCompiler.Tests'
}

{ #category : #snippets }
OMarkBitTest >> copyMarkOf: source to: copy [
	source _hasBeenSeen
		ifTrue: [copy _beSeen]
		ifFalse: [copy _beUnseen]
]

{ #category : #private }
OMarkBitTest >> sendsLeftIn: aCompiledMethod [
	| environment nativizer sends |
	environment := NativizationEnvironment new platform: NativizationPlatform aarch64_darwin.
	nativizer := OptimizingNativizer new
		environment: environment;
		method: aCompiledMethod;
		yourself.
	nativizer decompose; inferTypes; fragmentInstructions.
	sends := OrderedCollection new.
	nativizer firstBlock instructionsWithSuccessorsDo: [:inst |
		inst isMessageSend ifTrue: [sends add: inst]].
	^sends
]

{ #category : #tests }
OMarkBitTest >> testMarkAccessesAreNotSends [
	| sends |
	sends := self sendsLeftIn: self class >> #copyMarkOf:to:.
	self assert: sends isEmpty
]
