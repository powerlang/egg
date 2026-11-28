"
    Copyright (c) 2009-2018 Stefan Marr <git@stefan-marr.de>
    See LICENSE.md in this directory.
"

Class {
	#name : #SMarkBenchmarkGame,
	#superclass : #SMarkSuite,
	#category : #SMark
}

{ #category : #benchmarks }
SMarkBenchmarkGame >> benchBinaryTrees [
	10 timesRepeat: [
		BGBinaryTrees new
			binarytrees: BGBinaryTrees defaultProblemSize
			to: '' writeStream]
]

{ #category : #benchmarks }
SMarkBenchmarkGame >> benchFannkuchRedux [
	10 timesRepeat: [
		BGFannkuchRedux
			fannkuchRedux: BGFannkuchRedux defaultProblemSize
			to: '' writeStream]
]

{ #category : #benchmarks }
SMarkBenchmarkGame >> benchFasta [
	| out |
	out := '' writeStream.
	100 timesRepeat: [BGFasta fasta: BGFasta defaultProblemSize to: out]
]

{ #category : #benchmarks }
SMarkBenchmarkGame >> benchKNucleotide [
	| input |
	input := (BGFastaCache forFasta: BGKNucleotide defaultProblemSize) readStream.
	^BGKNucleotide new knucleotide5From: input to: '' writeStream
]

{ #category : #running }
SMarkBenchmarkGame >> setUp: aSymbol [
	aSymbol == #benchKNucleotide
		ifTrue: [BGFastaCache primeForFasta: BGKNucleotide defaultProblemSize]
]
