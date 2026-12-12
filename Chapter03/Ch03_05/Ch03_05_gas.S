//------------------------------------------------------------------------------
// Ch03_05_gas.S  --  GNU as (GAS), AT&T syntax, System V AMD64
// Auto-converted from Ch03_05_fasm.s (NASM).  Do not edit by hand.
//------------------------------------------------------------------------------

#include "ModX86Asm3eGAS.inc"
    .text
    .extern g_ValMax
    .globl CalcSumCubes_a
CalcSumCubes_a:
    testq %rsi, %rsi
    jle BadArg
    cmpq g_ValMax(%rip), %rsi
    jg BadArg
    xorq %r10, %r10
    xorl %eax, %eax
Loop1:
    addq $1, %r10
    movq %r10, %r11
    imulq %r11, %r11
    imulq %r10, %r11
    addq %r11, %rax
    cmpq %rsi, %r10
    jl Loop1
Done:
    movq %rax, (%rdi)
    movl $1, %eax
    ret
BadArg:
    movq $0, (%rdi)
    xorl %eax, %eax
    ret
