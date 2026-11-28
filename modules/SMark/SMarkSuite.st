"
    Copyright (c) 2009-2018 Stefan Marr <git@stefan-marr.de>
    See LICENSE.md in this directory.
"

Class {
	#name : #SMarkSuite,
	#superclass : #Object,
	#category : #SMark
}

{ #category : #running }
SMarkSuite >> run: aSymbol [
	| result time |
	self setUp: aSymbol.
	time := Time millisecondsToRun: [result := self perform: aSymbol].
	result == false
		ifTrue: [Kernel log: 'SMARK VERIFY FAILED ' , aSymbol , String cr].
	^time
]

{ #category : #running }
SMarkSuite >> run: aSymbol times: anInteger [
	^(1 to: anInteger) collect: [:i | self run: aSymbol]
]

{ #category : #running }
SMarkSuite >> setUp: aSymbol [
]
