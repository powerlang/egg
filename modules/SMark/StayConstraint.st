"
    Copyright (c) 2020 Aucerna.
    Copyright (c) 2009-2018 Stefan Marr <git@stefan-marr.de>
    See LICENSE.md in this directory.
"

Class {
	#name : #StayConstraint,
	#superclass : #UnaryConstraint,
	#category : #SMark
}

{ #category : #'as yet unclassified' }
StayConstraint class >> var: aVariable strength: strengthSymbol addTo: planner [

    "Install a stay constraint with the given strength on the given variable."

    ^ self new initializeVar: aVariable strength: strengthSymbol addTo: planner
]

{ #category : #'as yet unclassified' }
StayConstraint >> execute [

]
