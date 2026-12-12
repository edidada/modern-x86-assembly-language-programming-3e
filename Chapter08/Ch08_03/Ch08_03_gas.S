//------------------------------------------------------------------------------
// Ch08_03_gas.S  --  GNU as (GAS), AT&T syntax, System V AMD64
// Auto-converted from Ch08_03_fasm.s (NASM).  Do not edit by hand.
//------------------------------------------------------------------------------

#include "ModX86Asm3eGAS.inc"
    .text
    .globl AndU16_avx
AndU16_avx:
    vmovdqa (%rsi), %xmm0
    vpand (%rdx), %xmm0, %xmm1
    vmovdqa %xmm1, (%rdi)
    ret
    .globl OrU16_avx
OrU16_avx:
    vmovdqa (%rsi), %xmm0
    vpor (%rdx), %xmm0, %xmm1
    vmovdqa %xmm1, (%rdi)
    ret
    .globl XorU16_avx
XorU16_avx:
    vmovdqa (%rsi), %xmm0
    vpxor (%rdx), %xmm0, %xmm1
    vmovdqa %xmm1, (%rdi)
    ret
