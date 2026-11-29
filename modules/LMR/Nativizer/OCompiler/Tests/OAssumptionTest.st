"
    Copyright (c) 2026, Javier Pimás.
    See (MIT) license in root directory.
"

Class {
	#name : #OAssumptionTest,
	#superclass : #TestCase,
	#category : #'LMR.Nativizer.OCompiler.Tests'
}

{ #category : #private }
OAssumptionTest >> environment [
	^NativizationEnvironment new
		platform: NativizationPlatform aarch64_darwin;
		addLinker: LookupLinker new;
		yourself
]

{ #category : #private }
OAssumptionTest >> optimizedValueSendsIn: aCompiledMethod [
	| nativizer sends |
	nativizer := OptimizingNativizer new
		environment: self environment;
		method: aCompiledMethod;
		yourself.
	nativizer decompose.
	sends := OrderedCollection new.
	nativizer firstBlock instructionsWithSuccessorsDo: [:inst |
		(inst isMessageSend and: [inst selector == #value:]) ifTrue: [sends add: inst]].
	^sends size
]

{ #category : #snippets }
OAssumptionTest >> readsAssumed [
	^AssumedRead
]

{ #category : #snippets }
OAssumptionTest >> storesAssumed [
	AssumedStored := 3
]

{ #category : #private }
OAssumptionTest >> templateSendsValue: aCompiledMethod [
	| jit sites |
	jit := self environment newTemplateJIT.
	jit nativize: aCompiledMethod.
	sites := jit nativeCode sendSites.
	^sites anySatisfy: [:site | site selector == #value:]
]

{ #category : #tests }
OAssumptionTest >> testCompilesStoresIntoWatchedGlobalsAsSends [
	| namespace association method optimized template |
	namespace := self class module namespace.
	namespace at: #AssumedStored put: 1.
	association := namespace associationAt: #AssumedStored.
	association changeClassTo: WatchedAssociation.
	method := self class >> #storesAssumed.
	[
		optimized := self optimizedValueSendsIn: method.
		template := self templateSendsValue: method.
		self assert: optimized equals: 1; assert: template]
		ensure: [
			association changeClassTo: Association.
			namespace removeKey: #AssumedStored]
]

{ #category : #tests }
OAssumptionTest >> testFindsStoresInTheModule [
	| module namespace stored read storing reading |
	module := self class module.
	namespace := module namespace.
	namespace at: #AssumedStored put: 1; at: #AssumedRead put: 2.
	stored := namespace associationAt: #AssumedStored.
	read := namespace associationAt: #AssumedRead.
	storing := module hasStoresInto: stored.
	reading := module hasStoresInto: read.
	namespace removeKey: #AssumedStored; removeKey: #AssumedRead.
	self assert: storing; deny: reading
]
