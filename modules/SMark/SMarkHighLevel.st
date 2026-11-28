"
    Copyright (c) 2009-2018 Stefan Marr <git@stefan-marr.de>
    See LICENSE.md in this directory.
"

Class {
	#name : #SMarkHighLevel,
	#superclass : #SMarkSuite,
	#category : #SMark
}

{ #category : #benchmarks }
SMarkHighLevel >> benchDeltaBlue [
	^DeltaBlue new innerBenchmarkLoop: 5000
]

{ #category : #benchmarks }
SMarkHighLevel >> benchJson [
	^AWFYJson new innerBenchmarkLoop: 100
]

{ #category : #benchmarks }
SMarkHighLevel >> benchRichards [
	^Richards new innerBenchmarkLoop: 100
]
