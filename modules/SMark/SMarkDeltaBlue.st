"
    Copyright (c) 2009-2018 Stefan Marr <git@stefan-marr.de>
    See LICENSE.md in this directory.
"

Class {
	#name : #SMarkDeltaBlue,
	#superclass : #SMarkSuite,
	#category : #SMark
}

{ #category : #benchmarks }
SMarkDeltaBlue >> benchDeltaBlue [
	DBStrength initialize.
	DBPlanner chainTest: 5000; projectionTest: 5000.
	^true
]
