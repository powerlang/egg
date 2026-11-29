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
		#Kernel -> #(Boolean IdentityDictionary SmallInteger String UndefinedObject).
		#LMR -> #(AMD64SendSequence ARM64SendSequence NativeCode SendSite).
		#'LMR.Nativizer' -> #(NativizationEnvironment NativizationPlatform).
		#'LMR.Nativizer.OCompiler' -> #(OptimizingNativizer OSpillLiveness).
		#'LMR.Nativizer.OCompiler.IR' -> #(OBasicBlock OLoadConstant OMessageSend OMixedRepresentation OType).
		#SUnit -> #(TestCase)
	}
]

{ #category : #main }
TestsModule >> main: anArray [
	{ORemoveUnusedTest. OSendSequenceTest. OSpillLivenessTest. OTypeTest. OTypeInferenceTest. OValueNumberingTest} do: [:test | | result |
		result := test buildTestSuite run.
		Kernel log: test name , ': ' , result printString , String cr]
]
