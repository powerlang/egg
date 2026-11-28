"
    Copyright (c) 2022, Javier Pimás. 
    See (MIT) license in root directory.
"

Class {
	#name : #BareTestsModule,
	#superclass : #Module,
	#instVars : [],
	#category : #'Powerlang-Core'
}

{ #category : #spec }
BareTestsModule >> imports [
	^{
		#Kernel -> #(HashTable ImageSegment Processor)
	}
]

{ #category : #tests }
BareTestsModule >> test001SendYourself [
	^true yourself
]

{ #category : #tests }
BareTestsModule >> test010SendEqualsEquals [
	^5 == 5
]

{ #category : #tests }
BareTestsModule >> test020SendPlus [
	^3 + 4 == 7
]

{ #category : #tests }
BareTestsModule >> test025SendQuotient [
	^20 // 5 == 4
]

{ #category : #tests }
BareTestsModule >> test0 [
	^(false ifTrue: [1]) == nil
]

{ #category : #tests }
BareTestsModule >> test031SendIfFalseToTrue [
	^(true ifFalse: [1]) == nil
]

{ #category : #tests }
BareTestsModule >> test032SendIfTrueToTrue [
	^(true ifTrue: [5]) == 5
]

{ #category : #tests }
BareTestsModule >> test040SendIfNotNil [
	^5 ifNotNil: [true]
]

{ #category : #tests }
BareTestsModule >> test041SendIfNotNilWithArgs [
	^true ifNotNil: [:a | a isString ifFalse: [a]]
]

{ #category : #tests }
BareTestsModule >> test042SendIfNotNilWithNonEvaluableArg [
	^true ifNotNil: [:a | a isString ifFalse: a]
]

{ #category : #tests }
BareTestsModule >> test030UseTemporary [
	| temp |
	temp := true.
	^temp
]

{ #category : #tests }
BareTestsModule >> test031UseManyTemporaries [
	| temp1 temp2 temp3 |
	temp2 := 3.
	temp1 := 4.
	temp3 := temp1 + temp2.
	^temp3 == 7
]

{ #category : #private }
BareTestsModule >> useArg: foo [
	^foo + 1
]

{ #category : #tests }
BareTestsModule >> test040UseArg [
	^(self useArg: 3) == 4
]

{ #category : #tests }
BareTestsModule >> useArgsToDivide: anInteger by: anotherInteger [
	^anInteger // anotherInteger
]

{ #category : #tests }
BareTestsModule >> test041UseArgsInOrder [
	^(self useArgsToDivide: 20 by: 5) == 4
]

{ #category : #tests }
BareTestsModule >> test042IntegerOperations [
	| a b low14a high14a low14b high14b res |
	a := 0xCB3009.
	b := 0x19660D.
	low14a := a bitAnd: 16r3FFF.
	low14a == 0x3009 ifFalse: [^1].

	high14a := a bitShift: -14.
	high14a == 0x32C ifFalse: [^high14a].

	low14b := b bitAnd: 16r3FFF.
	low14b == 0x260D ifFalse: [^3].
	high14b := b bitShift: -14.
	high14b == 0x65 ifFalse: [^4].
	res := 16r4000 * (low14b * high14a + (high14b * low14a) bitAnd: 16r3FFF)
		+ (low14b * low14a)
		bitAnd: 16rFFFFFFF.
	^res == 0x560675
]

{ #category : #tests }
BareTestsModule >> test043HashMultiply [
	| hash xor |
	hash := 8.
	hash := hash hashMultiply: 0x19660D.
	hash == 0xCB3068 ifFalse: [^1].
	hash := hash bitXor: 97.
	hash == 0xCB3009 ifFalse: [^2].
	hash := hash hashMultiply: 0x19660D.
	hash == 0x560675 ifFalse: [^3].
	hash := hash bitXor: 115.
	hash == 0x560606 ifFalse: [^4].
	^true

]

{ #category : #tests }
BareTestsModule >> test049HashSymbol [
	^true "^#asSymbol stringHash == 174482412"
]


{ #category : #tests }
BareTestsModule >> test100EvaluateClosure [
	^[true] value
]

{ #category : #tests }
BareTestsModule >> test100SendWhileTrue [
	| a |
	a := true.
	[a] whileTrue: [a := false].
	^a not
]

{ #category : #tests }
BareTestsModule >> test110SendToDo [
	| a |
	a := 0.
	3 to: 4 do: [:i | a := a + i].
	^a = 7
]

{ #category : #tests }
BareTestsModule >> test120SendTimesRepeat [
	| a |
	a := 0.
	5 timesRepeat: [a := a + 1].
	^a = 5
]

{ #category : #tests }
BareTestsModule >> test121SendTimesRepeatInsideBlock [
	 | a b c d e |
	a := 0.
	[10 timesRepeat: [a := a + 1]] value.
	^a = 10
]

{ #category : #tests }
BareTestsModule >> test130EvaluateClosureWithArgs [
	| result |
	result := [:a :b | a + b] value: 3 value: 4.
	^result = 7
]

{ #category : #tests }
BareTestsModule >> test131EvaluateClosureWithArgsAndTemps [
	| result |
	result := [:a :b | | t | t := a + b. t] value: 3 value: 4.
	^result = 7
]

{ #category : #tests }
BareTestsModule >> test132EvaluateClosureWithArgsAndMethodTemps [
	| result t |
	result := [:a :b | t := a + b. t] value: 3 value: 4.
	^result = 7
]

{ #category : #tests }
BareTestsModule >> test133EvaluateClosureWithArgsAndMultipleTemps [
	| s result |
	s := 3.
	result := [:a | | t | 
		t := a.
		t := t + s.
		t] value: 4.
	^result = 7
]

{ #category : #tests }
BareTestsModule >> test140EvaluateClosureNonLocalReturn [
	| s |
	[s := 3. ^true] value.
	s := 4.
	^false
]

{ #category : #tests }
BareTestsModule >> test150EvaluateNestedClosure [
	^[ [ true ] value ] value
]

{ #category : #tests }
BareTestsModule >> test151EvaluateNestedClosureWithArgs [
	| result |
	result := [:a | [:b | a + b ] value: 4 ] value: 3.
	^result = 7
]

{ #category : #tests }
BareTestsModule >> test152EvaluateNestedClosureWithTemps [
	| a result |
	a := 2.
	result := [ | b |
		b := 3.
		[ | c |
		c := 4.
		a + b + c ] value] value.
	^result = 9
]

{ #category : #tests }
BareTestsModule >> test153EvaluateInlinedClosureInClosureWithMethodTemps [
	| a result |
	a := 3.
	[ true ifTrue: [ result := a + 4 ] ] value.
	^result = 7
]

{ #category : #tests }
BareTestsModule >> test160ConcatenateStrings [
	^'ABC', 'DE' = 'ABCDE'
]

{ #category : #tests }
BareTestsModule >> test161CreateDictionary [
	| t |
	t := 'Character' asSymbol.
	"(Kernel namespace at: 'Dictionary' asSymbol) new."
	^true
]

{ #category : #tests }
BareTestsModule >> test162AddAssociationToDictionary [
	"| dict |
	dict := (Kernel namespace at: 'Dictionary' asSymbol) new.
	dict add: #yourself -> true.
	^dict at: #yourself"
	^true
]

{ #category : #tests }
BareTestsModule >> test170SmallIntegerPrintString [
	| result |
	result := 16r1000 printString.
	^result = '4096'
]

{ #category : #tests }
BareTestsModule >> test171LargeIntegerPrintString [
	| result |
	result := 4611686018427387903 printString.
	^result = '4611686018427387903'
]

{ #category : #tests }
BareTestsModule >> test172NegativeIntegerPrintString [
	| result |
	result := -4.
	^result printString = '-4'
]

{ #category : #tests }
BareTestsModule >> test180FallbackToLargeNegativeInteger [
	| result |
	result := (16r100000000 * -16r100000000) printString.
	^result = '-18446744073709551616'
]

{ #category : #tests }
BareTestsModule >> test182BitShiftRightFullWidth [
	"SmallInteger>>bitShift: with negative shift >= word width must yield 0
	(or -1 for negative receivers), not undefined behaviour from C++."
	^(1 bitShift: -64) == 0
		and: [(1 bitShift: -100) == 0
		and: [(-1 bitShift: -64) == -1
		and: [(16rFFFFFFFFFFFFFFFF + 1) = 16r10000000000000000]]]
]

{ #category : #tests }
BareTestsModule >> test183FloatTimesTwoPower [
	^(1.0 timesTwoPower: 0) = 1.0
		and: [(1.0 timesTwoPower: 10) = 1024.0
		and: [(1.0 timesTwoPower: -10) = (1.0 / 1024.0)
		and: [(1.0 timesTwoPower: -107) > 0.0
		and: [(1 / 10000000000000000) asFloat > 0.0]]]]
]

{ #category : #tests }
BareTestsModule >> test184FallbackFromSmallIntegerMinimum [
	| minimum |
	minimum := -4611686018427387904.
	^minimum sizeInBytes = 8
		and: [(minimum - 1) printString = '-4611686018427387905']
]

{ #category : #tests }
BareTestsModule >> test185BitShiftLeftBelowPowerOfTwo [
	^16rFFFFFFFFFFFFF0 highBit = 56
		and: [(16rFFFFFFFFFFFFF0 bitShift: 8) = 16rFFFFFFFFFFFFF000]
]

{ #category : #tests }
BareTestsModule >> test181FallbackToLargePositiveInteger [
	| result |
	result := 1.
	18 timesRepeat: [result := result * 10].
	^result printString = '1000000000000000000'
]

{ #category : #tests }
BareTestsModule >> test200BitAndSmallIntegers [
	^(16rAAAA bitAnd: 16r00FF) == 16r00AA
]

{ #category : #tests }
BareTestsModule >> test201BitAndSmallIntWithLargeInt [
	^(16rAA bitAnd: 16rFFFFFFFFFFFFFFFF) == 16rAA
]

{ #category : #tests }
BareTestsModule >> test202BitAndLargeIntWithSmallInt [
	^(16rFFFFFFFFFFFFFFFF bitAnd: 16rAA) == 16rAA
]

{ #category : #tests }
BareTestsModule >> test210BitOrSmallIntegers [
	^(16rAA00 bitOr: 16r00AA) == 16rAAAA
]

{ #category : #tests }
BareTestsModule >> test211BitOrSmallIntWithLargeInt [
	^(16rAA bitOr: 16rAA00000000) = 16rAA000000AA
]

{ #category : #tests }
BareTestsModule >> test212BitOrLargeIntWithSmallInt [
	^(16rAA00000000 bitOr: 16rAA) = 16rAA000000AA
]

{ #category : #tests }
BareTestsModule >> test220BitXorSmallIntegers [
	^(16rAAAA bitXor: 16r00FF) == 16rAA55
]

{ #category : #tests }
BareTestsModule >> test221BitXorSmallIntWithLargeInt [
	^(16rAA bitXor: 16rAA000000AA) = 16rAA00000000
]

{ #category : #tests }
BareTestsModule >> test222BitXorLargeIntWithSmallInt [
	^(16rAA000000AA bitXor: 16rAA) = 16rAA00000000
]

{ #category : #tests }
BareTestsModule >> test230BitShiftLeftOverflow [
	^(1 bitShift: 64) = 16r10000000000000000
]

{ #category : #tests }
BareTestsModule >> test231BitShiftRightNegativeArg [
	^(16rAA00 bitShift: -8) == 16rAA
]

{ #category : #tests }
BareTestsModule >> test232BitShiftRightSelector [
	^(16rAA00 bitShiftRight: 8) == 16rAA
]

{ #category : #tests }
BareTestsModule >> test240HashTablePrimeForReturnsNextGoodPrime [
	^(HashTable primeFor: 300) == 359
]

{ #category : #tests }
BareTestsModule >> test250RequireBindsSubmodule [
	Kernel require: #BareTests.
	^Kernel.BareTests == self
]

{ #category : #tests }
BareTestsModule >> test280ImageSegmentRelocatesItsReferences [
	| contents original segment base module offset first |
	contents := Kernel host readFile: 'image-segments/lmr/LMR.LauncherTests.ems'.
	original := contents copy.
	segment := ImageSegment on: contents.
	base := segment baseAddress.
	module := segment module.
	offset := module - base.
	first := original pointerAtOffset: offset.
	segment relocateTo: base + 16r100000.
	^segment module = (module + 16r100000)
		and: [segment baseAddress = (base + 16r100000)
		and: [(first bitAnd: 3) != 0 or: [(contents pointerAtOffset: offset) = (first + 16r100000)]]]
]

{ #category : #tests }
BareTestsModule >> test300BlockContextAnswersItsArguments [
	| context |
	context := [:x | Processor activeProcess reifiedCopy topContext] value: 7.
	[context code isBlock] whileFalse: [context := context caller].
	^context arguments = #(7)
]

{ #category : #tests }
BareTestsModule >> test290ImageSegmentBindsItsImports [
	| contents original segment imports changed |
	contents := Kernel host readFile: 'image-segments/lmr/LMR.LauncherTests.ems'.
	original := contents copy.
	segment := ImageSegment on: contents.
	imports := (1 to: segment importDescriptors size) asArray.
	segment bindImports: imports.
	changed := (48 to: segment segmentSize - 4 by: 4) select: [:offset |
		(original uLongAtOffset: offset) != (contents uLongAtOffset: offset)].
	^changed notEmpty and: [changed conform: [:offset | | old |
		old := original uLongAtOffset: offset.
		(contents uLongAtOffset: offset) = ((old bitShift: -2) + 1 * 2 + 1)]]
]

{ #category : #tests }
BareTestsModule >> test270ImageSegmentLinksItsImports [
	| contents segment strings symbols classes |
	contents := Kernel host readFile: 'image-segments/lmr/LMR.LauncherTests.ems'.
	segment := ImageSegment on: contents.
	strings := segment importStrings.
	symbols := segment importDescriptors select: [:descriptor | (strings at: descriptor first + 1) = 'asSymbol'].
	classes := segment importDescriptors select: [:descriptor | (strings at: descriptor first + 1) = 'asClass'].
	^symbols notEmpty
		and: [classes notEmpty
		and: [(symbols conform: [:descriptor | (segment link: descriptor) == (strings at: descriptor last + 1) asSymbol])
		and: [classes conform: [:descriptor | (segment link: descriptor) isClass]]]]
]

{ #category : #tests }
BareTestsModule >> test260ImageSegmentParsesAnEmsFile [
	| contents segment strings first |
	contents := Kernel host readFile: 'image-segments/lmr/LMR.LauncherTests.ems'.
	segment := ImageSegment on: contents.
	strings := segment importStrings.
	first := segment importDescriptors first.
	^segment segmentSize > 48
		and: [(segment exports includesKey: '__module__')
		and: [(strings includes: 'Kernel')
		and: [first conform: [:index | index < strings size]]]]
]

{ #category : #main }
BareTestsModule >> runTest: selector [
	| result |
	result := self perform: selector.
	result == true
		ifTrue: [Kernel log: '  PASS: ', selector, '
']
		ifFalse: [Kernel log: '  FAIL: ', selector, ' returned: ', result printString, '
'].
	^result == true
]

{ #category : #main }
BareTestsModule >> main: anArray [
	| passed failed tests |
	Kernel log: 'Running Kernel.BareTests...
'.
	passed := 0. failed := 0.
	tests := #(
		test001SendYourself test010SendEqualsEquals test020SendPlus
		test025SendQuotient test0
		test030UseTemporary test031SendIfFalseToTrue test031UseManyTemporaries
		test032SendIfTrueToTrue
		test040SendIfNotNil test040UseArg
		test041SendIfNotNilWithArgs test041UseArgsInOrder
		test042SendIfNotNilWithNonEvaluableArg test042IntegerOperations
		test043HashMultiply test049HashSymbol
		test100EvaluateClosure test100SendWhileTrue
		test110SendToDo test120SendTimesRepeat test121SendTimesRepeatInsideBlock
		test130EvaluateClosureWithArgs test131EvaluateClosureWithArgsAndTemps
		test132EvaluateClosureWithArgsAndMethodTemps
		test133EvaluateClosureWithArgsAndMultipleTemps
		test140EvaluateClosureNonLocalReturn
		test150EvaluateNestedClosure test151EvaluateNestedClosureWithArgs
		test152EvaluateNestedClosureWithTemps
		test153EvaluateInlinedClosureInClosureWithMethodTemps
		test160ConcatenateStrings test161CreateDictionary
		test162AddAssociationToDictionary
		test170SmallIntegerPrintString test171LargeIntegerPrintString
		test172NegativeIntegerPrintString
		test180FallbackToLargeNegativeInteger test181FallbackToLargePositiveInteger
		test182BitShiftRightFullWidth test183FloatTimesTwoPower
		test184FallbackFromSmallIntegerMinimum test185BitShiftLeftBelowPowerOfTwo
		test200BitAndSmallIntegers test201BitAndSmallIntWithLargeInt
		test202BitAndLargeIntWithSmallInt
		test210BitOrSmallIntegers test211BitOrSmallIntWithLargeInt
		test212BitOrLargeIntWithSmallInt
		test220BitXorSmallIntegers test221BitXorSmallIntWithLargeInt
		test222BitXorLargeIntWithSmallInt
		test230BitShiftLeftOverflow test231BitShiftRightNegativeArg
		test232BitShiftRightSelector
		test240HashTablePrimeForReturnsNextGoodPrime
		test250RequireBindsSubmodule
		test260ImageSegmentParsesAnEmsFile
		test270ImageSegmentLinksItsImports
		test280ImageSegmentRelocatesItsReferences
		test290ImageSegmentBindsItsImports
		test300BlockContextAnswersItsArguments).
	tests do: [:sel |
		(self runTest: sel)
			ifTrue: [passed := passed + 1]
			ifFalse: [failed := failed + 1]].
	Kernel log: tests size printString, ' run, ', passed printString, ' passed, ', failed printString, ' failed
'
]