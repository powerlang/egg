"
    Copyright (c) 2026, Javier Pimás.
    See (MIT) license in root directory.
"

Class {
	#name : #OAddressRematerializerTest,
	#superclass : #TestCase,
	#category : #'LMR.Nativizer.OCompiler.Tests'
}

{ #category : #private }
OAddressRematerializerTest >> nativeOf: anInstruction [
	| native |
	native := OUnaryOperation receiver: anInstruction name: #_asNative.
	native type: OType native.
	^native
]

{ #category : #tests }
OAddressRematerializerTest >> testIntegerKeptAfterSend [
	| block integer native send use |
	block := OBasicBlock new.
	integer := OLoadConstant valued: 3.
	integer type: OType smallInteger.
	native := self nativeOf: integer.
	send := OMessageSend selector: #foo.
	use := OUnaryOperation receiver: native name: #copyResult.
	block
		add: integer;
		add: native;
		add: send;
		add: use.
	OAddressRematerializer new rematerializeFrom: block.
	self
		assert: use receiver == native;
		assert: send next == use
]

{ #category : #tests }
OAddressRematerializerTest >> testJoinedAfterSend [
	| top left right bottom object native condition send use parameter copy joined kept |
	top := OBasicBlock new.
	left := OBasicBlock new.
	right := OBasicBlock new.
	bottom := OBasicBlock new.
	object := OLoadConstant valued: nil.
	native := self nativeOf: object.
	condition := OLoadConstant valued: true.
	send := OMessageSend selector: #foo.
	use := OUnaryOperation receiver: native name: #copyResult.
	top
		add: object;
		add: native;
		add: condition;
		endWithJumpTrueTo: left skipping: right if: condition.
	left add: send; endWithJumpTo: bottom.
	right endWithJumpTo: bottom.
	bottom add: use.
	OAddressRematerializer new rematerializeFrom: top.
	parameter := use receiver.
	copy := send next.
	joined := parameter atOperand: left.
	kept := parameter atOperand: right.
	self
		assert: parameter isBlockParameter;
		deny: parameter type representation isObject;
		assert: copy receiver == object;
		assert: joined == copy;
		assert: kept == native
]

{ #category : #tests }
OAddressRematerializerTest >> testLoopedAfterSend [
	| top loop exit object native condition send use parameter copy entry back |
	top := OBasicBlock new.
	loop := OBasicBlock new.
	exit := OBasicBlock new.
	object := OLoadConstant valued: nil.
	native := self nativeOf: object.
	condition := OLoadConstant valued: true.
	send := OMessageSend selector: #foo.
	use := OUnaryOperation receiver: native name: #copyResult.
	top add: object; add: native; endWithJumpTo: loop.
	loop
		add: use;
		add: send;
		add: condition;
		endWithJumpTrueTo: loop skipping: exit if: condition.
	OAddressRematerializer new rematerializeFrom: top.
	parameter := use receiver.
	copy := send next.
	entry := parameter atOperand: top.
	back := parameter atOperand: loop.
	self
		assert: parameter isBlockParameter;
		assert: entry == native;
		assert: back == copy;
		assert: copy receiver == object
]

{ #category : #tests }
OAddressRematerializerTest >> testRecomputedAfterSend [
	| block object native send use copy |
	block := OBasicBlock new.
	object := OLoadConstant valued: nil.
	native := self nativeOf: object.
	send := OMessageSend selector: #foo.
	use := OUnaryOperation receiver: native name: #copyResult.
	block
		add: object;
		add: native;
		add: send;
		add: use.
	OAddressRematerializer new rematerializeFrom: block.
	copy := use receiver.
	self
		assert: send next == copy;
		assert: copy name == #_asNative;
		assert: copy receiver == object;
		deny: copy type representation isObject;
		deny: native isUsed
]

{ #category : #tests }
OAddressRematerializerTest >> testUnusedAfterSend [
	| block object native send use |
	block := OBasicBlock new.
	object := OLoadConstant valued: nil.
	native := self nativeOf: object.
	send := OMessageSend selector: #foo.
	use := OUnaryOperation receiver: native name: #copyResult.
	block
		add: object;
		add: native;
		add: use;
		add: send.
	OAddressRematerializer new rematerializeFrom: block.
	self
		assert: use receiver == native;
		deny: send next isUnaryOperation
]
