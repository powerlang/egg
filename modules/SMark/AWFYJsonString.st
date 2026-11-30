"
    Copyright (c) 2020 Aucerna.
    Copyright (c) 2009-2018 Stefan Marr <git@stefan-marr.de>
    See LICENSE.md in this directory.
"

Class {
	#name : #AWFYJsonString,
	#superclass : #AWFYJsonValue,
	#instVars : [
		'string'
	],
	#category : #SMark
}

{ #category : #'as yet unclassified' }
AWFYJsonString class >> new: str [
 ^ self new initializeWith: str
]

{ #category : #'as yet unclassified' }
AWFYJsonString >> initializeWith: str [
 string := str
]

{ #category : #'as yet unclassified' }
AWFYJsonString >> isString [

    ^ true
]
