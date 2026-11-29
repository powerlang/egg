"
    Copyright (c) 2026, Javier Pimás.
    See (MIT) license in root directory.
"

Class {
	#name : #OSendSequenceTest,
	#superclass : #TestCase,
	#category : #'LMR.Nativizer.OCompiler.Tests'
}

{ #category : #private }
OSendSequenceTest >> assertSendsThrough: aSendSequence on: aNativizationPlatform [
	| bytes code assembler literal |
	bytes := aSendSequence sendThroughLiteral: 7.
	code := #[0 0 0 0] , bytes.
	self
		assert: (aSendSequence literalIndexOfSendReturningTo: code size in: code) equals: 7;
		assert: (aSendSequence literalIndexOfSendReturningTo: code size - 1 in: code) isNil.
	assembler := aNativizationPlatform newAssembler.
	assembler sendThrough: SendSite new.
	literal := NativeCode instSize + 1.
	self assert: assembler nativeCode code equals: (aSendSequence sendThroughLiteral: literal)
]

{ #category : #tests }
OSendSequenceTest >> testAMD64 [
	self assertSendsThrough: AMD64SendSequence new on: NativizationPlatform x86_64_linux_gnu
]

{ #category : #tests }
OSendSequenceTest >> testARM64 [
	self assertSendsThrough: ARM64SendSequence new on: NativizationPlatform aarch64_darwin
]
