//------------------------------------------------------------------------------
// Ch02_05_gas.S  --  GNU as (GAS), AT&T syntax, System V AMD64
// Auto-converted from Ch02_05_fasm.s (NASM).  Do not edit by hand.
//------------------------------------------------------------------------------

#include "ModX86Asm3eGAS.inc"
    .text
    .globl MulI32_a
MulI32_a:
    movl %edx, %eax
    imull %ecx, %edx
    movl %edx, (%rdi)
    movslq %eax, %rax
    movslq %ecx, %rcx
    imulq %rcx
    movq %rax, (%rsi)
    ret
    .globl DivI32_a
DivI32_a:
    orl %ecx, %ecx
    jz InvalidDivisor
    movl %edx, %eax
    cdq
    idivl %ecx
    movl %eax, (%rdi)
    movl %edx, (%rsi)
    movl $1, %eax
    ret
InvalidDivisor:
    xorl %eax, %eax
    ret
