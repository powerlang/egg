"
    Copyright (c) 2026, Javier Pimás.
    See (MIT) license in root directory.

    The bail-out jump for x86-64 native code.

    BailOutJump says what the jump does; this class encodes it for one
    architecture, chosen by handles: from the host platform name.

    bytes answers the machine code: three instructions with 8-bit displacements, so the offsets of compiledCode and optimizedCode must stay below 128.
"

Class {
	#name : #AMD64BailOutJump,
	#superclass : #BailOutJump,
	#category : #LMR
}

{ #category : #testing }
AMD64BailOutJump class >> handles: platformName [
	^platformName beginsWith: 'x86_64'
]

{ #category : #encoding }
AMD64BailOutJump >> bytes [
	"mov rbx, [rbx + compiledCode]; mov rbx, [rbx + optimizedCode]; jmp [rbx]"
	^#[16r48 16r8B 16r5B 0 16r48 16r8B 16r5B 0 16rFF 16r23] copy
		at: 4 put: self compiledCodeOffset;
		at: 8 put: self optimizedCodeOffset;
		yourself
]
