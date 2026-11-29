"
	Copyright (c) 2026, Javier Pimas.
	See (MIT) license in root directory.
"

Extension { #name : #Module }

{ #category : #'*LMR' }
Module >> assume: aSymbol by: aCompiledMethod fallingBackTo: aNativeCode [
	| association |
	association := namespace associationAt: aSymbol.
	(self hasStoresInto: association) ifTrue: [^false].
	^association assumedBy: aCompiledMethod fallingBackTo: aNativeCode
]

{ #category : #'*LMR' }
Module >> class: aClass storesInto: anAssociation [
	(self species: aClass storesInto: anAssociation) ifTrue: [^true].
	^self species: aClass class storesInto: anAssociation
]

{ #category : #'*LMR' }
Module >> hasStoresInto: anAssociation [
	| stores |
	stores := classes anySatisfy: [:class | self class: class storesInto: anAssociation].
	stores ifTrue: [^true].
	self extensionsDo: [:class :method | (method storesInto: anAssociation) ifTrue: [^true]].
	^false
]

{ #category : #'*LMR' }
Module >> species: aSpecies storesInto: anAssociation [
	^aSpecies methodDictionary anySatisfy: [:method | method storesInto: anAssociation]
]
