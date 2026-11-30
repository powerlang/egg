"
    Copyright (c) 2026, Javier Pimás.
    See (MIT) license in root directory.
"

Class {
	#name : #CompiledCode,
	#superclass : #Array,
	#type : #variable,
	#instVars : [
		'format',
		'optimizedCode'
	],
	#category : #Kernel
}

{ #category : #comparing }
CompiledCode >> = anObject [
	^self == anObject
]

{ #category : #accessing }
CompiledCode >> format [
	^format
]

{ #category : #accessing }
CompiledCode >> format: anInteger [
	format := anInteger
]

{ #category : #comparing }
CompiledCode >> hash [
	^self basicHash
]

{ #category : #initialization }
CompiledCode >> initialize [
	super initialize.
	format := 0
]

{ #category : #accessing }
CompiledCode >> optimizedCode [
	^optimizedCode
]
