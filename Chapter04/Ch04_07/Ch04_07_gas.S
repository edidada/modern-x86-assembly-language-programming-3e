//------------------------------------------------------------------------------
// Ch04_07_gas.S  --  GNU as (GAS), AT&T syntax, System V AMD64
// Auto-converted from Ch04_07_fasm.s (NASM).  Do not edit by hand.
//------------------------------------------------------------------------------

#include "ModX86Asm3eGAS.inc"
    .text
    .globl ReverseArrayI32_a
ReverseArrayI32_a:
    xorl %eax, %eax
    testl %edx, %edx
    jle BadArg
    movl %edx, %ecx
    leaq -4(%rsi,%rcx,4), %rsi
    pushfq
    std
Loop1:
    lodsl
    movl %eax, (%rdi)
    addq $4, %rdi
    subq $1, %rcx
    jnz Loop1
    popfq
    movl $1, %eax
BadArg:
    ret
