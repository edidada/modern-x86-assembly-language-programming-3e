//------------------------------------------------------------------------------
// Ch04_05_gas.S  --  GNU as (GAS), AT&T syntax, System V AMD64
// Auto-converted from Ch04_05_fasm.s (NASM).  Do not edit by hand.
//------------------------------------------------------------------------------

#include "ModX86Asm3eGAS.inc"
    .text
    .globl CompareArrays_a
CompareArrays_a:
    movq $-1, %rax
    testq %rdx, %rdx
    jle Done
    movq %rdx, %rcx
    movq %rdx, %rax
    cmpsl
    jz Done
    subq %rcx, %rax
    subq $1, %rax
Done:
    ret
