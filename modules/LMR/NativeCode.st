"
    Copyright (c) 2020 Aucerna. 
    See (MIT) license in root directory.
"

Class {
	#name : #NativeCode,
	#superclass : #Array,
	#type : #variable,
	#instVars : [
		'machineCode',
		'compiledCode'
	],
	#category : #Kernel
}

{ #category : #inspecting }
NativeCode class >> aspects [
	^#(#disassembledText32 #disassembledText64)
]

{ #category : #'instance creation' }
NativeCode class >> withAll: aCollection [
	| nc |
	nc := self new: aCollection size.
	aCollection withIndexDo: [:elem :i | nc basicAt: i put: elem].
	^nc
]

{ #category : #comparing }
NativeCode >> = anObject [
	^self == anObject
]

{ #category : #accessing }
NativeCode >> block [
	^compiledCode
]

{ #category : #accessing }
NativeCode >> block: aCompiledBlock [
	compiledCode := aCompiledBlock
]

{ #category : #accessing }
NativeCode >> bytes [
	^machineCode
]

{ #category : #testing }
NativeCode >> canBeInvalidated [
	^machineCode size >= BailOutJump current bytes size
]

{ #category : #accessing }
NativeCode >> code [
	^machineCode
]

{ #category : #accessing }
NativeCode >> code: bytes [
	machineCode := bytes
]

{ #category : #accessing }
NativeCode >> compiledCode [
	^compiledCode
]

{ #category : #accessing }
NativeCode >> compiledCode: anObject [
	compiledCode := anObject
]

{ #category : #accessing }
NativeCode >> disassembledText32 [
	^machineCode disassembledText32
]

{ #category : #accessing }
NativeCode >> disassembledText64 [
	^machineCode disassembledText64
]

{ #category : #accessing }
NativeCode >> entryPoint [
	^machineCode oop
]

{ #category : #comparing }
NativeCode >> hash [
	^self basicHash
]

{ #category : #services }
NativeCode >> invalidate [
	"send sites that cached this code still jump here; make them bail out to the code the method has now"
	^Kernel host patchCode: machineCode _oop with: BailOutJump current bytes
]

{ #category : #testing }
NativeCode >> isNativeCode [
	^true
]

{ #category : #accessing }
NativeCode >> method [
	^compiledCode
]

{ #category : #accessing }
NativeCode >> method: aCompiledMethod [
	compiledCode := aCompiledMethod
]

{ #category : #accessing }
NativeCode >> nativeCodeAddress [
	^machineCode _oop
]

{ #category : #services }
NativeCode >> newEnvironment: anInteger [
	^Array new: anInteger
]

{ #category : #printing }
NativeCode >> printOn: aStream [
	aStream nextPutAll: self class name withArticle
]

{ #category : #services }
NativeCode >> sendSiteReturningTo: offset [
	| index site |
	offset > machineCode size ifTrue: [^nil].
	index := SendSequence current literalIndexOfSendReturningTo: offset in: machineCode.
	index isNil ifTrue: [^nil].
	site := self at: index - self class instSize ifAbsent: nil.
	^site class == SendSite ifTrue: [site]
]

{ #category : #private }
NativeCode >> sendSites [
	^self select: [:literal | literal class == SendSite]
]

{ #category : #accessing }
NativeCode >> species [
	^Array
]
