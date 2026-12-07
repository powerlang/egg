Class {
	#name : #SScript,
	#superclass : #SExpression,
	#instVars : [
		'statements',
		'compiledCode'
	],
	#category : 'Powerlang-Core-SExpressions',
	#package : 'Powerlang-Core',
	#tag : 'SExpressions'
}

{ #category : #'instance creation' }
SScript class >> new [
	"return an initialized instance"

	^ self basicNew initialize.

]

{ #category : #printing }
SScript >> argumentCount [
	^compiledCode argumentCount
]

{ #category : #printing }
SScript >> compiledCode [
	^compiledCode
]

{ #category : #printing }
SScript >> compiledCode: anObject [
	compiledCode := anObject
]

{ #category : #private }
SScript >> hasSendId: aNode [
	(aNode isMessage or: [aNode isCascadeMessage]) ifTrue: [^true].
	^aNode isBlock and: [aNode isInlined not]
]

{ #category : #printing }
SScript >> initialize [
	statements := #()
]

{ #category : #enumerating }
SScript >> nodesDo: aBlock [
	aBlock value: self.
	statements do: [:statement | statement nodesDo: aBlock]
]

{ #category : #private }
SScript >> number: aNode in: ids from: anInteger [
	(self hasSendId: aNode) ifFalse: [^anInteger].
	ids at: aNode put: anInteger.
	^anInteger + (self numberOfIdsOf: aNode)
]

{ #category : #private }
SScript >> numberOfIdsOf: aNode [
	"an inlined loop also needs ids for the test and step sends of its fallbacks"
	^aNode isInlinedLoop ifTrue: [3] ifFalse: [1]
]

{ #category : #accessing }
SScript >> optimizedCode: anObject [
	^ self compiledCode optimizedCode: anObject
]

{ #category : #printing }
SScript >> printOn: aStream indent: anInteger [
	statements
		do: [:statement | statement printOn: aStream indent: anInteger + 1]
		separatedBy: [aStream nextPutAll: '.'; cr]
]

{ #category : #enumerating }
SScript >> sendIds [
	| ids next |
	ids := IdentityDictionary new.
	next := 1.
	self nodesDo: [:node | next := self number: node in: ids from: next].
	ids at: self put: next.
	^ids
]

{ #category : #printing }
SScript >> statements [
	^statements
]

{ #category : #printing }
SScript >> statements: aCollection [
	statements := aCollection
]

{ #category : #testing }
SScript >> storesInto: anAssociation [
	^statements anySatisfy: [:statement | statement storesInto: anAssociation]
]

{ #category : #printing }
SScript >> tempCount [
	^compiledCode tempCount
]
