"
    Copyright (c) 2026, Javier Pimás.
    See (MIT) license in root directory.

    The bail-out jump for arm64 native code.

    BailOutJump says what the jump does; this class encodes it for one
    architecture, chosen by handles: from the host platform name.

    bytes answers the machine code: four instructions; x19 is M, x16 is the scratch register the AAPCS64 reserves for jumps like this one.
"

Class {
	#name : #ARM64BailOutJump,
	#superclass : #BailOutJump,
	#category : #LMR
}

{ #category : #testing }
ARM64BailOutJump class >> handles: platformName [
	^platformName beginsWith: 'aarch64'
]

{ #category : #encoding }
ARM64BailOutJump >> bytes [
	"ldr x19, [x19, #compiledCode]; ldr x19, [x19, #optimizedCode]; ldr x16, [x19]; br x16"
	| code method entry |
	code := self load: 19 at: self compiledCodeOffset into: 19.
	method := self load: 19 at: self optimizedCodeOffset into: 19.
	entry := self load: 19 at: 0 into: 16.
	^(ByteArray new: 16)
		uLongAtOffset: 0 put: code;
		uLongAtOffset: 4 put: method;
		uLongAtOffset: 8 put: entry;
		uLongAtOffset: 12 put: 16rD61F0200;
		yourself
]

{ #category : #private }
ARM64BailOutJump >> load: base at: offset into: target [
	^16rF9400000 + (offset // 8 bitShift: 10) + (base bitShift: 5) + target
]
