Class {
	#name : #ListModuleClassesModule,
	#superclass : #Module,
	#category : #'Examples-ListModuleClasses'
}

{ #category : #spec }
ListModuleClassesModule >> imports [
	^{}
]

{ #category : #services }
ListModuleClassesModule >> main: commandLine [
	| modules |
	commandLine size >= 3 ifTrue: [
		self printModule: (Kernel load: (commandLine at: 3) asSymbol).
		^0].
	modules := Kernel loadedModules values asSortedCollection: [:a :b | a name <= b name].
	modules do: [:module | self printModule: module].
	^0
]

{ #category : #printing }
ListModuleClassesModule >> printModule: aModule [
	| classes roots |
	Kernel log: '<', aModule name, '>', String cr.
	classes := aModule classes.
	roots := classes reject: [:cls | classes includes: cls superclass].
	roots := roots asSortedCollection: [:a :b | a name <= b name].
	roots do: [:cls | self print: cls indent: '  ' within: classes]
]

{ #category : #printing }
ListModuleClassesModule >> print: aClass indent: aString within: classes [
	| subclasses |
	Kernel log: aString, aClass name, String cr.
	subclasses := classes select: [:cls | cls superclass == aClass].
	subclasses := subclasses asSortedCollection: [:a :b | a name <= b name].
	subclasses do: [:cls |
		self print: cls indent: aString, '  ' within: classes]
]
