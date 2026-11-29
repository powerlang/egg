Class {
	#name : #LookupLinker,
	#superclass : #MessageLinker,
	#instVars : [
		'lookup',
		'lookupSuper'
	],
	#category : #Nativization
}

{ #category : #nativizing }
LookupLinker >> emitSend: aSymbol using: anAssembler [
	| send |
	send := SendSite new lookup: aSymbol using: lookup.
	anAssembler
		sendThrough: send;
		discardArguments: aSymbol arity.
	^send
]

{ #category : #nativizing }
LookupLinker >> emitSendSuper: aSymbol from: aClass using: anAssembler [
	| send behavior |
	send := SendSite new lookup: aSymbol using: lookupSuper; beSuperSend.
	behavior := aClass superclass instanceBehavior.
	anAssembler
		loadTwithLiteral: behavior;
		sendThrough: send;
		discardArguments: aSymbol arity.
	^send
]

{ #category : #accessing }
LookupLinker >> initializeFrom: anLMRModule [
	lookup := anLMRModule lookupStub.
	lookupSuper := anLMRModule lookupSuperStub.

]

{ #category : #accessing }
LookupLinker >> lookup: aByteArray [
	lookup := aByteArray
]

{ #category : #accessing }
LookupLinker >> lookupSuper: aByteArray [
	lookupSuper := aByteArray
]
