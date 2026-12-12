//------------------------------------------------------------------------------
// Ch04_06_gas.S  --  GNU as (GAS), AT&T syntax, System V AMD64
// Auto-converted from Ch04_06_fasm.s (NASM).  Do not edit by hand.
//------------------------------------------------------------------------------

#include "ModX86Asm3eGAS.inc"
    .text
    .globl CopyArrayI32_a
CopyArrayI32_a:
    movq %rdx, %rcx
    movsl
    ret
    .globl FillArrayI64_a
FillArrayI64_a:
    movq %rsi, %rax
    movq %rdx, %rcx
    rep stosq
    ret
