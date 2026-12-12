//------------------------------------------------------------------------------
// Ch05_03_gas.S  --  GNU as (GAS), AT&T syntax, System V AMD64
// Auto-converted from Ch05_03_fasm.s (NASM).  Do not edit by hand.
//------------------------------------------------------------------------------

#include "ModX86Asm3eGAS.inc"
    .section .rodata
F64_3p0:
    .double 3.0
F64_4p0:
    .double 4.0
    .text
    .extern g_F64_PI
    .globl CalcSphereVolSA_avx
CalcSphereVolSA_avx:
    vmulsd %xmm0, %xmm0, %xmm1
    vmulsd g_F64_PI(%rip), %xmm1, %xmm3
    vmulsd F64_4p0(%rip), %xmm3, %xmm4
    vmovsd %xmm4, (%rsi)
    vmulsd %xmm0, %xmm4, %xmm5
    vdivsd F64_3p0(%rip), %xmm5, %xmm5
    vmovsd %xmm5, (%rdi)
    ret
