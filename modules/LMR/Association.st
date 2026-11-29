"
	Copyright (c) 2026, Javier Pimas.
	See (MIT) license in root directory.
"

Extension { #name : #Association }

{ #category : #'*LMR' }
Association >> assumedBy: aCompiledMethod fallingBackTo: aNativeCode [
	(Assumption on: self by: aCompiledMethod fallingBackTo: aNativeCode) ifFalse: [^false].
	self changeClassTo: WatchedAssociation.
	^true
]

{ #category : #'*LMR' }
Association >> isWatched [
	^false
]
