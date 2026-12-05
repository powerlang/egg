"
    Copyright (c) 2026, Javier Pimás.
    See (MIT) license in root directory.
"

Class {
	#name : #OSpillLivenessTest,
	#superclass : #TestCase,
	#category : #'LMR.Nativizer.OCompiler.Tests'
}

{ #category : #tests }
OSpillLivenessTest >> testLiveAcrossBlocks [
	| first second before store early load late loads stores liveness |
	first := OBasicBlock new.
	second := OBasicBlock new.
	before := OMessageSend selector: #before.
	store := OLoadConstant valued: 1.
	early := OMessageSend selector: #early.
	load := OLoadConstant valued: 2.
	late := OMessageSend selector: #late.
	first add: before; add: store; add: early; endWithJumpTo: second.
	second add: load; add: late.
	loads := IdentityDictionary new.
	loads at: load put: #(3).
	stores := IdentityDictionary new.
	stores at: store put: 3.
	liveness := OSpillLiveness new loads: loads stores: stores.
	liveness analyze: first.
	self
		deny: (liveness isLive: 3 at: before);
		assert: (liveness isLive: 3 at: early);
		deny: (liveness isLive: 3 at: late)
]
