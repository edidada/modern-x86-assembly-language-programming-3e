//------------------------------------------------------------------------------
// Ch08_04_gas.S  --  GNU as (GAS), AT&T syntax, System V AMD64
// Auto-converted from Ch08_04_fasm.s (NASM).  Do not edit by hand.
//------------------------------------------------------------------------------

#include "ModX86Asm3eGAS.inc"
    .text
    .globl SllU16_avx
SllU16_avx:
    vmovdqa (%rsi), %xmm0
    vmovd %edx, %xmm1
    vpsllw %xmm1, %xmm0, %xmm2
    vmovdqa %xmm2, (%rdi)
    ret
    .globl SrlU16_avx
SrlU16_avx:
    vmovdqa (%rsi), %xmm0
    vmovd %edx, %xmm1
    vpsrlw %xmm1, %xmm0, %xmm2
    vmovdqa %xmm2, (%rdi)
    ret
    .globl SraU16_avx
SraU16_avx:
    vmovdqa (%rsi), %xmm0
    vmovd %edx, %xmm1
    vpsraw %xmm1, %xmm0, %xmm2
    vmovdqa %xmm2, (%rdi)
    ret
