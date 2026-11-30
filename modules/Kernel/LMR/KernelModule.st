"
    Copyright (c) 2026, Javier Pimás.
    See (MIT) license in root directory.
"

Class {
	#name : #LMRKernelModule,
	#superclass : #KernelModule,
	#category : #Kernel
}

{ #category : #private }
LMRKernelModule >> suspendBecause: anException [
	self terminateSessionFor: anException
]
