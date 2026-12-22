Class {
	#name : #FactorialModule,
	#superclass : #Module,
	#category : #'Examples-Factorial'
}

{ #category : #spec }
FactorialModule >> imports [
	^{}
]

{ #category : #services }
FactorialModule >> main: commandLine [
	| argument n |
	argument := commandLine at: 3 ifAbsent: [
		Kernel log: 'usage: egg Examples.Factorial <integer>', String cr.
		^1].
	n := argument asInteger.
	Kernel log: n printString, '! = ', n factorial printString, String cr.
	^0
]
