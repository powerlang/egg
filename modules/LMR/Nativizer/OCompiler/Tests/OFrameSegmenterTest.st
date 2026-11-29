"
    Copyright (c) 2026, Javier Pimás.
    See (MIT) license in root directory.
"

Class {
	#name : #OFrameSegmenterTest,
	#superclass : #TestCase,
	#category : #'LMR.Nativizer.OCompiler.Tests'
}

{ #category : #private }
OFrameSegmenterTest >> join: anInstruction with: anotherInstruction [
	| top left right bottom condition send leftStore rightStore stores segmenter |
	top := OBasicBlock new.
	left := OBasicBlock new.
	right := OBasicBlock new.
	bottom := OBasicBlock new.
	condition := OLoadConstant valued: true.
	send := OMessageSend selector: #foo.
	leftStore := self storeOf: anInstruction.
	rightStore := self storeOf: anotherInstruction.
	top add: condition; endWithJumpTrueTo: left skipping: right if: condition.
	left add: leftStore; endWithJumpTo: bottom.
	right add: rightStore; endWithJumpTo: bottom.
	bottom add: send.
	stores := IdentityDictionary new.
	stores at: leftStore put: 3; at: rightStore put: 3.
	segmenter := OFrameSegmenter new stores: stores.
	segmenter analyze: top.
	^segmenter kindOf: 3 at: send
]

{ #category : #private }
OFrameSegmenterTest >> native [
	| native |
	native := OLoadConstant valued: 1.
	native type: OType native.
	^native
]

{ #category : #private }
OFrameSegmenterTest >> storeOf: anInstruction [
	^OTernaryOperation
		receiver: anInstruction
		left: 1
		right: anInstruction
		name: #_basicAt:put:
]

{ #category : #tests }
OFrameSegmenterTest >> testConflictingKinds [
	| object native |
	object := OLoadConstant valued: 1.
	native := self native.
	self should: [self join: object with: native] raise: Error
]

{ #category : #tests }
OFrameSegmenterTest >> testJoinedKinds [
	| object other kind |
	object := OLoadConstant valued: 1.
	other := OLoadConstant valued: 2.
	kind := self join: object with: other.
	self assert: kind equals: FrameMap objectSlot
]

{ #category : #tests }
OFrameSegmenterTest >> testKindsAcrossBlocks [
	| first second native object nativeStore objectStore send stores segmenter |
	first := OBasicBlock new.
	second := OBasicBlock new.
	native := self native.
	object := OLoadConstant valued: 1.
	nativeStore := self storeOf: native.
	objectStore := self storeOf: object.
	send := OMessageSend selector: #foo.
	first add: nativeStore; add: objectStore; endWithJumpTo: second.
	second add: send.
	stores := IdentityDictionary new.
	stores at: nativeStore put: 3; at: objectStore put: 4.
	segmenter := OFrameSegmenter new stores: stores.
	segmenter analyze: first.
	self
		assert: (segmenter kindOf: 3 at: send) equals: FrameMap nativeSlot;
		assert: (segmenter kindOf: 4 at: send) equals: FrameMap objectSlot
]
