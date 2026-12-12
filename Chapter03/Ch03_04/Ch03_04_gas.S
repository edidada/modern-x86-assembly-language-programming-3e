//------------------------------------------------------------------------------
// Ch03_04_gas.S  --  GNU as (GAS), AT&T syntax, System V AMD64
// Auto-converted from Ch03_04_fasm.s (NASM).  Do not edit by hand.
//------------------------------------------------------------------------------

#include "ModX86Asm3eGAS.inc"
    .text
    .globl SignedMin1_a
SignedMin1_a:
    movl %esi, %eax
    cmpl %edi, %eax
    jle F1
    movl %edi, %eax
F1:
    cmpl %edx, %eax
    jle F2
    movl %edx, %eax
F2:
    ret
    .globl SignedMin2_a
SignedMin2_a:
    cmpl %esi, %edi
    cmovgl %esi, %edi
    cmpl %edx, %edi
    cmovgl %edx, %edi
    movl %edi, %eax
    ret
    .globl SignedMax1_a
SignedMax1_a:
    movl %esi, %eax
    cmpl %edi, %eax
    jge F3
    movl %edi, %eax
F3:
    cmpl %edx, %eax
    jge F4
    movl %edx, %eax
F4:
    ret
    .globl SignedMax2_a
SignedMax2_a:
    cmpl %edi, %esi
    cmovll %edi, %esi
    cmpl %edx, %esi
    cmovll %edx, %esi
    movl %esi, %eax
    ret
