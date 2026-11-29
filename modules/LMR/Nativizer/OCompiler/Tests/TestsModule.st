"
    Copyright (c) 2026, Javier Pimás.
    See (MIT) license in root directory.
"

Class {
	#name : #TestsModule,
	#superclass : #Module,
	#category : #'LMR.Nativizer.OCompiler.Tests'
}

{ #category : #spec }
TestsModule >> imports [
	^{
		#Kernel -> #(Boolean Error IdentityDictionary SmallInteger String UndefinedObject).
		#LMR -> #(AMD64SendSequence ARM64SendSequence FrameMap NativeCode SendSite).
		#'LMR.Nativizer' -> #(CompositeMessageLinker InlineMessageLinker LookupLinker NativizationEnvironment NativizationPlatform).
		#'LMR.Nativizer.OCompiler' -> #(OAddressRematerializer OFrameMapper OFrameSegmenter OptimizingNativizer OSpillLiveness).
		#'LMR.Nativizer.OCompiler.IR' -> #(OActivationContext OBasicBlock OJumpFalse OLoadConstant OMessageSend OMixedRepresentation OTernaryOperation OType OUnaryOperation).
		#SUnit -> #(TestCase)
	}
]

{ #category : #main }
TestsModule >> main: anArray [
	{OAddressRematerializerTest. OExactSendTest. OFrameMapTest. OFrameMapperTest. OFrameSegmenterTest. ORemoveUnusedTest. OSendSequenceTest. OSpillLivenessTest. OTypeInferenceTest. OTypeTest. OValueNumberingTest} do: [:test | | result |
		result := test buildTestSuite run.
		Kernel log: test name , ': ' , result printString , String cr]
]
