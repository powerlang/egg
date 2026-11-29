"
    Copyright (c) 2026, Javier Pimás.
    See (MIT) license in root directory.
"

Class {
	#name : #OKnownClasses,
	#superclass : #OClassSet,
	#instVars : [
		'classes'
	],
	#category : #IR
}

{ #category : #comparing }
OKnownClasses >> = anObject [
	^super = anObject and: [classes = anObject classes]
]

{ #category : #accessing }
OKnownClasses >> classes [
	^classes
]

{ #category : #accessing }
OKnownClasses >> classes: aSet [
	classes := aSet
]

{ #category : #comparing }
OKnownClasses >> hash [
	^classes inject: 0 into: [:hash :class | hash bitXor: class hash]
]

{ #category : #converting }
OKnownClasses >> instanceSide [
	| instances |
	(classes conform: [:class | class isMetaclass]) ifFalse: [^OAnyClass new].
	instances := classes collect: [:metaclass | metaclass instanceClass].
	^self class new classes: instances
]

{ #category : #printing }
OKnownClasses >> printOn: aStream [
	classes
		do: [:class | aStream nextPutAll: class name]
		separatedBy: [aStream nextPut: $|]
]

{ #category : #accessing }
OKnownClasses >> representation [
	^(classes notEmpty and: [classes conform: [:class | class inheritsFrom: SmallInteger]])
		ifTrue: [OTaggedInteger new]
		ifFalse: [OObjectPointer new]
]

{ #category : #operations }
OKnownClasses >> union: aClassSet [
	^aClassSet unionWithAll: classes
]

{ #category : #private }
OKnownClasses >> unionWithAll: aSet [
	| union |
	union := classes copy addAll: aSet; yourself.
	^self class new classes: union
]

{ #category : #private }
OKnownClasses >> unionWithExact: aSet [
	^self unionWithAll: aSet
]
