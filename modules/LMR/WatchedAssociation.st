"
    Copyright (c) 2026, Javier Pimás.
    See (MIT) license in root directory.

    An association whose value some optimized method assumes.

    Every store into a global goes through its association's value:, so
    watching that message is enough to know when an assumed global
    changes. Plain associations pay nothing for it: only assumed ones
    change their class to this one.

    Association>>assumedBy:fallingBackTo: turns an association into a
    WatchedAssociation. Its value: breaks the assumptions and turns it back
    into a plain Association before storing a different value.
"

Class {
	#name : #WatchedAssociation,
	#superclass : #Association,
	#category : #LMR
}

{ #category : #testing }
WatchedAssociation >> isWatched [
	^true
]

{ #category : #accessing }
WatchedAssociation >> value: anObject [
	anObject == value ifTrue: [^self].
	self changeClassTo: Association.
	Assumption break: self.
	value := anObject
]
