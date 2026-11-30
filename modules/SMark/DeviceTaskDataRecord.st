"
    Copyright (c) 2020 Aucerna.
    Copyright (c) 2009-2018 Stefan Marr <git@stefan-marr.de>
    See LICENSE.md in this directory.
"

Class {
	#name : #DeviceTaskDataRecord,
	#superclass : #RBObject,
	#instVars : [
		'pending'
	],
	#category : #SMark
}

{ #category : #'as yet unclassified' }
DeviceTaskDataRecord class >> create [

    ^ super new create
]

{ #category : #'as yet unclassified' }
DeviceTaskDataRecord >> create [
 pending := RBObject NoWork
]

{ #category : #'as yet unclassified' }
DeviceTaskDataRecord >> pending [
 ^ pending
]

{ #category : #'as yet unclassified' }
DeviceTaskDataRecord >> pending: packet [
 pending := packet
]
