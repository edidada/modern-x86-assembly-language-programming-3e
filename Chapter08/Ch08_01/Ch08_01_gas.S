//------------------------------------------------------------------------------
// Ch08_01_gas.S  --  GNU as (GAS), AT&T syntax, System V AMD64
// Auto-converted from Ch08_01_fasm.s (NASM).  Do not edit by hand.
//------------------------------------------------------------------------------

#include "ModX86Asm3eGAS.inc"
    .text
    .globl AddI16_avx
AddI16_avx:
    vmovdqa (%rdx), %xmm0
    vmovdqa (%rcx), %xmm1
    vpaddw %xmm1, %xmm0, %xmm2
    vpaddsw %xmm1, %xmm0, %xmm3
    vmovdqa %xmm2, (%rdi)
    vmovdqa %xmm3, (%rsi)
    ret
    .globl SubI16_avx
SubI16_avx:
    vmovdqa (%rdx), %xmm0
    vmovdqa (%rcx), %xmm1
    vpsubw %xmm1, %xmm0, %xmm2
    vpsubsw %xmm1, %xmm0, %xmm3
    vmovdqa %xmm2, (%rdi)
    vmovdqa %xmm3, (%rsi)
    ret
