//------------------------------------------------------------------------------
// Ch05_02_gas.S  --  GNU as (GAS), AT&T syntax, System V AMD64
// Auto-converted from Ch05_02_fasm.s (NASM).  Do not edit by hand.
//------------------------------------------------------------------------------

#include "ModX86Asm3eGAS.inc"
    .section .rodata
F32_3p0:
    .float 3.0
    .text
    .extern g_F32_PI
    .globl CalcConeVolSA_avx
CalcConeVolSA_avx:
    vmulss %xmm0, %xmm0, %xmm2
    vmulss g_F32_PI(%rip), %xmm2, %xmm3
    vmulss %xmm1, %xmm3, %xmm4
    vdivss F32_3p0(%rip), %xmm4, %xmm5
    vmovss %xmm5, (%rdi)
    vmulss %xmm1, %xmm1, %xmm3
    vaddss %xmm3, %xmm2, %xmm4
    vsqrtss %xmm4, %xmm4, %xmm5
    vaddss %xmm5, %xmm0, %xmm5
    vmulss g_F32_PI(%rip), %xmm0, %xmm2
    vmulss %xmm5, %xmm2, %xmm5
    vmovss %xmm5, (%rsi)
    ret
