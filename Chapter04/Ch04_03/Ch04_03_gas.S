//------------------------------------------------------------------------------
// Ch04_03_gas.S  --  GNU as (GAS), AT&T syntax, System V AMD64
// Auto-converted from Ch04_03_fasm.s (NASM).  Do not edit by hand.
//------------------------------------------------------------------------------

#include "ModX86Asm3eGAS.inc"
    .text
    .globl CalcMat2dSquares_a
CalcMat2dSquares_a:
    testq %rdx, %rdx
    jz InvalidSize
    testq %rcx, %rcx
    jz InvalidSize
    xorq %r8, %r8
Loop1:
    xorq %r9, %r9
Loop2:
    movq %r9, %rax
    imulq %rdx, %rax
    addq %r8, %rax
    movl (%rsi,%rax,4), %r10d
    imull %r10d, %r10d
    movq %r8, %rax
    imulq %rcx, %rax
    addq %r9, %rax
    movl %r10d, (%rdi,%rax,4)
    addq $1, %r9
    cmpq %rcx, %r9
    jb Loop2
    addq $1, %r8
    cmpq %rdx, %r8
    jb Loop1
InvalidSize:
    ret
