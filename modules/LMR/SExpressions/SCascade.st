Class {
	#name : #SCascade,
	#superclass : #SExpression,
	#instVars : [
		'receiver',
		'messages'
	],
	#category : 'Powerlang-Core-SExpressions',
	#package : 'Powerlang-Core',
	#tag : 'SExpressions'
}

{ #category : #unclassified }
SCascade class >> decodeUsing: aTreecodeDecoder [
	^aTreecodeDecoder decodeCascade
]

{ #category : #visiting }
SCascade >> acceptVisitor: visitor [
	^visitor visitCascade: self
]

{ #category : #testing }
SCascade >> isCascade [
	^true
]

{ #category : #accessing }
SCascade >> messages [
	^messages
]

{ #category : #accessing }
SCascade >> messages: aCollection [
	messages := aCollection
]

{ #category : #enumerating }
SCascade >> nodesDo: aBlock [
	aBlock value: self.
	receiver nodesDo: aBlock.
	messages do: [:message | message nodesDo: aBlock]
]

{ #category : #accessing }
SCascade >> receiver [
	^receiver
]

{ #category : #accessing }
SCascade >> receiver: anSExpression [
	receiver := anSExpression
]

{ #category : #testing }
SCascade >> storesInto: anAssociation [
	^(receiver storesInto: anAssociation)
		or: [messages anySatisfy: [:message | message storesInto: anAssociation]]
]
