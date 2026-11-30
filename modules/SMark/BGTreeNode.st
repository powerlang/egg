"
    Copyright (c) 2020 Aucerna.
    Copyright (c) 2009-2018 Stefan Marr <git@stefan-marr.de>
    See LICENSE.md in this directory.
"

Class {
	#name : #BGTreeNode,
	#superclass : #Object,
	#instVars : [
		'left',
		'right',
		'item'
	],
	#category : #SMark
}

{ #category : #accessing }
BGTreeNode >> itemCheck [
   ^left isNil
      ifTrue: [item] ifFalse: [item + (left itemCheck - right itemCheck)]
]

{ #category : #'initialize-release' }
BGTreeNode >> left: leftChild right: rightChild item: anItem [
   left := leftChild.
   right := rightChild.
   item := anItem
]
