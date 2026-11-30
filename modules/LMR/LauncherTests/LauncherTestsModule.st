"
	Copyright (c) 2026, Javier Pimás.
	See (MIT) license in root directory.
"

Class {
	#name : #LauncherTestsModule,
	#superclass : #Module,
	#category : #'LMR-LauncherTests'
}

{ #category : #spec }
LauncherTestsModule >> imports [
	^{
		#Kernel -> #(ActiveProcess Association ImageSegment MessageNotUnderstood ProcessLMRStack Processor WeakArray).
		#FFI -> #(ExternalLibrary ExternalMemory).
		#LMR -> #(Memory).
		#'FFI.Posix' -> #(DLLibrary).
		#'FFI.Windows' -> #(KernelDLL).
		#'Examples.HelloWorld' -> #(HelloWorldModule)
	}
]

{ #category : #entries }
LauncherTestsModule >> start [
	<callback: slong ()>
	^42
]

{ #category : #entries }
LauncherTestsModule >> sendsToReplacement [
	<callback: slong ()>
	^self class == LauncherTestsModule ifTrue: [1] ifFalse: [0]
]

{ #category : #entries }
LauncherTestsModule >> send [
	<callback: slong ()>
	^self answer
]

{ #category : #sending }
LauncherTestsModule >> answer [
	^42
]

{ #category : #entries }
LauncherTestsModule >> allocation [
	<callback: slong ()>
	^(ByteArray new: 3) size
]

{ #category : #entries }
LauncherTestsModule >> capture [
	<callback: slong ()>
	^self capture: 3 and: 4
]

{ #category : #testing }
LauncherTestsModule >> capture: anInteger and: anotherInteger [
	| block |
	block := [anInteger].
	^block value
]

{ #category : #entries }
LauncherTestsModule >> sumInBlock [
	| sum |
	<callback: slong ()>
	sum := 0.
	#(1 2 3) do: [:each | sum := sum + each].
	^sum
]

{ #category : #entries }
LauncherTestsModule >> captureThroughBlocks [
	<callback: slong ()>
	^self captureThroughBlocks: 5
]

{ #category : #testing }
LauncherTestsModule >> captureThroughBlocks: anInteger [
	| offset sums |
	offset := anInteger.
	sums := #(1 2) collect: [:i | namespace size. #(1 2) collect: [:j | offset + j]].
	^(sums at: 2) at: 2
]

{ #category : #entries }
LauncherTestsModule >> performAnswer [
	<callback: slong ()>
	^self perform: #answer
]

{ #category : #entries }
LauncherTestsModule >> expandsArguments [
	<callback: slong ()>
	^self invoke: #answer expanding: #()
]

{ #category : #private }
LauncherTestsModule >> invoke: aSymbol expanding: anArray [
	anArray _expandInStackSized: anArray size.
	^self lookupAndInvoke: aSymbol
]

{ #category : #entries }
LauncherTestsModule >> negations [
	| first second |
	<callback: slong ()>
	first := (true andNot: [false]) ifTrue: [1] ifFalse: [0].
	second := (false orNot: [true]) ifTrue: [0] ifFalse: [2].
	^first + second
]

{ #category : #entries }
LauncherTestsModule >> nonLocalReturn [
	<callback: slong ()>
	^self firstEven + 10
]

{ #category : #testing }
LauncherTestsModule >> firstEven [
	#(1 2 3) do: [:each | each even ifTrue: [^each]].
	^0
]

{ #category : #entries }
LauncherTestsModule >> platformNameSize [
	<callback: slong ()>
	^Kernel host platformName size
]

{ #category : #entries }
LauncherTestsModule >> add [
	<callback: slong ()>
	^3 + 4
]

{ #category : #entries }
LauncherTestsModule >> times [
	<callback: slong ()>
	^self six * 7
]

{ #category : #entries }
LauncherTestsModule >> smiTimes [
	<callback: slong ()>
	^self six _smiTimes: 7
]

{ #category : #entries }
LauncherTestsModule >> largeProduct [
	| a |
	<callback: slong ()>
	a := 30916.
	^a * 16273
]

{ #category : #entries }
LauncherTestsModule >> storesCharacters [
	<callback: slong ()>
	^(self store: $* in: (String new: 1)) first codePoint
]

{ #category : #private }
LauncherTestsModule >> store: aCharacter in: aString [
	aString at: 1 put: aCharacter.
	^aString
]

{ #category : #entries }
LauncherTestsModule >> countsDown [
	<callback: slong ()>
	^self countDownFrom: 42
]

{ #category : #private }
LauncherTestsModule >> countDownFrom: anInteger [
	| index count |
	index := anInteger + 1.
	count := 0.
	[(index := index - 1) > 0 and: [count < 100]] whileTrue: [count := count + 1].
	^count
]

{ #category : #entries }
LauncherTestsModule >> printsLargeProducts [
	<callback: slong ()>
	^(4611686018427387903 printString , (4611686018427387903 * -4611686018427387904) printString) size
]

{ #category : #entries }
LauncherTestsModule >> printsRecursiveBlock [
	| block |
	<callback: slong ()>
	block := [:x | block value: x].
	^(block printString beginsWith: 'Closure(') ifTrue: [1] ifFalse: [0]
]

{ #category : #entries }
LauncherTestsModule >> modulo [
	| a |
	<callback: slong ()>
	a := 503096068.
	^a \\ 16
]

{ #category : #entries }
LauncherTestsModule >> floatTimesInteger [
	<callback: slong ()>
	^(2.5 * 4) truncated
]

{ #category : #entries }
LauncherTestsModule >> answerIfNotNil [
	<callback: slong ()>
	self six ifNotNil: [:six | ^six].
	^0
]

{ #category : #entries }
LauncherTestsModule >> answerIfNilIfNotNil [
	| some none |
	<callback: slong ()>
	some := self six ifNil: [0] ifNotNil: [:six | six].
	none := self nothing ifNil: [1] ifNotNil: [:object | 100].
	^some + none
]

{ #category : #sending }
LauncherTestsModule >> nothing [
	^nil
]

{ #category : #sending }
LauncherTestsModule >> six [
	^6
]

{ #category : #entries }
LauncherTestsModule >> newArray [
	<callback: slong ()>
	^(Array new: 3) size
]

{ #category : #entries }
LauncherTestsModule >> newBytes [
	<callback: slong ()>
	^(ByteArray new: 5) size
]

{ #category : #entries }
LauncherTestsModule >> symbolHash [
	<callback: slong ()>
	^#launch: basicHash
]

{ #category : #entries }
LauncherTestsModule >> methodAt [
	<callback: slong ()>
	^(ActiveProcess compiledMethodAt: #launch:) isNil ifTrue: [0] ifFalse: [1]
]

{ #category : #entries }
LauncherTestsModule >> methodScan [
	| table |
	<callback: slong ()>
	table := ActiveProcess methodDictionary contents.
	1 to: table size do: [:i | (table at: i) == #launch: ifTrue: [^i]].
	^0
]

{ #category : #entries }
LauncherTestsModule >> tableSize [
	<callback: slong ()>
	^ActiveProcess methodDictionary contents size
]

{ #category : #entries }
LauncherTestsModule >> tableIndex [
	<callback: slong ()>
	^ActiveProcess methodDictionary contents indexOfHash: 503096068
]

{ #category : #entries }
LauncherTestsModule >> equates [
	<callback: slong ()>
	^(ActiveProcess methodDictionary contents equates: #launch: with: #launch:) ifTrue: [1] ifFalse: [0]
]

{ #category : #entries }
LauncherTestsModule >> emptySlot [
	<callback: slong ()>
	^ActiveProcess methodDictionary contents emptySlot isNil ifTrue: [1] ifFalse: [0]
]

{ #category : #entries }
LauncherTestsModule >> valueAt [
	<callback: slong ()>
	^(ActiveProcess methodDictionary contents valueAt: 9 ifAbsent: [nil]) isNil ifTrue: [0] ifFalse: [1]
]

{ #category : #entries }
LauncherTestsModule >> lookupKey [
	<callback: slong ()>
	^(ActiveProcess methodDictionary contents lookupKey: #launch: ifAbsent: [nil]) isNil ifTrue: [0] ifFalse: [1]
]

{ #category : #entries }
LauncherTestsModule >> hashFor [
	<callback: slong ()>
	^ActiveProcess methodDictionary contents hashFor: #launch:
]

{ #category : #entries }
LauncherTestsModule >> atIfAbsent [
	<callback: slong ()>
	^(ActiveProcess methodDictionary at: #launch: ifAbsent: [nil]) isNil ifTrue: [0] ifFalse: [1]
]

{ #category : #entries }
LauncherTestsModule >> findFirst [
	<callback: slong ()>
	^ActiveProcess methodDictionary contents findFirst: [:each | each == #launch:] startingAt: 9
]

{ #category : #entries }
LauncherTestsModule >> readsLateGlobal [
	| before |
	<callback: slong ()>
	before := self late.
	namespace at: #Late put: 42.
	before isNil ifFalse: [^0].
	self late.
	^self late
]

{ #category : #entries }
LauncherTestsModule >> writesLateGlobal [
	<callback: slong ()>
	namespace at: #Late put: 0.
	self late: 5.
	self late: 7.
	^namespace at: #Late
]

{ #category : #sending }
LauncherTestsModule >> late [
	^Late
]

{ #category : #sending }
LauncherTestsModule >> late: anInteger [
	Late := anInteger
]

{ #category : #entries }
LauncherTestsModule >> handlesDnu [
	<callback: slong ()>
	^[self zork. 0] on: MessageNotUnderstood do: [:e | e message selector size]
]

{ #category : #entries }
LauncherTestsModule >> leavesDnuUnhandled [
	<callback: slong ()>
	Kernel host startUp.
	self zork.
	^0
]

{ #category : #entries }
LauncherTestsModule >> leavesDnuUnhandledBeforeStartUp [
	<callback: slong ()>
	self zork.
	^0
]

{ #category : #entries }
LauncherTestsModule >> toByDo [
	| up down |
	<callback: slong ()>
	up := 0.
	1 to: 10 by: 3 do: [:i | up := up * 100 + i].
	down := 0.
	10 to: 1 by: -4 do: [:i | down := down * 100 + i].
	^up + down
]

{ #category : #entries }
LauncherTestsModule >> sumsInLoops [
	<callback: slong ()>
	^self sumTo: 10
]

{ #category : #testing }
LauncherTestsModule >> sumTo: anInteger [
	| sum i |
	sum := 0.
	1 to: anInteger do: [:k | sum := sum + k].
	i := anInteger.
	[i > 0] whileTrue: [
		sum := sum + i.
		i := i - 1].
	^sum
]

{ #category : #entries }
LauncherTestsModule >> dividesNegatives [
	<callback: slong ()>
	^self mix: -7
]

{ #category : #testing }
LauncherTestsModule >> mix: anInteger [
	^(anInteger bitShift: 3) + (anInteger // 4) + (anInteger \\ 5) + anInteger negated * -3
]

{ #category : #entries }
LauncherTestsModule >> answersIfNil [
	<callback: slong ()>
	^(self orThree: nil) * 10 + (self orThree: 4)
]

{ #category : #testing }
LauncherTestsModule >> orThree: anObject [
	^anObject ifNil: [3] ifNotNil: [:x | x + 1]
]

{ #category : #entries }
LauncherTestsModule >> capturesInClosures [
	<callback: slong ()>
	^(self countWith: 2) * 100 + ((self adder: 5) value: 3)
]

{ #category : #testing }
LauncherTestsModule >> countWith: anInteger [
	| count |
	count := 0.
	#(1 2 3) do: [:each | count := count + (each * anInteger)].
	^count
]

{ #category : #testing }
LauncherTestsModule >> adder: anInteger [
	^[:x | x + anInteger]
]

{ #category : #entries }
LauncherTestsModule >> returnsThroughFrames [
	<callback: slong ()>
	^(self escapeWith: 7) + 1
]

{ #category : #testing }
LauncherTestsModule >> escapeWith: anInteger [
	self valueOf: [^anInteger * 2].
	^0
]

{ #category : #entries }
LauncherTestsModule >> returnsThroughNestedBlocks [
	<callback: slong ()>
	^self sumAfterEscapeWith: 3
]

{ #category : #testing }
LauncherTestsModule >> sumAfterEscapeWith: anInteger [
	| base |
	base := anInteger + 1.
	^(self nestedEscapeWith: anInteger) + base + (self valueOf: [anInteger])
]

{ #category : #testing }
LauncherTestsModule >> nestedEscapeWith: anInteger [
	#(1 2 3) do: [:each | self valueOf: [each = 2 ifTrue: [^anInteger * each]]].
	^0
]

{ #category : #entries }
LauncherTestsModule >> ensuresReturns [
	| count |
	<callback: slong ()>
	count := 0.
	^(self oneEnsuring: [count := count + 10]) + count
]

{ #category : #testing }
LauncherTestsModule >> oneEnsuring: aBlock [
	[self valueOf: [^1]] ensure: aBlock.
	^0
]

{ #category : #entries }
LauncherTestsModule >> curtailsReturns [
	| count |
	<callback: slong ()>
	count := 0.
	^(self twoCurtailing: [count := count + 10]) + count
]

{ #category : #testing }
LauncherTestsModule >> twoCurtailing: aBlock [
	[^2] ifCurtailed: aBlock.
	^0
]

{ #category : #entries }
LauncherTestsModule >> sendsToSuper [
	<callback: slong ()>
	^self importsSizes
]

{ #category : #testing }
LauncherTestsModule >> importsSizes [
	^self imports size * 10 + super imports size
]

{ #category : #entries }
LauncherTestsModule >> rereadsSlots [
	<callback: slong ()>
	^self bump: 4
]

{ #category : #testing }
LauncherTestsModule >> bump: anInteger [
	version := anInteger.
	version := version + 1.
	^version
]

{ #category : #entries }
LauncherTestsModule >> answersFromBranches [
	<callback: slong ()>
	^(self remainderOf: 47560 by: 7) * 10 + (self remainderOf: -7 by: 5)
]

{ #category : #testing }
LauncherTestsModule >> remainderOf: anInteger by: aNumber [
	| remainder |
	aNumber = 0 ifTrue: [^0].
	aNumber isSmallInteger
		ifTrue: [
			remainder := anInteger rem: aNumber.
			(remainder = 0 or: [remainder positive = aNumber positive])
				ifTrue: [^remainder].
			^remainder + aNumber]
		ifFalse: [^nil]
]

{ #category : #entries }
LauncherTestsModule >> sumOverflows [
	<callback: slong ()>
	^(self sum: 4611686018427387903 with: 1) - 4611686018427387903
]

{ #category : #entries }
LauncherTestsModule >> sumOverflowsOnClassSide [
	<callback: slong ()>
	^(self class sum: 4611686018427387903 with: 1) - 4611686018427387903
]

{ #category : #private }
LauncherTestsModule class >> sum: aNumber with: anotherNumber [
	^aNumber + anotherNumber
]

{ #category : #entries }
LauncherTestsModule >> differenceOverflows [
	<callback: slong ()>
	^(self difference: 4611686018427387903 with: -2) - 4611686018427387903
]

{ #category : #entries }
LauncherTestsModule >> productOverflows [
	<callback: slong ()>
	^(self product: 4611686018427387903 with: 4) // 4611686018427387903
]

{ #category : #entries }
LauncherTestsModule >> multipliesFloats [
	<callback: slong ()>
	^(self product: 2.5 with: 4) truncated
]

{ #category : #entries }
LauncherTestsModule >> comparesFloats [
	<callback: slong ()>
	^(self is: 2.5 lowerThan: 3) ifTrue: [1] ifFalse: [0]
]

{ #category : #entries }
LauncherTestsModule >> equatesStrings [
	<callback: slong ()>
	^(self is: 'abc' equalTo: 'abc' copy) ifTrue: [1] ifFalse: [0]
]

{ #category : #entries }
LauncherTestsModule >> readsMinimum [
	<callback: slong ()>
	^-4611686018427387904 = (-4611686018427387903 - 1) ifTrue: [1] ifFalse: [0]
]

{ #category : #entries }
LauncherTestsModule >> shiftsMinimum [
	<callback: slong ()>
	^(-4611686018427387904 bitShift: 1) // 4611686018427387904
]

{ #category : #entries }
LauncherTestsModule >> sumsMixedSigns [
	<callback: slong ()>
	^(-4611686018427387904 - 2) + 4611686018427387904
]

{ #category : #entries }
LauncherTestsModule >> sumsNegatives [
	<callback: slong ()>
	^-4611686018427387905 + -4611686018427387905 + 9223372036854775815
]

{ #category : #entries }
LauncherTestsModule >> subtractsNegatives [
	<callback: slong ()>
	^4611686018427387904 - -4611686018427387905 - 9223372036854775800
]

{ #category : #private }
LauncherTestsModule >> difference: aNumber with: anotherNumber [
	^aNumber - anotherNumber
]

{ #category : #private }
LauncherTestsModule >> is: anObject equalTo: anotherObject [
	^anObject = anotherObject
]

{ #category : #private }
LauncherTestsModule >> is: aNumber lowerThan: anotherNumber [
	^aNumber < anotherNumber
]

{ #category : #private }
LauncherTestsModule >> product: aNumber with: anotherNumber [
	^aNumber * anotherNumber
]

{ #category : #private }
LauncherTestsModule >> sum: aNumber with: anotherNumber [
	^aNumber + anotherNumber
]

{ #category : #entries }
LauncherTestsModule >> answersAssignments [
	<callback: slong ()>
	^self storesVersion: 9
]

{ #category : #private }
LauncherTestsModule >> storesVersion: anObject [
	| previous answer |
	previous := version.
	answer := version := anObject.
	version := previous.
	^answer
]

{ #category : #entries }
LauncherTestsModule >> findsSendSites [
	<callback: slong ()>
	^self answerFromSendSite
]

{ #category : #entries }
LauncherTestsModule >> readsFrames [
	<callback: slong ()>
	^self answerFromFrame
]

{ #category : #private }
LauncherTestsModule >> answerFromFrame [
	| method |
	method := self callerMethod.
	method selector == #answerFromFrame ifFalse: [^0].
	^self callerReceiver == self ifTrue: [42] ifFalse: [1]
]

{ #category : #private }
LauncherTestsModule >> answerFromSendSite [
	^self callerSiteSelector == #callerSiteSelector ifTrue: [42] ifFalse: [0]
]

{ #category : #private }
LauncherTestsModule >> callerMethod [
	^ProcessLMRStack new codeAt: self _framePointer _asPointer
]

{ #category : #private }
LauncherTestsModule >> callerReceiver [
	^ProcessLMRStack new receiverAt: self _framePointer _asPointer
]

{ #category : #private }
LauncherTestsModule >> callerSite [
	^ProcessLMRStack new sendSiteCalling: self _framePointer _asPointer
]

{ #category : #private }
LauncherTestsModule >> callerSiteSelector [
	| site |
	site := self callerSite.
	^site isNil ifFalse: [site selector]
]

{ #category : #entries }
LauncherTestsModule >> runsPrimitiveFailureCode [
	<callback: slong ()>
	^self failingPrimitive: 40
]

{ #category : #private }
LauncherTestsModule >> failingPrimitive: anInteger [
	<primitive: LauncherTestsMissing>
	^anInteger + 2
]

{ #category : #entries }
LauncherTestsModule >> callsC [
	| ffi libc memory found |
	<callback: slong ()>
	ffi := self startFFI.
	libc := ffi libc.
	memory := libc malloc: 16.
	libc free: memory.
	found := ffi loader findSymbol: #malloc in: libc address.
	^(memory = 0 or: [found = 0]) ifTrue: [0] ifFalse: [1]
]

{ #category : #entries }
LauncherTestsModule >> readsArguments [
	| arguments |
	<callback: slong ()>
	self startFFI.
	arguments := Kernel host arguments.
	^(arguments size = 2 and: [(arguments at: 2) = 'egg']) ifTrue: [42] ifFalse: [0]
]

{ #category : #entries }
LauncherTestsModule >> readsFile [
	| contents |
	<callback: slong ()>
	self startFFI.
	contents := Kernel host readFile: 'launcher-tests-file.txt'.
	^contents = 'egg reads files' ifTrue: [contents size] ifFalse: [0]
]

{ #category : #entries }
LauncherTestsModule >> writesLongs [
	| bytes |
	<callback: slong ()>
	bytes := ByteArray new: 8.
	bytes uLongAtOffset: 4 put: 16rF0000000 + 42.
	^(bytes uLongAtOffset: 4) - 16rF0000000
]

{ #category : #entries }
LauncherTestsModule >> findsBoundModules [
	<callback: slong ()>
	Kernel host registerBoundModules.
	(Kernel load: #'LMR.LauncherTests') == self ifFalse: [^0].
	(Kernel load: #LMR) name asSymbol == #LMR ifFalse: [^0].
	^42
]

{ #category : #entries }
LauncherTestsModule >> allocatesHeap [
	| os address memory written |
	<callback: slong ()>
	self startFFI.
	os := Kernel os.
	address := os reserveAndCommit: 16r1000.
	(address bitShift: -32) = (self _oop bitShift: -32) ifFalse: [^0].
	memory := ExternalMemory at: address.
	memory at: 1 put: 42.
	written := memory at: 1.
	(os release: address) ifFalse: [^0].
	(os reserve: 16r1000) = address ifFalse: [^0].
	^written
]

{ #category : #entries }
LauncherTestsModule >> loadsSegment [
	| module |
	<callback: slong ()>
	self startFFI.
	Memory current startUp.
	module := ImageSegment load: 'launcher-tests-segment.ems'.
	^module name = 'Examples.HelloWorld' ifTrue: [42] ifFalse: [0]
]

{ #category : #entries }
LauncherTestsModule >> reservesMemory [
	| host address committed memory written released |
	<callback: slong ()>
	self startFFI.
	host := Kernel host.
	address := host reserve: 16r100000.
	address = 0 ifTrue: [^0].
	committed := host commit: 16r1000 at: address.
	committed = address ifFalse: [^0].
	memory := ExternalMemory at: address.
	memory at: 1 put: 42.
	written := memory at: 1.
	released := host release: address size: 16r100000.
	^released ifTrue: [written] ifFalse: [0]
]

{ #category : #entries }
LauncherTestsModule >> makesExecutable [
	| host address memory executable read |
	<callback: slong ()>
	self startFFI.
	host := Kernel host.
	address := host reserve: 16r100000.
	host commit: 16r1000 at: address.
	memory := ExternalMemory at: address.
	memory at: 1 put: 42.
	executable := host makeExecutable: address size: 16r1000.
	read := memory at: 1.
	host release: address size: 16r100000.
	^executable ifTrue: [read] ifFalse: [0]
]

{ #category : #entries }
LauncherTestsModule >> collectsGarbage [
	| kept |
	<callback: slong ()>
	self startFFI.
	Memory current startUp.
	kept := Array new: 8190.
	kept at: 1 put: 42.
	1 to: 200 do: [:i | (Array new: 8190) atAllPut: true].
	^kept at: 1
]

{ #category : #entries }
LauncherTestsModule >> keepsEnvironmentAcrossCallbacks [
	| library ring method entry called total |
	<callback: slong ()>
	library := self testLibrary.
	Memory current startUp.
	ring := (1 to: 100) collect: [:i | Array new: i].
	method := self namespace at: #allocatesInCallback.
	entry := method nativeCodeAddress.
	called := library callBack: entry times: 2.
	total := self valueOf: [ring inject: 0 into: [:sum :each | sum + each size]].
	^called + total
]

{ #category : #private }
LauncherTestsModule >> valueOf: aBlock [
	^aBlock value
]

{ #category : #entries }
LauncherTestsModule >> collectsOldSpace [
	| kept held weak |
	<callback: slong ()>
	self startFFI.
	Memory current startUp.
	kept := (1 to: 100) collect: [:i | Array new: i].
	held := Array new: 3.
	weak := WeakArray new: 2.
	weak at: 1 put: held; at: 2 put: (Array new: 4).
	1 to: 300 do: [:i | (Array new: 8190) atAllPut: true].
	Memory current collect.
	(weak at: 1) == held ifFalse: [^1].
	(weak at: 2) isNil ifFalse: [^2].
	^kept inject: 0 into: [:sum :each | sum + each size]
]

{ #category : #entries }
LauncherTestsModule >> dropsUnreferencedStacks [
	| before |
	<callback: slong ()>
	self startFFI.
	Memory current startUp.
	Processor enableInterrupts: true.
	ProcessLMRStack on: nil.
	before := ProcessLMRStack registeredInstances size.
	1 to: 300 do: [:i | (Array new: 8190) atAllPut: true].
	Memory current collect.
	^before - ProcessLMRStack registeredInstances size
]

{ #category : #entries }
LauncherTestsModule >> allocatesInCallback [
	<callback: slong ()>
	1 to: 200 do: [:i | (Array new: 8190) atAllPut: true].
	^1
]

{ #category : #entries }
LauncherTestsModule >> nestsCallbacks [
	| library ring method entry called total |
	<callback: slong ()>
	library := self testLibrary.
	Memory current startUp.
	ring := (1 to: 100) collect: [:i | Array new: i].
	method := self namespace at: #allocatesInCallback.
	entry := method nativeCodeAddress.
	called := library callBack: entry times: 2.
	total := ring inject: 0 into: [:sum :each | sum + each size].
	^called + total
]

{ #category : #entries }
LauncherTestsModule >> startsMemory [
	| bytes |
	<callback: slong ()>
	self startFFI.
	Memory current startUp.
	bytes := ByteArray new: 200000.
	^bytes size = 200000 ifTrue: [42] ifFalse: [0]
]

{ #category : #entries }
LauncherTestsModule >> callsOutWithIntegers [
	<callback: slong ()>
	^self testLibrary labs: -42
]

{ #category : #entries }
LauncherTestsModule >> callsOutWithDoubles [
	<callback: slong ()>
	^((self testLibrary sqrt: 2.25) * 4.0) truncated
]

{ #category : #entries }
LauncherTestsModule >> callsOutWithFloats [
	<callback: slong ()>
	^((self testLibrary sqrtf: 6.25) * 4) truncated
]

{ #category : #entries }
LauncherTestsModule >> passesStackArguments [
	<callback: slong ()>
	^self testLibrary
		stackArguments: 1 a2: 2 a3: 3 a4: 4 a5: 5 a6: 6 a7: 7 a8: 8 a9: 9 a10: -10 a11: 11 a12: 12
]

{ #category : #entries }
LauncherTestsModule >> passesFloatArguments [
	<callback: slong ()>
	^(self testLibrary
		floatArguments: 1.5 d2: 2.5 d3: 3.5 d4: 4.5 d5: 5.5 d6: 6.5 d7: 7.5 d8: 8.5 f9: 9.5 d10: 10.5 f11: 11.5) truncated
]

{ #category : #entries }
LauncherTestsModule >> reifiesStack [
	| top |
	<callback: slong ()>
	top := self reifiedFrom: 7.
	(top receiver == self and: [top code selector == #reifiedFrom:]) ifFalse: [^1].
	top arguments = #(7) ifFalse: [^2].
	^top caller code selector == #reifiesStack ifTrue: [42] ifFalse: [3]
]

{ #category : #entries }
LauncherTestsModule >> keepsYoungImports [
	| contents segment strings index module selector |
	<callback: slong ()>
	self startFFI.
	Memory current startUp.
	contents := Kernel host readFile: 'launcher-tests-segment.ems'.
	segment := ImageSegment on: contents.
	strings := segment importStrings.
	index := strings indexOf: 'main:'.
	strings at: index put: 'launcherTestsFresh:'.
	module := segment install.
	1 to: 300 do: [:i | (Array new: 8190) atAllPut: true].
	selector := module class methodDictionary keys detect: [:s | s size = 19] ifNone: [^1].
	^selector asString = 'launcherTestsFresh:' ifTrue: [42] ifFalse: [2]
]

{ #category : #entries }
LauncherTestsModule >> keepsYoungStores [
	| previous kept |
	<callback: slong ()>
	self startFFI.
	Memory current startUp.
	previous := version.
	self keepFresh.
	1 to: 300 do: [:i | (Array new: 8190) atAllPut: true].
	kept := version.
	version := previous.
	^kept first
]

{ #category : #private }
LauncherTestsModule >> keepFresh [
	version := Array with: 42
]

{ #category : #entries }
LauncherTestsModule >> keepsSpillsAcrossCollections [
	| first |
	<callback: slong ()>
	self startFFI.
	Memory current startUp.
	first := self holdsAcrossCollections.
	Memory current collectYoung.
	^first + self holdsAcrossCollections
]

{ #category : #private }
LauncherTestsModule >> holdsAcrossCollections [
	| first second third fourth fifth |
	first := Array with: 1.
	Memory current collectYoung.
	second := Array with: 2.
	third := Array with: 3.
	Memory current collectYoung.
	fourth := Array with: 4.
	fifth := Array with: 5.
	Memory current collectYoung.
	^first first + second first + third first + fourth first + fifth first
]

{ #category : #entries }
LauncherTestsModule >> keepsNativesAcrossCollections [
	<callback: slong ()>
	self startFFI.
	Memory current startUp.
	^self holdsNativeAcrossCollection
]

{ #category : #private }
LauncherTestsModule >> holdsNativeAcrossCollection [
	"an optimized frame maps the native, so the GC must leave it as it was"
	| young address native kept mapped |
	young := Array with: 42.
	address := young _asPointer.
	native := address _asNative.
	Memory current collectYoung.
	kept := native _asObject _asPointer = address.
	mapped := self callerSite frameMap notNil.
	^kept == mapped ifTrue: [42] ifFalse: [0]
]

{ #category : #entries }
LauncherTestsModule >> keepsSpillsBesideEnvironment [
	<callback: slong ()>
	self startFFI.
	Memory current startUp.
	^self holdsBesideClosure
]

{ #category : #private }
LauncherTestsModule >> holdsBesideClosure [
	| first second block |
	first := Array with: 1.
	block := [first first + 10].
	second := Array with: 2.
	Memory current collectYoung.
	^first first + second first + (self valueOf: block)
]

{ #category : #entries }
LauncherTestsModule >> keepsManySpills [
	<callback: slong ()>
	^self sumsManyFrom: 1
]

{ #category : #private }
LauncherTestsModule >> sumsManyFrom: anInteger [
	"the yourself sends keep all twenty values alive across a send"
	| one two three four five six seven eight nine ten eleven twelve thirteen fourteen fifteen sixteen seventeen eighteen nineteen twenty |
	one := anInteger yourself.
	two := one + 1.
	three := two + 1.
	four := three + 1.
	five := four + 1.
	six := five + 1.
	seven := six + 1.
	eight := seven + 1.
	nine := eight + 1.
	ten := nine + 1.
	eleven := ten + 1.
	twelve := eleven + 1.
	thirteen := twelve + 1.
	fourteen := thirteen + 1.
	fifteen := fourteen + 1.
	sixteen := fifteen + 1.
	seventeen := sixteen + 1.
	eighteen := seventeen + 1.
	nineteen := eighteen + 1.
	twenty := nineteen + 1.
	one yourself.
	^one + two + three + four + five + six + seven + eight + nine + ten + eleven + twelve + thirteen + fourteen + fifteen + sixteen + seventeen + eighteen + nineteen + twenty
]

{ #category : #entries }
LauncherTestsModule >> leavesDnuUnhandledInHelper [
	"nest: leaves stale words where the frame of failsWith: goes"
	<callback: slong ()>
	Kernel host startUp.
	self nest: 20.
	^self failsWith: 3
]

{ #category : #private }
LauncherTestsModule >> failsWith: anInteger [
	"the yourself sends keep the temporaries in spill slots"
	| first second third fourth fifth |
	first := anInteger * 2.
	self zork.
	second := first + 1.
	third := first + 2.
	fourth := first + 3.
	fifth := first + 4.
	self yourself; yourself.
	^first + second + third + fourth + fifth
]

{ #category : #private }
LauncherTestsModule >> nest: anInteger [
	anInteger = 0 ifTrue: [^0].
	^(self nest: anInteger - 1) + 1
]

{ #category : #entries }
LauncherTestsModule >> keepsSymbolIdentity [
	| module |
	<callback: slong ()>
	self startFFI.
	'size' asSymbol == #size ifFalse: [^1].
	(self class >> #keepsSymbolIdentity) selector == #keepsSymbolIdentity ifFalse: [^2].
	Memory current startUp.
	module := ImageSegment load: 'launcher-tests-segment.ems'.
	^(module class methodDictionary keys anySatisfy: [:selector | selector == #main:])
		ifTrue: [42]
		ifFalse: [3]
]

{ #category : #entries }
LauncherTestsModule >> reifiesBlockArguments [
	| context |
	<callback: slong ()>
	context := [:x | Processor activeProcess reifiedCopy topContext] value: 7.
	[context code isBlock] whileFalse: [context := context caller].
	^context arguments = #(7) ifTrue: [42] ifFalse: [0]
]

{ #category : #entries }
LauncherTestsModule >> hidesSlotsInBacktraces [
	<callback: slong ()>
	^self hidesSlotsSpilling: (1 to: 12) asArray
]

{ #category : #private }
LauncherTestsModule >> hidesSlotsSpilling: anArray [
	"an optimized frame keeps a native and dead spills of integers at the send; backtraces must show neither"
	| native a b c d e f g h i j k l context hidden mapped kept |
	native := (anArray _basicAt: 1) _asNative.
	a := anArray _basicAt: 1.
	b := anArray _basicAt: 2.
	c := anArray _basicAt: 3.
	d := anArray _basicAt: 4.
	e := anArray _basicAt: 5.
	f := anArray _basicAt: 6.
	g := anArray _basicAt: 7.
	h := anArray _basicAt: 8.
	i := anArray _basicAt: 9.
	j := anArray _basicAt: 10.
	k := anArray _basicAt: 11.
	l := anArray _basicAt: 12.
	anArray
		_basicAt: 1 put: a;
		_basicAt: 2 put: b;
		_basicAt: 3 put: c;
		_basicAt: 4 put: d;
		_basicAt: 5 put: e;
		_basicAt: 6 put: f;
		_basicAt: 7 put: g;
		_basicAt: 8 put: h;
		_basicAt: 9 put: i;
		_basicAt: 10 put: j;
		_basicAt: 11 put: k;
		_basicAt: 12 put: l.
	context := self reifiedCaller.
	hidden := self showsNoIntegers: context temps.
	mapped := self callerSite frameMap notNil.
	kept := native _asSmallInteger = 1.
	^(hidden == mapped and: [kept]) ifTrue: [42] ifFalse: [0]
]

{ #category : #private }
LauncherTestsModule >> reifiedCaller [
	^Processor activeProcess reifiedCopy topContext caller
]

{ #category : #private }
LauncherTestsModule >> reifiedFrom: anInteger [
	^Processor activeProcess reifiedCopy topContext
]

{ #category : #private }
LauncherTestsModule >> showsNoIntegers: aCollection [
	^aCollection conform: [:temp | temp isSmallInteger not]
]

{ #category : #entries }
LauncherTestsModule >> sendsBoundExtension [
	<callback: slong ()>
	self startFFI.
	^#[7 8 9] externalCopy at: 2
]

{ #category : #entries }
LauncherTestsModule >> copiesStringOut [
	| copy |
	<callback: slong ()>
	self startFFI.
	copy := 'egg' externalCopy.
	^(copy at: 2) + (copy at: 4)
]

{ #category : #entries }
LauncherTestsModule >> logarithm [
	<callback: slong ()>
	self startFFI.
	^(1000.0 ln * 100) truncated
]

{ #category : #entries }
LauncherTestsModule >> trigonometry [
	<callback: slong ()>
	self startFFI.
	^(0.5 sin + 0.5 cos + 0.5 tan + 1.0 arcTan + 1.0 exp * 1000) truncated
]

{ #category : #services }
LauncherTestsModule >> testLibrary [
	| library |
	self startFFI.
	library := LauncherTestsLibrary new initialize.
	library address: Kernel host loaderHandle.
	^library
]

{ #category : #entries }
LauncherTestsModule >> second: first with: second [
	<callback: slong (slong, slong)>
	^second
]

{ #category : #entries }
LauncherTestsModule >> negated: anInteger [
	<callback: sint (sint)>
	^anInteger negated
]

{ #category : #entries }
LauncherTestsModule >> identity: aFloat [
	<callback: double (double)>
	^aFloat
]

{ #category : #entries }
LauncherTestsModule >> large [
	<callback: slong ()>
	^16r4000000000000000
]

{ #category : #services }
LauncherTestsModule >> startFFI [
	Kernel host startUp.
	^ExternalLibrary module
]

{ #category : #entries }
LauncherTestsModule >> bailsOutOfInvalidatedCode [
	| method old before |
	<callback: slong ()>
	self startFFI.
	method := self class >> #answerSeven.
	old := method optimizedCode.
	old canBeInvalidated ifFalse: [^1].
	before := self callAnswerSeven.
	method optimizedCode: (self class >> #answerEight) optimizedCode.
	old invalidate ifFalse: [^2].
	^before * 10 + self callAnswerSeven
]

{ #category : #private }
LauncherTestsModule >> answerEight [
	^(Array new: 8) size
]

{ #category : #private }
LauncherTestsModule >> answerSeven [
	^(Array new: 7) size
]

{ #category : #private }
LauncherTestsModule >> callAnswerSeven [
	^self answerSeven
]

{ #category : #entries }
LauncherTestsModule >> breaksAssumptions [
	| assumed code fallback global before |
	<callback: slong ()>
	self startFFI.
	assumed := self class >> #answerSeven.
	code := assumed optimizedCode.
	fallback := (self class >> #answerEight) optimizedCode.
	self bind: 1 as: #Assumed.
	global := namespace associationAt: #Assumed.
	(global assumedBy: assumed fallingBackTo: fallback) ifFalse: [^1].
	before := self callAnswerSeven.
	self bind: 1 as: #Assumed.
	assumed optimizedCode == code ifFalse: [^2].
	self bind: 2 as: #Assumed.
	(namespace associationAt: #Assumed) class == Association ifFalse: [^3].
	^before * 10 + self callAnswerSeven
]

{ #category : #entries }
LauncherTestsModule >> breaksImportedAssumptions [
	| assumed fallback global before |
	<callback: slong ()>
	self startFFI.
	assumed := self class >> #answerNine.
	fallback := (self class >> #answerTen) optimizedCode.
	self import: #Array from: #Kernel as: #AssumedImport.
	global := namespace associationAt: #AssumedImport.
	(global assumedBy: assumed fallingBackTo: fallback) ifFalse: [^1].
	before := self callAnswerNine.
	self import: #OrderedCollection from: #Kernel as: #AssumedImport.
	^before * 100 + self callAnswerNine
]

{ #category : #private }
LauncherTestsModule >> answerNine [
	^(Array new: 9) size
]

{ #category : #private }
LauncherTestsModule >> answerTen [
	^(Array new: 10) size
]

{ #category : #private }
LauncherTestsModule >> callAnswerNine [
	^self answerNine
]

{ #category : #entries }
LauncherTestsModule >> setsMarks [
	| marked unmarked |
	<callback: slong ()>
	self startFFI.
	Memory current startUp.
	marked := Array new: 1.
	unmarked := Array new: 1.
	^self mark: marked unmark: unmarked
]

{ #category : #private }
LauncherTestsModule >> mark: marked unmark: unmarked [
	marked _beSeen.
	unmarked _beUnseen.
	(marked _hasBeenSeen and: [unmarked _hasBeenSeen not]) ifFalse: [^1].
	marked _beUnseen.
	^marked _hasBeenSeen ifTrue: [2] ifFalse: [42]
]
