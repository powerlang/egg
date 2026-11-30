Class {
	#name : #SReturn,
	#superclass : #SExpression,
	#instVars : [
		'local',
		'expression'
	],
	#category : 'Powerlang-Core-SExpressions',
	#package : 'Powerlang-Core',
	#tag : 'SExpressions'
}

{ #category : #unclassified }
SReturn class >> decodeUsing: aTreecodeDecoder [
	^aTreecodeDecoder decodeReturn
]

{ #category : #visiting }
SReturn >> acceptVisitor: visitor [
	^visitor visitReturn: self
]

{ #category : #visiting }
SReturn >> expression [
	^expression
]

{ #category : #visiting }
SReturn >> expression: anSExpression [
	expression := anSExpression
]

{ #category : #visiting }
SReturn >> isReturn [
	^true
]

{ #category : #visiting }
SReturn >> local [
	^local
]

{ #category : #visiting }
SReturn >> local: aBoolean [
	local := aBoolean
]

{ #category : #enumerating }
SReturn >> nodesDo: aBlock [
	aBlock value: self.
	expression nodesDo: aBlock
]

{ #category : #visiting }
SReturn >> printOn: aStream indent: anInteger [
	aStream tab: anInteger; nextPutAll: '{ReturnId.'; cr.
	expression printOn: aStream indent: anInteger + 1.
	aStream nextPutAll: '}'
]

{ #category : #testing }
SReturn >> storesInto: anAssociation [
	^expression storesInto: anAssociation
]
