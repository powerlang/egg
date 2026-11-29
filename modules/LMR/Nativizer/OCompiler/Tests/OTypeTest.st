"
    Copyright (c) 2026, Javier Pimás.
    See (MIT) license in root directory.
"

Class {
	#name : #OTypeTest,
	#superclass : #TestCase,
	#category : #'LMR.Nativizer.OCompiler.Tests'
}

{ #category : #tests }
OTypeTest >> testConstants [
	| integer object |
	integer := OType of: 7.
	object := OType of: nil.
	self
		assert: integer equals: OType smallInteger;
		assert: integer isSmallInteger;
		deny: object isSmallInteger
]

{ #category : #tests }
OTypeTest >> testPrinting [
	| type |
	type := OType classes: {SmallInteger}.
	self
		assert: type printString equals: 'SmallInteger tagged';
		assert: OType any printString equals: 'any oop';
		assert: OType native printString equals: 'any native'
]

{ #category : #tests }
OTypeTest >> testUnion [
	| integers objects any classes |
	integers := (OType of: 3) union: (OType of: -2).
	objects := integers union: (OType of: nil).
	any := objects union: OType any.
	classes := OType exactly: {SmallInteger. UndefinedObject}.
	self
		assert: integers equals: OType smallInteger;
		assert: objects equals: classes;
		assert: any equals: OType any
]

{ #category : #tests }
OTypeTest >> testUnionWithNative [
	| mixed natives |
	mixed := OType smallInteger union: OType native.
	natives := OType native union: OType native.
	self
		deny: mixed isSmallInteger;
		assert: mixed representation equals: OMixedRepresentation new;
		assert: natives equals: OType native
]
