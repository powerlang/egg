"
    Copyright (c) 2026, Javier Pimás.
    See (MIT) license in root directory.

    A set of classes that holds every class a value may have, exactly:
    the value is an instance of one of them and never of a subclass.

    Type inference only knows the class of some values for sure: constants
    and SmallInteger results. With a single exact class, the method a send
    will run is known at compile time, so OptimizingMethodInliner can
    inline it (see inlineExactSends). A plain OKnownClasses does not give
    that guarantee, because it allows subclasses.

    It keeps the classes ivar of OKnownClasses; exactClass answers the
    class when there is only one, nil otherwise. A union stays exact only
    when both sides are exact (unionWithExact:); with any other set it
    falls back to an OKnownClasses or OAnyClass.
"

Class {
	#name : #OExactClasses,
	#superclass : #OKnownClasses,
	#category : #IR
}

{ #category : #accessing }
OExactClasses >> exactClass [
	^classes size = 1 ifTrue: [classes asArray first]
]

{ #category : #printing }
OExactClasses >> printOn: aStream [
	aStream nextPut: $=.
	super printOn: aStream
]

{ #category : #operations }
OExactClasses >> union: aClassSet [
	^aClassSet unionWithExact: classes
]

{ #category : #private }
OExactClasses >> unionWithAll: aSet [
	| union |
	union := classes copy addAll: aSet; yourself.
	^OKnownClasses new classes: union
]

{ #category : #private }
OExactClasses >> unionWithExact: aSet [
	| union |
	union := classes copy addAll: aSet; yourself.
	^self class new classes: union
]
