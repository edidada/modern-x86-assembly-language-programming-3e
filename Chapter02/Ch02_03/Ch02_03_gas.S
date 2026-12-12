//------------------------------------------------------------------------------
// Ch02_03_gas.S  --  GNU as (GAS), AT&T syntax, System V AMD64
// Auto-converted from Ch02_03_fasm.s (NASM).  Do not edit by hand.
//------------------------------------------------------------------------------

#include "ModX86Asm3eGAS.inc"
    .text
    .globl ShiftU32_a
ShiftU32_a:
    cmpl $32, %ecx
    jae BadCnt
    movl %edx, %eax
    shll %cl, %eax
    movl %eax, (%rdi)
    shrl %cl, %edx
    movl %edx, (%rsi)
    movl $1, %eax
    ret
BadCnt:
    xorl %eax, %eax
    ret
