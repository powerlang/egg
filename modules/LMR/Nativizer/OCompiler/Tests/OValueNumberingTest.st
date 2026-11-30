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

{ #category : #private }
OValueNumberingTest >> count: aSymbol leftIn: aCompiledMethod [
	| environment nativizer count |
	environment := NativizationEnvironment new platform: NativizationPlatform aarch64_darwin.
	nativizer := OptimizingNativizer new environment: environment; method: aCompiledMethod; yourself.
	nativizer decompose; inferTypes; fragmentInstructions; removeRedundantCode.
	count := 0.
	nativizer firstBlock instructionsWithSuccessorsDo: [:instruction |
		(instruction isPrimitiveOperation and: [instruction name == aSymbol])
			ifTrue: [count := count + 1]].
	^count
]

{ #category : #snippets }
OValueNumberingTest >> load: anObject afterStoreInto: anotherObject [
	| before after |
	before := anObject _byteAt: 1.
	anotherObject _byteAt: 1 put: 3.
	after := anObject _byteAt: 1.
	^before + after
]

{ #category : #snippets }
OValueNumberingTest >> loadsAround: anObject [
	| before after |
	before := anObject _basicULongAt: 1.
	anObject printString.
	after := anObject _basicULongAt: 1.
	^before + after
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
OValueNumberingTest >> testFoldedBranchesDropParameters [
	| entry left right join condition branch one two three four |
	entry := OBasicBlock new.
	left := OBasicBlock new.
	right := OBasicBlock new.
	join := OBasicBlock new.
	condition := OLoadConstant valued: true.
	branch := OJumpFalse variable: condition target: right implicitTarget: left.
	entry
		add: condition;
		add: branch.
	left addPredecessor: entry.
	right addPredecessor: entry.
	one := OLoadConstant valued: 1.
	two := OLoadConstant valued: 2.
	three := OLoadConstant valued: 3.
	four := OLoadConstant valued: 4.
	left
		add: one;
		add: two;
		endWithJumpTo: join.
	right
		add: three;
		add: four;
		endWithJumpTo: join.
	join
		newParameterWith: {one. three};
		newParameterWith: {two. four}.
	entry lastInstruction replaceWithUnconditional: true in: entry.
	self assert: join parameters isEmpty
]

{ #category : #tests }
OValueNumberingTest >> testSendsKillLoads [
	| twice around |
	twice := self count: #_basicULongAt: leftIn: self class >> #loadsTwice:.
	around := self count: #_basicULongAt: leftIn: self class >> #loadsAround:.
	self assert: twice equals: 1; assert: around equals: 2
]

{ #category : #tests }
OValueNumberingTest >> testStoresKillLoads [
	| loads |
	loads := self count: #_byteAt: leftIn: self class >> #load:afterStoreInto:.
	self assert: loads equals: 2
]
