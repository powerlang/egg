"
    Copyright (c) 2020 Aucerna.
    See (MIT) license in root directory.
"

Package { #name : #OCompiler,
	#classes : [
		'BMMultilevelDictionary',
		'OFrameMapper',
		'OFrameSegmenter',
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

