"
    Copyright (c) 2020 Aucerna.
    See (MIT) license in root directory.
"

Package { #name : #OCompiler,
	#classes : [
		'BMMultilevelDictionary',
		'OAddressRematerializer',
		'OFrameMapper',
		'OFrameSegmenter',
		'OLiveRange',
		'OSpillLiveness',
		'OptimizingBlockInliner',
		'OptimizingBraunAllocator',
		'OptimizingBraunAssigner',
		'OptimizingCFGSimplifier',
		'OptimizingCodeEmitter',
		'OptimizingCSSATransformer',
		'OptimizingInstructionFragmenter',
		'OptimizingInstructionSelector',
		'OptimizingLivenessAnalysis',
		'OptimizingMethodInliner',
		'OptimizingNativizer',
		'OptimizingParameterPruning',
		'OptimizingRegisterAllocator',
		'OptimizingSSAReconstructor',
		'OptimizingTwoAddressEnforcer',
		'OptimizingTypeInference',
		'OptimizingUsesVerifier',
		'OptimizingValueNumbering',
		'OptimizingVariableBinder',
		'OptimizingVisitor'
	]
}

