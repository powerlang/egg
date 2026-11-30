Class {
	#name : #SDynamicBinding,
	#superclass : #SBinding,
	#instVars : [
		'name',
		'cache'
	],
	#category : 'Powerlang-Core-SExpressions',
	#package : 'Powerlang-Core',
	#tag : 'SExpressions'
}

{ #category : #unclassified }
SDynamicBinding class >> decodeUsing: aTreecodeDecoder [
	^ aTreecodeDecoder decodeDynamicVar
]

{ #category : #accessing }
SDynamicBinding >> assign: value within: anEvaluationContext [
	^self
		assign: value
		within: anEvaluationContext
		ifUnbound: [anEvaluationContext storeBindSite: name]
]

{ #category : #accessing }
SDynamicBinding >> assign: value within: anEvaluationContext ifUnbound: aClosure [

	cache ifNil: [ self lookupWithin: anEvaluationContext ].
	cache ifNil: [ ^ aClosure value ].
	cache assign: value within: anEvaluationContext
]

{ #category : #testing }
SDynamicBinding >> isBindingOf: anAssociation [
	^name == anAssociation key
]

{ #category : #accessing }
SDynamicBinding >> isDynamic [
	^true
]

{ #category : #accessing }
SDynamicBinding >> lookupWithin: anEvaluationContext [
	cache := anEvaluationContext staticBindingFor: name
]

{ #category : #accessing }
SDynamicBinding >> name [ ^
	name
]

{ #category : #accessing }
SDynamicBinding >> name: aSymbol [
	name := aSymbol
]

{ #category : #accessing }
SDynamicBinding >> printOn: aStream [
	aStream
		nextPutAll: 'DinamicVarId. ';
		nextPutAll: name printString
]

{ #category : #accessing }
SDynamicBinding >> valueWithin: anEvaluationContext [
	^self valueWithin: anEvaluationContext ifUnbound: [anEvaluationContext loadBindSite: name]
]

{ #category : #accessing }
SDynamicBinding >> valueWithin: anEvaluationContext ifUnbound: aClosure [

	cache ifNil: [ self lookupWithin: anEvaluationContext ].
	cache ifNil: [ ^ aClosure value ].
	^ cache valueWithin: anEvaluationContext
]
