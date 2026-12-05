"
    Copyright (c) 2026, Javier Pimás.
    See (MIT) license in root directory.

    Describes the frame of an optimized method at one message send: for
    each slot of the frame, whether it is dead, holds an object or holds a
    native word, and which template JIT frames the frame stands for.

    The GC can run during any send, and then it walks the frames on the
    stack; backtraces read the same frames. A slot may hold an object,
    which the GC must scan and update when the object moves, a native word,
    which it must skip, or a dead value, which nobody should read. Only the
    compiler knows which is which, and the answer changes from one send to
    the next, so each send carries its own map in its SendSite. Optimized
    code may also have to continue in template JIT code (deopt), and only
    the compiler knows where the values of each template frame are at the
    send, so the same map tells that too.

    kinds is a ByteArray with one byte per slot, counted from the frame
    pointer down: first the fixed slots (self, native code and, if any,
    environment), then the spill slots, then the caller's self, if the
    method saves it, and last the registers saved around the send. Methods
    marked #savePreviousSelf, like the write barrier's holdRefererIfNeeded:,
    push the S register (the caller's self) on entry and restore it from
    there on return, instead of reloading it from the caller's frame. Each
    byte is deadSlot, objectSlot or nativeSlot, answered by the class.
    frames has one DeoptFrame per template frame to rebuild, innermost
    first, or is nil for a send the compiler made. OFrameMapper builds the
    maps when a method is optimized, OptimizingCodeEmitter stores each one
    in the SendSite it emits, and the GC frame walk
    (ProcessLMRStack>>slotsOf:above:do:) asks each map holdsObjectAt: for
    the slots it must scan, and backtraces (ProcessLMRStack>>tempsAt:mapped:)
    ask isObjectAt: for the slots they show, hiding dead and native ones as
    nil.
"

Class {
	#name : #FrameMap,
	#superclass : #Object,
	#instVars : [
		'kinds',
		'frames'
	],
	#category : #Kernel
}

{ #category : #accessing }
FrameMap class >> deadSlot [
	^0
]

{ #category : #'instance creation' }
FrameMap class >> kinds: aByteArray frames: anArray [
	^self new kinds: aByteArray frames: anArray
]

{ #category : #accessing }
FrameMap class >> nativeSlot [
	^2
]

{ #category : #accessing }
FrameMap class >> objectSlot [
	^1
]

{ #category : #accessing }
FrameMap >> frames [
	^frames
]

{ #category : #queries }
FrameMap >> holdsObjectAt: anInteger [
	"slots past the map hold the arguments of the send, always objects"
	^anInteger > kinds size or: [self isObjectAt: anInteger]
]

{ #category : #queries }
FrameMap >> isObjectAt: anInteger [
	^anInteger <= kinds size and: [(kinds at: anInteger) = self class objectSlot]
]

{ #category : #accessing }
FrameMap >> kinds [
	^kinds
]

{ #category : #accessing }
FrameMap >> kinds: aByteArray frames: anArray [
	kinds := aByteArray.
	frames := anArray
]
