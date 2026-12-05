"
    Copyright (c) 2020 Aucerna.
    See (MIT) license in root directory.
"

Class {
	#name : #OptimizingBlockInliner,
	#superclass : #Object,
	#instVars : [
		'firstBlock'
	],
	#category : #OCompiler
}

{ #category : #private }
OptimizingBlockInliner >> bind: value to: closure [
	self bind: value to: closure in: closure firstBlock
]

{ #category : #private }
OptimizingBlockInliner >> bind: value to: closure in: aBasicBlock [
	closure arguments do: [:binding | | write |
		write := OWriteVariable binding: binding valued: value.
		aBasicBlock afterInsert: write]
]

{ #category : #private }
OptimizingBlockInliner >> buildLoopDeoptMapOf: aMessageSend at: anInteger from: message in: maps [
	| map |
	(self hasLoopResumePoints: message) ifFalse: [^self].
	map := message deoptMap copyAt: anInteger.
	aMessageSend sendId: anInteger; deoptMap: map.
	maps add: map
]

{ #category : #private }
OptimizingBlockInliner >> closuresOf: message [
	| selector |
	selector := message selector.
	(#(to:do: to:by:do:) includes: selector) ifTrue: [^{message arguments last}].
	(#(whileTrue: whileFalse: whileTrue whileFalse repeat) includes: selector)
		ifTrue: [^message arguments copyWith: message receiver].
	^message arguments
]

{ #category : #unclassified }
OptimizingBlockInliner >> doInline [
	self inlineInnerBlocksOf: firstBlock
]

{ #category : #private }
OptimizingBlockInliner >> familyOf: selector [
	| keywords |
	keywords := selector keywords asSet.
	(keywords size = 1 and: [#('and:' 'or:') includes: keywords anyone])
		ifTrue: [^keywords anyone asSymbol].
	^selector
]

{ #category : #private }
OptimizingBlockInliner >> hasLoopResumePoints: message [
	^#(#to:do: #timesRepeat:) includes: message selector
]

{ #category : #unclassified }
OptimizingBlockInliner >> inline: aMessageSend in: block [
	^self performInlinerFor: aMessageSend in: block
]

{ #category : #unclassified }
OptimizingBlockInliner >> inline: message in: block if: condition then: positive else: negative [
	| firstTrue firstFalse lastTrue lastFalse join |
	firstTrue := positive firstBlock.
	firstFalse := negative firstBlock.
	self inlineInnerBlocksOf: firstTrue and: firstFalse.
	lastTrue := firstTrue lastBlock.
	lastFalse := firstFalse lastBlock.
	join := block splitAfter: message.
	block endWithJumpFalseTo: firstFalse skipping: firstTrue if: condition.
	lastTrue endWithJumpTo: join.
	lastFalse endWithJumpTo: join.
	join insertParameterOf: lastTrue and: lastFalse replacing: message.
	^join
]

{ #category : #unclassified }
OptimizingBlockInliner >> inlineAnd: message in: block [
	^self inlineChain: message in: block exitingWith: OJumpFalse
]

{ #category : #unclassified }
OptimizingBlockInliner >> inlineAndNot: message in: block [
	self negate: message arguments first.
	^self inlineAnd: message in: block
]

{ #category : #unclassified }
OptimizingBlockInliner >> inlineChain: message in: block exitingWith: jumpType [
	| join current condition values parameter |
	join := block splitAfter: message.
	current := block.
	condition := message receiver.
	values := OrderedCollection new.
	message arguments do: [:closure | | first |
		first := closure firstBlock.
		self inlineInnerBlocksOf: first.
		current
			endWith: jumpType
			to: join
			skipping: first
			if: condition.
		values add: condition.
		current := first lastBlock.
		condition := current lastValue].
	current endWithJumpTo: join.
	values add: condition.
	parameter := join newParameterWith: values.
	message replaceAllUsesWith: parameter; dissolve.
	^join
]

{ #category : #unclassified }
OptimizingBlockInliner >> inlineIfFalse: message in: block [
	| closure firstSkipped lastSkipped join |
	closure := message arguments first.
	firstSkipped := closure firstBlock.
	self inlineInnerBlocksOf: firstSkipped.
	lastSkipped := firstSkipped lastBlock.
	join := block splitAfter: message.
	block endWithJumpTrueTo: join skipping: firstSkipped if: message receiver.
	lastSkipped endWithJumpTo: join.
	self insertParameterAt: join of: lastSkipped orNilFrom: block replacing: message.
	^join
]

{ #category : #unclassified }
OptimizingBlockInliner >> inlineIfFalseifTrue: message in: block [
	^self
		inline: message
		in: block
		if: message receiver
		then: message arguments second
		else: message arguments first
]

{ #category : #unclassified }
OptimizingBlockInliner >> inlineIfNil: message in: block [
	^self inlineNilCheck: message in: block skippingWith: OJumpFalse
]

{ #category : #unclassified }
OptimizingBlockInliner >> inlineIfNilifNotNil: message in: block [
	| receiver compare |
	receiver := message receiver.
	compare := self nilCheckOf: receiver before: message.
	self bind: receiver to: message arguments second.
	^self
		inline: message
		in: block
		if: compare
		then: message arguments first
		else: message arguments second
]

{ #category : #unclassified }
OptimizingBlockInliner >> inlineIfNotNil: message in: block [
	^self inlineNilCheck: message in: block skippingWith: OJumpTrue
]

{ #category : #unclassified }
OptimizingBlockInliner >> inlineIfNotNilifNil: message in: block [
	| receiver compare |
	receiver := message receiver.
	compare := self nilCheckOf: receiver before: message.
	self bind: receiver to: message arguments first.
	^self
		inline: message
		in: block
		if: compare
		then: message arguments second
		else: message arguments first
]

{ #category : #unclassified }
OptimizingBlockInliner >> inlineIfTrue: message in: block [
	| closure firstSkipped lastSkipped join |
	closure := message arguments first.
	firstSkipped := closure firstBlock.
	self inlineInnerBlocksOf: firstSkipped.
	lastSkipped := firstSkipped lastBlock.
	join := block splitAfter: message.
	block endWithJumpFalseTo: join skipping: firstSkipped if: message receiver.
	lastSkipped endWithJumpTo: join.
	self insertParameterAt: join of: lastSkipped orNilFrom: block replacing: message.
	^join
]

{ #category : #unclassified }
OptimizingBlockInliner >> inlineIfTrueifFalse: message in: block [
	^self
		inline: message
		in: block
		if: message receiver
		then: message arguments first
		else: message arguments second
]

{ #category : #unclassified }
OptimizingBlockInliner >> inlineInnerBlocksOf: basicBlock [
	| message rest |
	message := basicBlock
		detect: [:inst | self shouldInline: inst]
		ifNone: [^self].
	rest := self inline: message in: basicBlock.
	self inlineInnerBlocksOf: rest
]

{ #category : #unclassified }
OptimizingBlockInliner >> inlineInnerBlocksOf: basicBlock1 and: basicBlock2 [
	self inlineInnerBlocksOf: basicBlock1; inlineInnerBlocksOf: basicBlock2
]

{ #category : #unclassified }
OptimizingBlockInliner >> inlineInnerBlocksOf: basicBlock1 and: basicBlock2 and: basicBlock3 [
	self
		inlineInnerBlocksOf: basicBlock1;
		inlineInnerBlocksOf: basicBlock2;
		inlineInnerBlocksOf: basicBlock3
]

{ #category : #unclassified }
OptimizingBlockInliner >> inlineLoop: message in: block from: start to: limit by: step [
	| closure body last maps exit header counter test increment next |
	closure := message arguments last.
	body := closure firstBlock.
	self inlineInnerBlocksOf: body.
	last := body lastBlock.
	maps := self mapsIn: body.
	exit := block splitAfter: message.
	header := OBasicBlock new.
	block endWithJumpTo: header.
	last endWithJumpTo: header.
	counter := header newParameter.
	self bind: counter to: closure in: header.
	test := step > 0
		ifTrue: [self send: #<= to: counter with: limit]
		ifFalse: [self send: #<= to: limit with: counter].
	header add: test.
	header endWithJumpFalseTo: exit skipping: body if: test.
	increment := OLoadConstant valued: step.
	next := self send: #+ to: counter with: increment.
	last lastInstruction beforeInsert: increment; beforeInsert: next.
	self
		buildLoopDeoptMapOf: test at: message sendId + 1 from: message in: maps;
		buildLoopDeoptMapOf: next at: message sendId + 2 from: message in: maps.
	(self pushesLoopCounterOf: message) ifTrue: [self stackLoopCounter: counter of: message in: maps].
	counter addVariable: start from: block; addVariable: next from: last.
	message replaceAllUsesWith: message receiver; dissolve.
	^exit
]

{ #category : #unclassified }
OptimizingBlockInliner >> inlineNilCheck: message in: block skippingWith: jumpType [
	| receiver closure firstSkipped lastSkipped compare join |
	receiver := message receiver.
	closure := message arguments first.
	firstSkipped := closure firstBlock.
	self bind: receiver to: closure; inlineInnerBlocksOf: firstSkipped.
	lastSkipped := firstSkipped lastBlock.
	compare := self nilCheckOf: receiver before: message.
	join := block splitAfter: message.
	block
		endWith: jumpType
		to: join
		skipping: firstSkipped
		if: compare.
	lastSkipped endWithJumpTo: join.
	join
		insertParameterOf: receiver
		at: block
		and: lastSkipped
		replacing: message.
	^join
]

{ #category : #unclassified }
OptimizingBlockInliner >> inlineOr: message in: block [
	^self inlineChain: message in: block exitingWith: OJumpTrue
]

{ #category : #unclassified }
OptimizingBlockInliner >> inlineOrNot: message in: block [
	self negate: message arguments first.
	^self inlineOr: message in: block
]

{ #category : #unclassified }
OptimizingBlockInliner >> inlineRepeat: message in: block [
	| constant |
	constant := OLoadConstant valued: true.
	message receiver lastBlock add: constant.
	^self inlineWhile: message in: block exitingWith: OJumpFalse
]

{ #category : #unclassified }
OptimizingBlockInliner >> inliners [
	^#(ifTrue: ifFalse: ifTrue:ifFalse: ifFalse:ifTrue: and: or: andNot: orNot: to:do: to:by:do: timesRepeat: whileTrue: whileFalse: whileTrue whileFalse repeat ifNil: ifNotNil: ifNil:ifNotNil: ifNotNil:ifNil:)
]

{ #category : #unclassified }
OptimizingBlockInliner >> inlineTimesRepeat: message in: block [
	| one |
	one := OLoadConstant valued: 1.
	message beforeInsert: one.
	^self
		inlineLoop: message
		in: block
		from: message receiver
		to: one
		by: -1
]

{ #category : #unclassified }
OptimizingBlockInliner >> inlineTobydo: message in: block [
	| step |
	step := message arguments second value.
	^self
		inlineLoop: message
		in: block
		from: message receiver
		to: message arguments first
		by: step
]

{ #category : #unclassified }
OptimizingBlockInliner >> inlineTodo: message in: block [
	^self
		inlineLoop: message
		in: block
		from: message receiver
		to: message arguments first
		by: 1
]

{ #category : #unclassified }
OptimizingBlockInliner >> inlineWhile: message in: block exitingWith: jumpType [
	| antecedent consequent firstAntecedent firstConsequent lastAntecedent lastConsequent join constant |
	antecedent := message receiver.
	consequent := message arguments
		at: 1
		ifAbsent: [OBlockClosure containing: OBasicBlock new].
	firstAntecedent := antecedent firstBlock.
	firstConsequent := consequent firstBlock.
	self inlineInnerBlocksOf: firstAntecedent and: firstConsequent.
	lastAntecedent := firstAntecedent lastBlock.
	lastConsequent := firstConsequent lastBlock.
	join := block splitAfter: message.
	block endWithJumpTo: firstAntecedent.
	lastAntecedent
		endWith: jumpType
		to: join
		skipping: firstConsequent
		if: lastAntecedent lastValue.
	lastConsequent endWithJumpTo: firstAntecedent.
	constant := OLoadConstant valued: nil.
	message isUsed
		ifTrue: [message dissolveReplacingWith: constant]
		ifFalse: [message dissolve].
	^join
]

{ #category : #unclassified }
OptimizingBlockInliner >> inlineWhileFalse: message in: block [
	^self inlineWhile: message in: block exitingWith: OJumpTrue
]

{ #category : #unclassified }
OptimizingBlockInliner >> inlineWhileTrue: message in: block [
	^self inlineWhile: message in: block exitingWith: OJumpFalse
]

{ #category : #unclassified }
OptimizingBlockInliner >> insertParameterAt: join of: lastSkipped orNilFrom: block replacing: message [
	| constant |
	constant := OLoadConstant valued: nil.
	block lastInstruction beforeInsert: constant.
	join insertParameterOf: constant at: block and: lastSkipped replacing: message
]

{ #category : #private }
OptimizingBlockInliner >> mapsIn: body [
	| instructions sends |
	instructions := OrderedCollection new.
	body instructionsWithSuccessorsDo: [:inst | instructions add: inst].
	sends := instructions select: [:inst | inst isMessageSend and: [inst deoptMap notNil]].
	^sends collect: [:send | send deoptMap]
]

{ #category : #private }
OptimizingBlockInliner >> negate: closure [
	| value not |
	value := closure lastValue.
	not := OMessageSend receiver: value selector: #not arguments: #().
	closure lastBlock add: not
]

{ #category : #private }
OptimizingBlockInliner >> nilCheckOf: receiver before: message [
	| constant compare |
	constant := OLoadConstant valued: nil.
	compare := self send: #== to: receiver with: constant.
	message beforeInsert: constant; beforeInsert: compare.
	^compare
]

{ #category : #unclassified }
OptimizingBlockInliner >> on: block [
	firstBlock := block
]

{ #category : #private }
OptimizingBlockInliner >> performInlinerFor: messageSend in: block [
	| family selector inliner |
	family := self familyOf: messageSend selector.
	selector := family asString copyWithout: $:.
	inliner := #inline , selector capitalized , ':in:'.
	^self perform: inliner asSymbol with: messageSend with: block
]

{ #category : #private }
OptimizingBlockInliner >> pushesLoopCounterOf: message [
	^message selector == #timesRepeat:
]

{ #category : #private }
OptimizingBlockInliner >> send: selector to: receiver with: argument [
	^OMessageSend receiver: receiver selector: selector arguments: {argument}
]

{ #category : #unclassified }
OptimizingBlockInliner >> shouldInline: anInstruction [
	| family |
	anInstruction isMessageSend ifFalse: [^false].
	family := self familyOf: anInstruction selector.
	^anInstruction isSuper not
		and: [(self inliners includes: family)
			and: [(self closuresOf: anInstruction) conform: [:closure | closure isBlockClosure]]]
]

{ #category : #private }
OptimizingBlockInliner >> stackLoopCounter: counter of: message in: maps [
	| frame index |
	frame := message deoptMap frame.
	index := frame localCount + frame stack size.
	maps do: [:map | map replaceOperand: map frame -> index with: counter]
]
