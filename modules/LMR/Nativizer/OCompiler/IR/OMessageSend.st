"
    Copyright (c) 2020 Aucerna.
    See (MIT) license in root directory.
"

Class {
	#name : #OMessageSend,
	#superclass : #OInstruction,
	#instVars : [
		'receiver',
		'selector',
		'arguments',
		'classBinding',
		'frameMap',
		'sendId',
		'frameState'
	],
	#category : #IR
}

{ #category : #unclassified }
OMessageSend class >> receiver: receiver selector: selector arguments: arguments [
	^self new
		receiver: receiver;
		selector: selector;
		arguments: arguments;
		addUses;
		yourself
]

{ #category : #unclassified }
OMessageSend class >> selector: selector [
	^self new selector: selector
]

{ #category : #private }
OMessageSend >> addUses [
	receiver addUse: self at: #receiver.
	arguments withIndexDo: [:argument :index |
		argument isInstruction ifTrue: [argument addUse: self at: index]]
]

{ #category : #unclassified }
OMessageSend >> arguments [
	^arguments
]

{ #category : #unclassified }
OMessageSend >> arguments: operands [
	arguments := operands
]

{ #category : #unclassified }
OMessageSend >> atOperand: named [
	^named == #receiver ifTrue: [receiver] ifFalse: [arguments at: named]
]

{ #category : #unclassified }
OMessageSend >> atOperand: name put: instruction [
	name = #receiver
		ifTrue: [receiver := instruction]
		ifFalse: [arguments at: name put: instruction]
]

{ #category : #unclassified }
OMessageSend >> basicAcceptVisitor: aVisitor [
	^aVisitor visitMessageSend: self
]

{ #category : #unclassified }
OMessageSend >> basicPrintString [
	^String streamContents: [:s |
		s nextPutAll: '[send #'; nextPutAll: selector;
			nextPutAll: ' to '; nextPutAll: receiver primitivePrintString.
		arguments notEmpty ifTrue: [
			s nextPutAll: ' with: '.
			arguments
				do: [:arg | s nextPutAll: arg primitivePrintString]
				separatedBy: [s nextPutAll: ', ']].
		s nextPut: $]]
]

{ #category : #unclassified }
OMessageSend >> beSuperFrom: aClass [
	classBinding := aClass
]

{ #category : #unclassified }
OMessageSend >> classBinding [
	^classBinding
]

{ #category : #unclassified }
OMessageSend >> dissolve [
	self dropFrameState.
	super dissolve
]

{ #category : #unclassified }
OMessageSend >> dissolveReplacingWith: anInstruction [
	self dropFrameState.
	super dissolveReplacingWith: anInstruction
]

{ #category : #accessing }
OMessageSend >> dropFrameState [
	frameState removeUses.
	frameState := OFrameState new
]

{ #category : #accessing }
OMessageSend >> frameMap [
	^frameMap
]

{ #category : #accessing }
OMessageSend >> frameMap: aFrameMap [
	frameMap := aFrameMap
]

{ #category : #accessing }
OMessageSend >> frameState [
	^frameState
]

{ #category : #accessing }
OMessageSend >> frameState: aFrameState [
	frameState := aFrameState.
	aFrameState send: self
]

{ #category : #initialization }
OMessageSend >> initialize [
	super initialize.
	frameState := OFrameState new
]

{ #category : #unclassified }
OMessageSend >> isMessageSend [
	^true
]

{ #category : #unclassified }
OMessageSend >> isSuper [
	^classBinding notNil
]

{ #category : #unclassified }
OMessageSend >> operandsDo: aBlock [
	aBlock value: receiver.
	arguments do: aBlock
]

{ #category : #unclassified }
OMessageSend >> primitivePrintString [
	^'{#' , selector , '}'
]

{ #category : #unclassified }
OMessageSend >> printStringUsing: names [
	^String streamContents: [:s |
		s nextPutAll: 'send #'; nextPutAll: selector;
			nextPutAll: ' to '; nextPutAll: (names at: receiver ifAbsent: ['missing']).
		arguments notEmpty ifTrue: [
			s nextPutAll: ' with: '.
			arguments
				do: [:arg | s nextPutAll: (names at: arg ifAbsent: ['missing'])]
				separatedBy: [s nextPutAll: ', ']]]
]

{ #category : #unclassified }
OMessageSend >> receiver [
	^receiver
]

{ #category : #unclassified }
OMessageSend >> receiver: operand [
	receiver := operand
]

{ #category : #unclassified }
OMessageSend >> selector [
	^selector
]

{ #category : #unclassified }
OMessageSend >> selector: aSymbol [
	selector := aSymbol
]

{ #category : #accessing }
OMessageSend >> sendId [
	^sendId
]

{ #category : #accessing }
OMessageSend >> sendId: number [
	sendId := number
]

{ #category : #unclassified }
OMessageSend >> usesResultOf: anInstruction [
	^receiver == anInstruction
		or: [(arguments anySatisfy: [:argument | argument == anInstruction])
		or: [frameState usesResultOf: anInstruction]]
]
