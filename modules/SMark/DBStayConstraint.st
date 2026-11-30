"
    Copyright (c) 2020 Aucerna.
    Copyright (c) 2009-2018 Stefan Marr <git@stefan-marr.de>
    See LICENSE.md in this directory.
"

Class {
	#name : #DBStayConstraint,
	#superclass : #DBUnaryConstraint,
	#category : #SMark
}

{ #category : #'instance creation' }
DBStayConstraint class >> var: aVariable strength: strengthSymbol [
	"Install an edit constraint with the given strength on the given
	 variable."

	^(self new) var: aVariable strength: strengthSymbol
]

{ #category : #planning }
DBStayConstraint >> execute [
	"Stay constraints do nothing."
]
