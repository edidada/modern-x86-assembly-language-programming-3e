//------------------------------------------------------------------------------
// Ch04_02_gas.S  --  GNU as (GAS), AT&T syntax, System V AMD64
// Auto-converted from Ch04_02_fasm.s (NASM).  Do not edit by hand.
//------------------------------------------------------------------------------

#include "ModX86Asm3eGAS.inc"
    .text
    .globl CalcArrayVals_a
CalcArrayVals_a:
    orq %rcx, %rcx
    jz Done
    movq %rdx, %r8
    movq $-8, %r11
Loop1:
    addq $8, %r11
    movq (%rsi,%r11), %rax
    imulq $25, %rax, %rax
    movq (%r8,%r11), %r9
    addq $10, %r9
    cqo
    idivq %r9
    movq %rax, (%rdi,%r11)
    subq $1, %rcx
    jnz Loop1
Done:
    ret
