"
    Copyright (c) 2026, Javier Pimás.
    See (MIT) license in root directory.
"

Class {
	#name : #OFrameMapperTest,
	#superclass : #TestCase,
	#category : #'LMR.Nativizer.OCompiler.Tests'
}

{ #category : #tests }
OFrameMapperTest >> testFindsSlotsOfMergedValues [
	| value copy store predecessor join merge mapper slot |
	value := OLoadConstant valued: 1.
	copy := OUnaryOperation receiver: value name: #copy.
	store := OTernaryOperation
		receiver: value
		left: 1
		right: copy
		name: #_basicAt:put:.
	predecessor := OBasicBlock new.
	join := OBasicBlock new.
	predecessor add: value; add: copy; add: store; endWithJumpTo: join.
	merge := join newParameter.
	merge addVariable: copy from: predecessor.
	mapper := OFrameMapper new
		store: store into: 3;
		yourself.
	slot := mapper spilledSlotOf: merge.
	self assert: slot equals: 3
]

{ #category : #tests }
OFrameMapperTest >> testMapsSlots [
	| record block object native store send load mapper kinds expected |
	record := OActivationContext new spills: 2; yourself.
	block := OBasicBlock new.
	object := OLoadConstant valued: 1.
	native := OLoadConstant valued: 2.
	native type: OType native.
	store := OTernaryOperation
		receiver: native
		left: 1
		right: native
		name: #_basicAt:put:.
	send := OMessageSend selector: #foo.
	load := OLoadConstant valued: 3.
	block add: store; add: send; add: load.
	mapper := OFrameMapper new
		activationRecord: record;
		store: store into: 3;
		load: load from: 3;
		save: {object. native} around: send;
		yourself.
	mapper mapFrom: block.
	kinds := send frameMap kinds asArray.
	expected := {
		FrameMap objectSlot.
		FrameMap objectSlot.
		FrameMap nativeSlot.
		FrameMap deadSlot.
		FrameMap objectSlot.
		FrameMap nativeSlot}.
	self assert: kinds equals: expected
]
