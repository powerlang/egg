"
    Copyright (c) 2026, Javier Pimás.
    See (MIT) license in root directory.
"

Class {
	#name : #OTypeInferenceTest,
	#superclass : #TestCase,
	#category : #'LMR.Nativizer.OCompiler.Tests'
}

{ #category : #private }
OTypeInferenceTest >> nativizerFor: aCompiledMethod [
	| environment |
	environment := NativizationEnvironment new platform: NativizationPlatform aarch64_darwin.
	^OptimizingNativizer new environment: environment; method: aCompiledMethod; yourself
]

{ #category : #tests }
OTypeInferenceTest >> testBlockParameterUnion [
	| type |
	type := self typeReturnedBy: OTypeSnippets >> #union:.
	self assert: type equals: OType smallInteger
]

{ #category : #tests }
OTypeInferenceTest >> testConstant [
	| type |
	type := self typeReturnedBy: OTypeSnippets >> #constant.
	self assert: type equals: OType smallInteger
]

{ #category : #tests }
OTypeInferenceTest >> testInstanceCreation [
	| type snippets |
	type := self typeReturnedBy: OTypeSnippets class >> #instance.
	snippets := OType classes: {OTypeSnippets}.
	self assert: type equals: snippets
]

{ #category : #tests }
OTypeInferenceTest >> testLoop [
	| type classes |
	type := self typeReturnedBy: OTypeSnippets >> #loop:.
	classes := OType exactly: {SmallInteger. UndefinedObject}.
	self assert: type equals: classes
]

{ #category : #tests }
OTypeInferenceTest >> testNative [
	| type |
	type := self typeReturnedBy: OTypeSnippets >> #native:.
	self assert: type equals: OType native
]

{ #category : #tests }
OTypeInferenceTest >> testPointer [
	| type |
	type := self typeReturnedBy: OTypeSnippets >> #pointer:.
	self assert: type equals: OType smallInteger
]

{ #category : #tests }
OTypeInferenceTest >> testReceiver [
	| type snippets |
	type := self typeReturnedBy: OTypeSnippets >> #receiver.
	snippets := OType classes: {OTypeSnippets}.
	self assert: type equals: snippets
]

{ #category : #tests }
OTypeInferenceTest >> testTagTest [
	| type booleans |
	type := self typeReturnedBy: OTypeSnippets >> #tagTest:.
	booleans := OType classes: {Boolean}.
	self assert: type equals: booleans
]

{ #category : #tests }
OTypeInferenceTest >> testUnionOfClasses [
	| type classes |
	type := self typeReturnedBy: OTypeSnippets >> #oneOrNil:.
	classes := OType exactly: {SmallInteger. UndefinedObject}.
	self assert: type equals: classes
]

{ #category : #private }
OTypeInferenceTest >> typeReturnedBy: aCompiledMethod [
	| nativizer return |
	nativizer := self nativizerFor: aCompiledMethod.
	nativizer decompose; inferTypes.
	nativizer firstBlock instructionsWithSuccessorsDo: [:instruction |
		instruction isReturn ifTrue: [return := instruction]].
	^return source type
]
