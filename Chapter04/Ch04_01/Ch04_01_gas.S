//------------------------------------------------------------------------------
// Ch04_01_gas.S  --  GNU as (GAS), AT&T syntax, System V AMD64
// Auto-converted from Ch04_01_fasm.s (NASM).  Do not edit by hand.
//------------------------------------------------------------------------------

#include "ModX86Asm3eGAS.inc"
    .text
    .globl SumElementsI32_a
SumElementsI32_a:
    xorl %eax, %eax
    subq $4, %rdi
    orq %rsi, %rsi
    jz Done
Loop1:
    addq $4, %rdi
    movslq (%rdi), %r11
    addq %r11, %rax
    subq $1, %rsi
    jnz Loop1
Done:
    ret
