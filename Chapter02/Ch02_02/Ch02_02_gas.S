//------------------------------------------------------------------------------
// Ch02_02_gas.S  --  GNU as (GAS), AT&T syntax, System V AMD64
// Auto-converted from Ch02_02_fasm.s (NASM).  Do not edit by hand.
//------------------------------------------------------------------------------

#include "ModX86Asm3eGAS.inc"
    .text
    .globl BitOpsU32_a
BitOpsU32_a:
    andl %esi, %edi
    orl %edx, %edi
    xorl %ecx, %edi
    notl %edi
    movl %edi, %eax
    ret
