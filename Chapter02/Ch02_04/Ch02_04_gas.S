//------------------------------------------------------------------------------
// Ch02_04_gas.S  --  GNU as (GAS), AT&T syntax, System V AMD64
// Auto-converted from Ch02_04_fasm.s (NASM).  Do not edit by hand.
//------------------------------------------------------------------------------

#include "ModX86Asm3eGAS.inc"
    .text
    .globl AddSubI64a_a
AddSubI64a_a:
    addq %rsi, %rdi
    addq %rcx, %rdx
    subq %rdx, %rdi
    addq $7, %rdi
    movq %rdi, %rax
    ret
    .globl AddSubI64b_a
AddSubI64b_a:
    addq %rsi, %rdi
    addq %rcx, %rdx
    subq %rdx, %rdi
    movq $12345678900, %rax
    addq %rdi, %rax
    ret
