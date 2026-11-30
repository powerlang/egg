"
    Copyright (c) 2026, Javier Pimás.
    See (MIT) license in root directory.

    The machine code written over the entry of invalidated native code,
    which makes its callers bail out to the code its method has now.

    When a method gets new code, for instance because an assumption its
    optimized code made broke, send sites that cached the old code still
    call it directly. Instead of finding and flushing them all, the old
    code's first bytes are overwritten with a jump to whatever code its
    method has now, so every cached call ends up there.

    The jump reads the method through the NativeCode the caller passes in
    M (compiledCode slot), then the method's optimizedCode, and jumps to
    its first word. Each platform subclass encodes it in bytes; Current is
    chosen in initializeFor:, run when LMR loads. NativeCode>>invalidate
    writes the bytes, and canBeInvalidated refuses code shorter than them.
"

Class {
	#name : #BailOutJump,
	#superclass : #Object,
	#classVars : [
		'Current'
	],
	#category : #LMR
}

{ #category : #accessing }
BailOutJump class >> current [
	^Current
]

{ #category : #initialization }
BailOutJump class >> initializeFor: platformName [
	Current := nil.
	{ARM64BailOutJump. AMD64BailOutJump} do: [:class |
		(class handles: platformName) ifTrue: [Current := class new]]
]

{ #category : #encoding }
BailOutJump >> bytes [
	"machine code that, entered with M holding a NativeCode, jumps to the code its method has now"
	self subclassResponsibility
]

{ #category : #private }
BailOutJump >> compiledCodeOffset [
	^(NativeCode indexOfSlot: 'compiledCode') - 1 * WordSize
]

{ #category : #private }
BailOutJump >> optimizedCodeOffset [
	^(CompiledMethod indexOfSlot: 'optimizedCode') - 1 * WordSize
]
