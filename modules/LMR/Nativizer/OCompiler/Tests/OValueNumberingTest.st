"
    Copyright (c) 2026, Javier Pimás.
    See (MIT) license in root directory.
"

Class {
	#name : #OValueNumberingTest,
	#superclass : #TestCase,
	#category : #'LMR.Nativizer.OCompiler.Tests'
}

{ #category : #snippets }
OValueNumberingTest >> choose: anInteger [
	anInteger < 3 ifTrue: [^1].
	^2
]

{ #category : #snippets }
OValueNumberingTest >> loadsAround: anObject [
	| before after |
	before := anObject _basicULongAt: 1.
	anObject printString.
	after := anObject _basicULongAt: 1.
	^before + after
]

{ #category : #private }
OValueNumberingTest >> loadsLeftIn: aCompiledMethod [
	| environment nativizer count |
	environment := NativizationEnvironment new platform: NativizationPlatform aarch64_darwin.
	nativizer := OptimizingNativizer new environment: environment; method: aCompiledMethod; yourself.
	nativizer decompose; inferTypes; fragmentInstructions; removeRedundantCode.
	count := 0.
	nativizer firstBlock instructionsWithSuccessorsDo: [:instruction |
		(instruction isPrimitiveOperation and: [instruction name == #_basicULongAt:])
			ifTrue: [count := count + 1]].
	^count
]

{ #category : #snippets }
OValueNumberingTest >> loadsTwice: anObject [
	| before after |
	before := anObject _basicULongAt: 1.
	after := anObject _basicULongAt: 1.
	^before + after
]

{ #category : #private }
OValueNumberingTest >> separatedBranchesIn: aCompiledMethod [
	| environment nativizer count |
	environment := NativizationEnvironment new platform: NativizationPlatform aarch64_darwin.
	nativizer := OptimizingNativizer new environment: environment; method: aCompiledMethod; yourself.
	nativizer decompose; inferTypes; fragmentInstructions; removeRedundantCode.
	count := 0.
	nativizer firstBlock instructionsWithSuccessorsDo: [:instruction |
		(instruction isConditionalJump and: [instruction prev !== instruction variable])
			ifTrue: [count := count + 1]].
	^count
]

{ #category : #tests }
OValueNumberingTest >> testComparisonsPrecedeBranches [
	| count |
	count := self separatedBranchesIn: self class >> #choose:.
	self assert: count equals: 0
]

{ #category : #tests }
OValueNumberingTest >> testSendsKillLoads [
	| twice around |
	twice := self loadsLeftIn: self class >> #loadsTwice:.
	around := self loadsLeftIn: self class >> #loadsAround:.
	self assert: twice equals: 1; assert: around equals: 2
]
