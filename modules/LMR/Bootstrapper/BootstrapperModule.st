"
	Copyright (c) 2025, Javier Pimás.
	See (MIT) license in root directory.
"

Class {
	#name : #BootstrapperModule,
	#superclass : #Module,
	#instVars : [
		'codeSegments',
		'environment',
		'kernelOverrides',
		'memory',
		'optimized',
		'placeholders',
		'replacements',
		'roots',
		'userEnvironment'
	],
	#category : #'LMR-Bootstrapper'
}

{ #category : #spec }
BootstrapperModule >> imports [
	^{
		#Kernel -> #(OrderedCollection IdentityDictionary Object Magnitude ProcessLMRStack ProtoObject SmallInteger CallbackBehavior MethodDictionary).
		#'Kernel.LMR' -> #(LMRProtoObject).
		#LMR -> #(Memory NativeCode SendSite GCSpace CriticalArray GlobalDispatchCache).
		#'LMR.Nativizer' -> #(NativizerModule NativizationPlatform NativizationEnvironment LookupNativizer LookupLinker)
	}
]

{ #category : #running }
BootstrapperModule >> main: args [
	| lmrModule nativizer platform names |
	Kernel require: #LMR.
	names := args allButFirst: 2.
	roots := names collect: [:name | self load: name].
	lmrModule := LMR.
	nativizer := NativizerModule module.
	platform := NativizationPlatform host.
	self
		bootstrapLMR: lmrModule nativizer: nativizer platform: platform;
		writeSegments.
]

{ #category : #spec }
BootstrapperModule >> requires [
	^#(LMR)
]

{ #category : #running }
BootstrapperModule >> __start__ [
	<callback: slong ()>
	^42
]

{ #category : #bootstrapping }
BootstrapperModule >> bootstrapLMR: anLMRModule nativizer: aNativizerModule platform: aPlatform [
	| env |

	Kernel log: 'nativizing the LMR runtime' , String cr.
	env := aNativizerModule newNativizationEnvironmentFor: aPlatform.
	env lmrModule: anLMRModule.
	ProcessLMRStack
		initializeConstants;
		initializeInstances;
		slotSize: env newAssembler codegen stackSlotSize.

	SendSite lmr: anLMRModule.
	self
		initializeGlobalsFor: anLMRModule;
		nativizeInvokeFor: anLMRModule env: env nativizer: aNativizerModule;
		nativizeWriteBarrierFor: anLMRModule env: env nativizer: aNativizerModule;
		nativizeLookupFor: anLMRModule env: env nativizer: aNativizerModule;
		useBootstrapMemoryFor: anLMRModule;
		reserveSendSiteCachesFor: anLMRModule;
		initializeDispatchCache;
		nativizeSendSiteStubs: env.

	env initializeLinkersFor: anLMRModule; completeInitialization.
	environment := env.
	Memory current: memory.
	optimized do: [:module | self optimize: module with: env].
	kernelOverrides := self kernelOverrides.
	self nativizeEntriesOf: self with: env.
	roots do: [:module | self nativizeEntriesOf: module with: env]
]

{ #category : #bootstrapping }
BootstrapperModule >> load: aString [
	| name module |
	aString first = $+ ifFalse: [^Kernel load: aString asSymbol].
	name := aString allButFirst asSymbol.
	module := (Kernel loadedModuleNamed: name) ifNil: [Kernel load: name].
	optimized add: module.
	^module
]

{ #category : #bootstrapping }
BootstrapperModule >> optimize: aModule with: env [
	| methods |
	methods := OrderedCollection new.
	(aModule classes copyWith: aModule class) do: [:class |
		self
			addMethodsOf: class to: methods;
			addMethodsOf: class class to: methods].
	env moduleMethods addAll: methods
]

{ #category : #bootstrapping }
BootstrapperModule >> addMethodsOf: aClass to: aCollection [
	aClass methodDictionary
		do: [:method | (method isCallback or: [method isCalloutMethod])
			ifFalse: [aCollection add: method]]
]

{ #category : #bootstrapping }
BootstrapperModule >> nativizeEntriesOf: aModule with: env [
	aModule class methodDictionary do: [:method |
		method isCallback ifTrue: [self nativizeEntry: method of: aModule with: env]]
]

{ #category : #bootstrapping }
BootstrapperModule >> nativizeEntry: aCompiledMethod of: aModule with: env [
	| code |
	code := aCompiledMethod copy.
	code receiver: aModule.
	env nativize: code.
	self installSelfReferenceOn: code optimizedCode.
	aModule export: code optimizedCode as: aCompiledMethod selector.
	self addCodeOf: code to: aModule
]

{ #category : #bootstrapping }
BootstrapperModule >> installSelfReferenceOn: aNativeCode [
	| machineCode original behavior |
	machineCode := aNativeCode code.
	original := machineCode behavior.
	behavior := CallbackBehavior new
		classBinding: original classBinding;
		methods: MethodDictionary new;
		next: original;
		nativeCode: aNativeCode;
		yourself.
	machineCode behavior: behavior
]

{ #category : #bootstrapping }
BootstrapperModule >> initializeGlobalsFor: anLMRModule [
	placeholders := anLMRModule class globalNames
		collect: [:name | NativeCode new code: name , ' placeholder'].
	anLMRModule
		globals: placeholders copy;
		globalNamed: #SmallIntegerBehavior put: SmallInteger instanceBehavior
]

{ #category : #bootstrapping }
BootstrapperModule >> useBootstrapMemoryFor: anLMRModule [
	memory := anLMRModule memory.
	anLMRModule memory: BootstrapMemory new
]

{ #category : #bootstrapping }
BootstrapperModule >> reserveSendSiteCachesFor: anLMRModule [
	SendSite reserveCachesWith: anLMRModule lookup
]

{ #category : #bootstrapping }
BootstrapperModule >> initializeDispatchCache [
	GlobalDispatchCache current: GlobalDispatchCache new
]

{ #category : #bootstrapping }
BootstrapperModule >> nativizeInvokeFor: anLMRModule env: env nativizer: aNativizerModule [
	| nativeCode |
	nativeCode := env nativizeOptimizing: (SendSite >> #_invokeOn:) copy.
	self installSelfReferenceOn: nativeCode.
	(self codeSegmentOf: anLMRModule) add: nativeCode code.
	anLMRModule mapGlobal: #Invoke to: nativeCode
]

{ #category : #bootstrapping }
BootstrapperModule >> nativizeLookupFor: anLMRModule env: env nativizer: aNativizerModule [
	| nativizer lookup lookupSuper |
	nativizer := LookupNativizer new
		nativizer: env;
		nativizeMethods.
	lookup := nativizer methodFor: #_dispatchOn:.
	lookupSuper := nativizer methodFor: #_dispatchOn:startingAt:.
	#(_dispatchOn: _dispatchOn:startingAt: _dispatchDebuggableOn: _dispatchDebuggableOn:startingAt:) do: [:selector | | method |
		method := nativizer methodFor: selector.
		self installSelfReferenceOn: method optimizedCode].
	nativizer methods do: [:m | self addCodeOf: m to: anLMRModule].
	anLMRModule
		mapGlobal: #Lookup to: lookup optimizedCode;
		mapGlobal: #LookupSuper to: lookupSuper optimizedCode
]

{ #category : #bootstrapping }
BootstrapperModule >> nativizeWriteBarrierFor: anLMRModule env: env nativizer: aNativizerModule [
	| map inlined barrier dispatcher |
	map := {
		(Memory class -> #(current)).
		(Memory -> #(isYoung: isYoungSafe: remember:)).
		(CriticalArray -> #(unsafeAdd: #unsafeAt:put:)).
		(Magnitude -> #(#between:and:))
	}.
	inlined := aNativizerModule methodSubset: map.
	inlined addAll: aNativizerModule undermethods.
	barrier := (LMRProtoObject >> #holdRefererIfNeeded:) copy.
	LookupNativizer new nativizer: env; nativizeMethods.
	dispatcher := LookupLinker new initializeFrom: anLMRModule.
	NativizationEnvironment new
		platform: env platform;
		inlinedMethods: inlined;
		messageLinker: dispatcher;
		lmrModule: anLMRModule;
		completeInitialization;
		nativizeOptimizing: barrier.
	self installSelfReferenceOn: barrier optimizedCode.
	self addCodeOf: barrier to: anLMRModule.
	anLMRModule mapGlobal: #WriteBarrier to: barrier optimizedCode.
]

{ #category : #bootstrapping }
BootstrapperModule >> nativizeSendSiteStubs: env [
	| mic pic |
	mic := self nativizeMonomorphicCacheWith: env.
	pic := self nativizePolymorphicCacheWith: env.
	env lmrModule micStub: mic; picStub: pic.
	(self codeSegmentOf: env lmrModule) add: mic; add: pic
]

{ #category : #initialization }
BootstrapperModule >> justLoaded [
	super justLoaded.
	codeSegments := IdentityDictionary new.
	optimized := OrderedCollection new.
	roots := #()
]

{ #category : #snapshotting }
BootstrapperModule >> codeSegmentOf: aModule [
	^codeSegments at: aModule ifAbsentPut: [OrderedCollection new]
]

{ #category : #bootstrapping }
BootstrapperModule >> addCodeOf: aCompiledMethod to: aModule [
	| code |
	code := self codeSegmentOf: aModule.
	code add: aCompiledMethod optimizedCode code.
	aCompiledMethod hasBlocks ifFalse: [^self].
	aCompiledMethod do: [:b | (b isBlock and: [b optimizedCode notNil]) ifTrue: [code add: b optimizedCode code]]
]

{ #category : #bootstrapping }
BootstrapperModule >> nativizeMonomorphicCacheWith: env [
	| asm lookup next smiIndex lookupIndex cacheIndex |
	asm := env newAssembler.
	lookup := asm newLabel.
	smiIndex := env lmrModule indexOfGlobal: #SmallIntegerBehavior.
	lookupIndex := env lmrModule indexOfGlobal: #Lookup.
	cacheIndex := SendSite indexOfSlot: 'cache'.
	asm
		loadTwithAindex: cacheIndex;
		loadSwithGindex: smiIndex.
	next := asm labeledNonIntegerBitTestOfR.
	asm
		loadSwithRbehavior;
		@ next;
		compareSwithTindex: 1;
		shortJumpIfNotEqualTo: lookup;
		loadMwithTindex: 2;
		jumpToMindex: 1;
		@ lookup;
		loadMwithGindex: lookupIndex;
		jumpToMindex: 1;
		applyFixups.
	^asm nativeCode code
]

{ #category : #bootstrapping }
BootstrapperModule >> nativizePolymorphicCacheWith: env [
	| asm smi lookupIndex cacheIndex case2 case3 case4 case5 case6 case7 lookup |
	asm := env newAssembler.
	case2 := asm newLabel.
	case3 := asm newLabel.
	case4 := asm newLabel.
	case5 := asm newLabel.
	case6 := asm newLabel.
	case7 := asm newLabel.
	lookup := asm newLabel.
	lookupIndex := env lmrModule indexOfGlobal: #Lookup.
	cacheIndex := SendSite indexOfSlot: 'cache'.
	asm loadTwithAindex: cacheIndex.
	smi := asm labeledNonIntegerBitTestOfR.
	asm
		loadSwithRbehavior;
		compareSwithTindex: 1;
		shortJumpIfNotEqualTo: case2;
		loadMwithTindex: 2;
		jumpToMindex: 1;
		@ case2;
		compareSwithTindex: 3;
		shortJumpIfNotEqualTo: case3;
		loadMwithTindex: 4;
		jumpToMindex: 1;
		@ case3;
		compareSwithTindex: 5;
		shortJumpIfNotEqualTo: case4;
		loadMwithTindex: 6;
		jumpToMindex: 1;
		@ case4;
		compareSwithTindex: 7;
		shortJumpIfNotEqualTo: case5;
		loadMwithTindex: 8;
		jumpToMindex: 1;
		@ case5;
		compareSwithTindex: 9;
		shortJumpIfNotEqualTo: case6;
		loadMwithTindex: 10;
		jumpToMindex: 1;
		@ case6;
		compareSwithTindex: 11;
		shortJumpIfNotEqualTo: case7;
		loadMwithTindex: 12;
		jumpToMindex: 1;
		@ case7;
		compareSwithTindex: 13;
		shortJumpIfNotEqualTo: lookup;
		loadMwithTindex: 14;
		jumpToMindex: 1;
		@ lookup;
		loadMwithGindex: lookupIndex;
		jumpToMindex: 1;
		@ smi;
		loadMwithTindex: 15;
		jumpToMindex: 1;
		applyFixups.
	^asm nativeCode code
]

{ #category : #writing }
BootstrapperModule >> writeSegments [
	| all closure |
	all := {
		LMR.
		NativizerModule module.        "LMR.Nativizer"
		self class module.             "LMR.Bootstrapper"
	} , roots.
	closure := self importsClosureFor: all.
	Kernel load: #'ImageSegmentBuilder.Native'.
	closure do: [:module | self writeSegmentOf: module].
]

{ #category : #snapshotting }
BootstrapperModule >> writeSegmentOf: aModule [
	| filename builder code |
	filename := 'image-segments/lmr/' , aModule name , '.ems'.
	Kernel log: 'building ' , aModule name , '... '.
	builder := self segmentBuilderFor: aModule.
	code := codeSegments at: aModule ifAbsent: [#()].
	code do: [:bytes | builder addCode: bytes].
	aModule writeCachedSegmentAt: filename with: builder.
	Kernel log: 'done at ' , filename , String cr
]

{ #category : #snapshotting }
BootstrapperModule >> prepareForSnapshot: aBuilder [
	"bootstrap state, not part of the segment"
	super prepareForSnapshot: aBuilder.
	aBuilder
		map: codeSegments to: nil;
		map: environment to: nil;
		map: userEnvironment to: nil;
		map: kernelOverrides to: nil;
		map: optimized to: nil;
		map: replacements to: nil;
		map: roots to: nil
]

{ #category : #snapshotting }
BootstrapperModule >> importsClosureFor: roots [
	
	| kernel seen result pending |
	kernel := ProtoObject module.   "the KernelModule singleton"
	seen := IdentityDictionary new.
	result := OrderedCollection new.
	pending := OrderedCollection new.
	roots do: [:m | pending add: m].
	[pending isEmpty] whileFalse: [
		| m |
		m := pending removeFirst.
		(seen at: m ifAbsent: [nil]) isNil ifTrue: [
			seen at: m put: m.
			result add: m.
			m imports do: [:descriptor |
				| dep |
				dep := kernel loadedModuleNamed: descriptor key.
				dep isNil ifFalse: [pending add: dep]]]].
	^result
]

{ #category : #writing }
BootstrapperModule >> segmentBuilderFor: aModule [
	| builder nativizer |
	builder := aModule newSegmentBuilder.
	(self requiresNativization: aModule) ifTrue: [
		nativizer := self environmentFor: aModule.
		builder nativizer: nativizer].
	aModule == Kernel ifTrue: [self addKernelOverridesTo: builder].
	self mapPlaceholdersIn: builder.
	builder map: LMR memory to: memory.
	^builder
]

{ #category : #writing }
BootstrapperModule >> mapPlaceholdersIn: aBuilder [
	| globals |
	globals := LMR globals.
	placeholders withIndexDo: [:placeholder :i | | global |
		global := globals at: i.
		global isNativeCode ifTrue: [aBuilder map: placeholder code to: global code]]
]

{ #category : #writing }
BootstrapperModule >> requiresNativization: aModule [
	^({Kernel. Kernel.LMR. LMR} includes: aModule)
		or: [(self importsClosureFor: roots) includes: aModule]
]

{ #category : #writing }
BootstrapperModule >> addKernelOverridesTo: aBuilder [
	kernelOverrides do: [:each | aBuilder override: each key with: each value].
	replacements keysAndValuesDo: [:method :copy | aBuilder map: method to: copy]
]

{ #category : #bootstrapping }
BootstrapperModule >> kernelOverrides [
	| overrides lmr |
	overrides := OrderedCollection new.
	replacements := IdentityDictionary new.
	lmr := Kernel.LMR.
	lmr classes do: [:replacement | | target |
		target := replacement superclass.
		(replacement !== lmr class and: [target module == Kernel])
			ifTrue: [
				self addNamespacesOf: replacement to: target.
				self addOverridesFrom: replacement to: target into: overrides.
				self addOverridesFrom: replacement class to: target class into: overrides]].
	self addExtensionsOf: LMR into: overrides.
	^overrides
]

{ #category : #bootstrapping }
BootstrapperModule >> addNamespacesOf: aClass to: anotherClass [
	aClass namespaces do: [:namespace | anotherClass addNamespace: namespace]
]

{ #category : #bootstrapping }
BootstrapperModule >> addExtensionsOf: aModule into: aCollection [
	aModule extensionsDo: [:target :method | | copy |
		copy := method copy.
		self add: copy replacing: method into: aCollection]
]

{ #category : #bootstrapping }
BootstrapperModule >> addOverridesFrom: aClass to: anotherClass into: aCollection [
	aClass methodDictionary do: [:method | | copy |
		copy := method copy.
		copy classBinding: anotherClass.
		self add: copy replacing: method into: aCollection]
]

{ #category : #bootstrapping }
BootstrapperModule >> add: aCompiledMethod replacing: anotherMethod into: aCollection [
	environment nativize: aCompiledMethod.
	replacements at: anotherMethod put: aCompiledMethod.
	aCollection add: aCompiledMethod classBinding -> aCompiledMethod
]

{ #category : #writing }
BootstrapperModule >> environmentFor: aModule [
	({Kernel. Kernel.LMR. LMR} includes: aModule) ifTrue: [^environment].
	userEnvironment isNil ifTrue: [
		userEnvironment := environment copy.
		userEnvironment
			messageLinker: environment messageLinker withoutInvokers;
			completeInitialization].
	^userEnvironment
]
