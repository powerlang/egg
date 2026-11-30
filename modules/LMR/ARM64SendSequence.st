"
    Copyright (c) 2026, Javier Pimás.
    See (MIT) license in root directory.
"

Class {
	#name : #ARM64SendSequence,
	#superclass : #SendSequence,
	#category : #LMR
}

{ #category : #testing }
ARM64SendSequence class >> handles: platformName [
	^platformName beginsWith: 'aarch64'
]

{ #category : #private }
ARM64SendSequence >> callA [
	"ldr x16, [x1]; blr x16"
	^#(16rF9400030 16rD63F0200)
]

{ #category : #decoding }
ARM64SendSequence >> literalIndexOfSendReturningTo: offset in: aByteArray [
	| start load index |
	start := offset - 12.
	start < 0 ifTrue: [^nil].
	(aByteArray uLongAtOffset: start + 4) = self callA first ifFalse: [^nil].
	(aByteArray uLongAtOffset: start + 8) = self callA last ifFalse: [^nil].
	load := aByteArray uLongAtOffset: start.
	index := ((load bitShift: -10) bitAnd: 4095) + 1.
	^load = (self loadA: index) ifTrue: [index]
]

{ #category : #private }
ARM64SendSequence >> loadA: index [
	"ldr x1, [x19, #(index - 1) * 8]"
	self ASSERT: (index between: 1 and: 4096).
	^16rF93FFE61 + (index * 1024)
]

{ #category : #encoding }
ARM64SendSequence >> sendThroughLiteral: index [
	^(ByteArray new: 12)
		uLongAtOffset: 0 put: (self loadA: index);
		uLongAtOffset: 4 put: self callA first;
		uLongAtOffset: 8 put: self callA last;
		yourself
]
