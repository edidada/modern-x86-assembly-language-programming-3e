//------------------------------------------------------------------------------
// Ch03_01_gas.S  --  GNU as (GAS), AT&T syntax, System V AMD64
// Auto-converted from Ch03_01_fasm.s (NASM).  Do not edit by hand.
//------------------------------------------------------------------------------

#include "ModX86Asm3eGAS.inc"
    .text
    .globl SumValsI32_a
SumValsI32_a:
    addl %esi, %edi
    addl %ecx, %edx
    addl %edx, %edi
    addl %r9d, %r8d
    movl 8(%rsp), %eax
    addl 16(%rsp), %eax
    addl %r8d, %eax
    addl %edi, %eax
    ret
    .globl MulValsU64_a
MulValsU64_a:
    movq %rdx, %r10
    movq %rdi, %rax
    mulq %rsi
    mulq %r10
    mulq %rcx
    mulq %r8
    mulq %r9
    mulq 8(%rsp)
    mulq 16(%rsp)
    ret
