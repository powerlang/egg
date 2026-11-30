"
    Copyright (c) 2009-2018 Stefan Marr <git@stefan-marr.de>
    See LICENSE.md in this directory.
"

Class {
	#name : #SMarkMediumLevel,
	#superclass : #SMarkSuite,
	#category : #SMark
}

{ #category : #benchmarks }
SMarkMediumLevel >> benchList [
	^List new innerBenchmarkLoop: self problemSize
]

{ #category : #benchmarks }
SMarkMediumLevel >> benchPermute [
	^Permute new innerBenchmarkLoop: self problemSize
]

{ #category : #benchmarks }
SMarkMediumLevel >> benchQueens [
	^Queens new innerBenchmarkLoop: self problemSize
]

{ #category : #benchmarks }
SMarkMediumLevel >> benchSieve [
	^Sieve new innerBenchmarkLoop: self problemSize
]

{ #category : #benchmarks }
SMarkMediumLevel >> benchStorage [
	^Storage new innerBenchmarkLoop: self problemSize
]

{ #category : #benchmarks }
SMarkMediumLevel >> benchTowers [
	^Towers new innerBenchmarkLoop: self problemSize
]

{ #category : #accessing }
SMarkMediumLevel >> problemSize [
	^500
]
