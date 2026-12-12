//------------------------------------------------------------------------------
// Ch02_01_gas.S  --  GNU as (GAS), AT&T syntax, System V AMD64
// Auto-converted from Ch02_01_fasm.s (NASM).  Do not edit by hand.
//------------------------------------------------------------------------------

#include "ModX86Asm3eGAS.inc"
    .text
    .globl AddSubI32_a
AddSubI32_a:
    addl %esi, %edi
    addl %ecx, %edx
    subl %edx, %edi
    addl $7, %edi
    movl %edi, %eax
    ret
