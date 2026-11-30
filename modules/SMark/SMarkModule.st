"
    SMark benchmarks. Usage: SMark <Suite>.<Benchmark> ... [-i <iterations>]
"

Class {
	#name : #SMarkModule,
	#superclass : #Module,
	#category : #SMark
}

{ #category : #spec }
SMarkModule >> imports [
	^{#Kernel -> #(Association Error InternalReadStream ReadWriteStream SortedCollection Time)}
]

{ #category : #running }
SMarkModule >> initializeClasses [
	{AWFYJsonLiteral. BGFastaCache. BGRandomNumber. DBStrength. Strength}
		do: [:class | class initialize]
]

{ #category : #running }
SMarkModule >> main: args [
	| index iterations |
	index := args indexOf: '-i'.
	iterations := index = 0 ifTrue: [1] ifFalse: [(args at: index + 1) asInteger].
	self initializeClasses.
	args
		do: [:arg | (arg includes: $.) ifTrue: [self run: arg times: iterations]].
	^0
]

{ #category : #running }
SMarkModule >> run: aString times: anInteger [
	| parts suite times min |
	parts := aString substringsSplitBy: $..
	suite := self suites detect: [:class | class name asString = parts first].
	times := suite new run: ('bench' , parts last) asSymbol times: anInteger.
	min := times inject: times first into: [:a :b | a min: b].
	Kernel
		log: 'SMARK ' , aString , ' iterations=' , anInteger printString , ' min='
			, min printString
			, 'ms times='
			, times printString
			, String cr
]

{ #category : #running }
SMarkModule >> suites [
	^{SMarkBenchmarkGame. SMarkDeltaBlue. SMarkHighLevel. SMarkMediumLevel}
]
