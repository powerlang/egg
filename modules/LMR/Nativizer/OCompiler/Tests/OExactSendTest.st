"
    Copyright (c) 2026, Javier Pimás.
    See (MIT) license in root directory.
"

Class {
	#name : #OExactSendTest,
	#superclass : #TestCase,
	#category : #'LMR.Nativizer.OCompiler.Tests'
}

{ #category : #snippets }
OExactSendTest >> constantIsNil [
	^3 isNil
]

{ #category : #snippets }
OExactSendTest >> constantMax [
	^3 max: 4
]

{ #category : #private }
OExactSendTest >> nativizerFor: aCompiledMethod [
	| environment nativizer |
	environment := NativizationEnvironment new platform: NativizationPlatform aarch64_darwin.
	nativizer := OptimizingNativizer new environment: environment; method: aCompiledMethod; yourself.
	nativizer decompose; inferTypes; inlineExactSends.
	^nativizer
]

{ #category : #private }
OExactSendTest >> sendsIn: aCompiledMethod [
	| nativizer sends |
	nativizer := self nativizerFor: aCompiledMethod.
	sends := OrderedCollection new.
	nativizer firstBlock instructionsWithSuccessorsDo: [:inst |
		inst isMessageSend ifTrue: [sends add: inst selector]].
	^sends
]

{ #category : #tests }
OExactSendTest >> testConstantReceiversInline [
	| sends |
	sends := self sendsIn: self class >> #constantIsNil.
	self deny: (sends includes: #isNil)
]

{ #category : #tests }
OExactSendTest >> testControlFlowInlines [
	| method nativizer sends |
	method := self class >> #constantMax.
	nativizer := self nativizerFor: method.
	nativizer firstBlock withSuccessorsDo: [:block |
		self assert: block predecessors asSet size equals: block predecessors size].
	sends := self sendsIn: method.
	self deny: (sends includes: #max:)
]

{ #category : #tests }
OExactSendTest >> testUnknownReceiversSend [
	| sends |
	sends := self sendsIn: self class >> #unknownIsNil:.
	self assert: (sends includes: #isNil)
]

{ #category : #snippets }
OExactSendTest >> unknownIsNil: anObject [
	^anObject isNil
]
