"
    Copyright (c) 2026, Javier Pimás.
    See (MIT) license in root directory.
"

Class {
	#name : #AMD64SendSequence,
	#superclass : #SendSequence,
	#category : #LMR
}

{ #category : #testing }
AMD64SendSequence class >> handles: platformName [
	^platformName beginsWith: 'x86_64'
]

{ #category : #private }
AMD64SendSequence >> callA [
	"call [rdx]"
	^#[16rFF 16r12]
]

{ #category : #decoding }
AMD64SendSequence >> literalIndexOfSendReturningTo: offset in: aByteArray [
	| start |
	start := offset - 9.
	start < 0 ifTrue: [^nil].
	1 to: 3 do: [:i | (aByteArray at: start + i) = (self loadA at: i) ifFalse: [^nil]].
	1 to: 2 do: [:i | (aByteArray at: start + 7 + i) = (self callA at: i) ifFalse: [^nil]].
	^(aByteArray longAtOffset: start + 3) // 8 + 1
]

{ #category : #private }
AMD64SendSequence >> loadA [
	"mov rdx, [rbx + disp32]"
	^#[16r48 16r8B 16r93]
]

{ #category : #encoding }
AMD64SendSequence >> sendThroughLiteral: index [
	^(ByteArray new: 9)
		replaceFrom: 1 to: 3 with: self loadA;
		longAtOffset: 3 put: index - 1 * 8;
		replaceFrom: 8 to: 9 with: self callA;
		yourself
]
