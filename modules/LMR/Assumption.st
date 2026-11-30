"
    Copyright (c) 2026, Javier Pimás.
    See (MIT) license in root directory.

    A promise that an object keeps its state, made by an optimized method.

    Optimized code may fold an object's current state into its machine
    code, for instance the value of a global. If the object changes, that
    code is wrong and gets invalidated. An Assumption records, for the
    assumed object, which method made the promise and the code it should
    run instead.

    The class keeps every assumption in Table, a weak identity dictionary
    from the assumed object to its assumptions, created by initializeTable
    when LMR loads. on:by:fallingBackTo: adds one (an assumed
    association sends it from assumedBy:fallingBackTo:), and break: breaks
    all the assumptions on an object at once (WatchedAssociation>>value:).
    Breaking one installs the fallback (the fallback ivar) as the method's
    optimized code.
"

Class {
	#name : #Assumption,
	#superclass : #Object,
	#instVars : [
		'method',
		'fallback'
	],
	#classVars : [
		'Table'
	],
	#category : #LMR
}

{ #category : #services }
Assumption class >> break: anObject [
	| assumptions |
	assumptions := Table at: anObject ifAbsent: [^self].
	Table removeKey: anObject.
	assumptions do: [:assumption | assumption break]
]

{ #category : #initialization }
Assumption class >> initializeTable [
	Table := WeakIdentityDictionary new
]

{ #category : #services }
Assumption class >> on: anObject by: aCompiledMethod fallingBackTo: aNativeCode [
	| assumptions assumption |
	aCompiledMethod optimizedCode canBeInvalidated ifFalse: [^false].
	assumptions := Table at: anObject ifAbsentPut: [OrderedCollection new].
	assumption := self new method: aCompiledMethod fallback: aNativeCode.
	assumptions add: assumption.
	^true
]

{ #category : #services }
Assumption >> break [
	| old |
	old := method optimizedCode.
	method optimizedCode: fallback.
	old invalidate
]

{ #category : #accessing }
Assumption >> method: aCompiledMethod fallback: aNativeCode [
	method := aCompiledMethod.
	fallback := aNativeCode
]
