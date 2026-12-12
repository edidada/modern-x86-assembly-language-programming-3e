//------------------------------------------------------------------------------
// Ch05_01_gas.S  --  GNU as (GAS), AT&T syntax, System V AMD64
// Auto-converted from Ch05_01_fasm.s (NASM).  Do not edit by hand.
//------------------------------------------------------------------------------

#include "ModX86Asm3eGAS.inc"
    .section .rodata
F32_ScaleFtoC:
    .float 0.55555556
F32_ScaleCtoF:
    .float 1.8
F32_32p0:
    .float 32.0
    .text
    .globl ConvertFtoC_avx
ConvertFtoC_avx:
    vmovss F32_32p0(%rip), %xmm1
    vsubss %xmm1, %xmm0, %xmm2
    vmovss F32_ScaleFtoC(%rip), %xmm1
    vmulss %xmm1, %xmm2, %xmm0
    ret
    .globl ConvertCtoF_avx
ConvertCtoF_avx:
    vmulss F32_ScaleCtoF(%rip), %xmm0, %xmm0
    vaddss F32_32p0(%rip), %xmm0, %xmm0
    ret
