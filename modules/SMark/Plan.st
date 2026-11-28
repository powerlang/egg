"
    Copyright (c) 2020 Aucerna.
    Copyright (c) 2009-2018 Stefan Marr <git@stefan-marr.de>
    See LICENSE.md in this directory.
"

Class {
	#name : #Plan,
	#superclass : #Vector,
	#category : #SMark
}

{ #category : #'as yet unclassified' }
Plan class >> new [
 ^ self new: 15
]

{ #category : #'as yet unclassified' }
Plan >> execute [

    "Execute my constraints in order."

    self forEach: [: c | c execute ]
]
