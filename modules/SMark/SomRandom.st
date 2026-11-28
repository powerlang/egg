"
    Copyright (c) 2020 Aucerna.
    Copyright (c) 2009-2018 Stefan Marr <git@stefan-marr.de>
    See LICENSE.md in this directory.
"

Class {
	#name : #SomRandom,
	#superclass : #Object,
	#instVars : [
		'seed'
	],
	#category : #SMark
}

{ #category : #'as yet unclassified' }
SomRandom class >> new [
 ^ super new initialize
]

{ #category : #'as yet unclassified' }
SomRandom >> initialize [
 seed := 74755
]

{ #category : #'as yet unclassified' }
SomRandom >> next [

    seed := ((seed * 1309) + 13849) & 65535.
    ^ seed
]
