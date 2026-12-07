"
    Copyright (c) 2026, Javier Pimás.
    See (MIT) license in root directory.
"

Class {
	#name : #ResumePointsTest,
	#superclass : #TestCase,
	#category : #'LMR.Nativizer.OCompiler.Tests'
}

{ #category : #private }
ResumePointsTest >> nativizer [
	^NativizationEnvironment new
		platform: NativizationPlatform host;
		addLinker: LookupLinker new;
		newTemplateJIT
]

{ #category : #private }
ResumePointsTest >> optimizedSendIdsOf: aCompiledMethod [
	| environment nativizer ids |
	environment := NativizationEnvironment new platform: NativizationPlatform host.
	nativizer := OptimizingNativizer new
		environment: environment;
		method: aCompiledMethod;
		yourself.
	nativizer decompose.
	ids := OrderedCollection new.
	nativizer firstBlock instructionsWithSuccessorsDo: [:inst |
		inst isMessageSend ifTrue: [ids add: inst sendId]].
	^ids
]

{ #category : #snippets }
ResumePointsTest >> sends: anObject [
	^anObject foo bar + 1
]

{ #category : #tests }
ResumePointsTest >> testSendIds [
	| ids foo |
	ids := (self class >> #sends:) sexpressions sendIds.
	foo := ids keys detect: [:node | (ids at: node) = 3].
	self
		assert: ids size equals: 4;
		assert: foo selector equals: #foo
]

{ #category : #tests }
ResumePointsTest >> testSendResumePoints [
	| nativizer points code ids sends plus called |
	nativizer := self nativizer.
	nativizer nativize: self class >> #sends:.
	points := nativizer resumePoints.
	code := nativizer nativeCode.
	ids := points collect: [:point | point id].
	sends := points allButLast.
	plus := points last.
	called := sends collect: [:point | (code sendSiteReturningTo: point pc) selector].
	self
		assert: ids asArray equals: #(3 2 1);
		assert: called asArray equals: #(#foo #bar);
		assert: sends last pc < plus pc;
		assert: plus depth equals: sends first depth
]

{ #category : #tests }
ResumePointsTest >> testSendsKnowTheirIds [
	| method nativizer points resumed ids |
	method := self class >> #sends:.
	nativizer := self nativizer.
	nativizer nativize: method.
	points := nativizer resumePoints.
	resumed := points collect: [:point | point id].
	ids := self optimizedSendIdsOf: method.
	self assert: ids asArray equals: resumed asArray
]
