"
    Copyright (c) 2026, Javier Pimás.
    See (MIT) license in root directory.

    A place in template JIT code where a method can continue after one of
    its message sends.

    Optimized code may stop being valid while one of its activations is
    running. Then the activation has to go on in the template JIT code of
    its method, which follows the AST node by node. A resume point tells,
    for one send node of the AST, where the template code goes on once the
    node's value is in R, and how many operand stack slots the frame holds
    there, so that a frame built for the template code can continue from it.

    id is the send's pre-order number among the sends of the method's AST
    (SScript>>sendIds),
    pc the offset in the machine code right after the node: after the call
    and the discarding of its arguments for a send, or after the inlined
    code for a binary operator, which also covers its fallback send, as that
    jumps back there. depth is the operand stack depth at pc.
    After TemplateJIT>>nativize:, TemplateJIT>>resumePoints answers them.
"

Class {
	#name : #ResumePoint,
	#superclass : #Object,
	#instVars : [
		'id',
		'pc',
		'depth'
	],
	#category : #LMR
}

{ #category : #accessing }
ResumePoint >> depth [
	^depth
]

{ #category : #accessing }
ResumePoint >> id [
	^id
]

{ #category : #accessing }
ResumePoint >> id: number pc: offset depth: count [
	id := number.
	pc := offset.
	depth := count
]

{ #category : #accessing }
ResumePoint >> pc [
	^pc
]
