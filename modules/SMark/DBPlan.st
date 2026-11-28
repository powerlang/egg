"
    Copyright (c) 2020 Aucerna.
    Copyright (c) 2009-2018 Stefan Marr <git@stefan-marr.de>
    See LICENSE.md in this directory.
"

Class {
	#name : #DBPlan,
	#superclass : #OrderedCollection,
	#category : #SMark
}

{ #category : #planning }
DBPlan >> execute [
	"Execute my constraints in order."

	self do: [: c | c execute].
]
