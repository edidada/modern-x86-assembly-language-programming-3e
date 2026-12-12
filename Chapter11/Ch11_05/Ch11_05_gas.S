//------------------------------------------------------------------------------
// Ch11_05_gas.S  --  GNU as (GAS), AT&T syntax, System V AMD64
// Auto-converted from Ch11_05_fasm.s (NASM).  Do not edit by hand.
//------------------------------------------------------------------------------

#include "ModX86Asm3eGAS.inc"
    .text
    .globl MatrixMul4x4F64a_avx2
MatrixMul4x4F64a_avx2:
    vmovapd (%rdx), %ymm0
    vmovapd 32(%rdx), %ymm1
    vmovapd 64(%rdx), %ymm2
    vmovapd 96(%rdx), %ymm3
    vbroadcastsd 0(%rsi), %ymm5
    vmulpd %ymm0, %ymm5, %ymm4
    vbroadcastsd 0+8(%rsi), %ymm5
    vfmadd231pd %ymm1, %ymm5, %ymm4
    vbroadcastsd 0+16(%rsi), %ymm5
    vfmadd231pd %ymm2, %ymm5, %ymm4
    vbroadcastsd 0+24(%rsi), %ymm5
    vfmadd231pd %ymm3, %ymm5, %ymm4
    vmovapd %ymm4, 0(%rdi)
    vbroadcastsd 32(%rsi), %ymm5
    vmulpd %ymm0, %ymm5, %ymm4
    vbroadcastsd 32+8(%rsi), %ymm5
    vfmadd231pd %ymm1, %ymm5, %ymm4
    vbroadcastsd 32+16(%rsi), %ymm5
    vfmadd231pd %ymm2, %ymm5, %ymm4
    vbroadcastsd 32+24(%rsi), %ymm5
    vfmadd231pd %ymm3, %ymm5, %ymm4
    vmovapd %ymm4, 32(%rdi)
    vbroadcastsd 64(%rsi), %ymm5
    vmulpd %ymm0, %ymm5, %ymm4
    vbroadcastsd 64+8(%rsi), %ymm5
    vfmadd231pd %ymm1, %ymm5, %ymm4
    vbroadcastsd 64+16(%rsi), %ymm5
    vfmadd231pd %ymm2, %ymm5, %ymm4
    vbroadcastsd 64+24(%rsi), %ymm5
    vfmadd231pd %ymm3, %ymm5, %ymm4
    vmovapd %ymm4, 64(%rdi)
    vbroadcastsd 96(%rsi), %ymm5
    vmulpd %ymm0, %ymm5, %ymm4
    vbroadcastsd 96+8(%rsi), %ymm5
    vfmadd231pd %ymm1, %ymm5, %ymm4
    vbroadcastsd 96+16(%rsi), %ymm5
    vfmadd231pd %ymm2, %ymm5, %ymm4
    vbroadcastsd 96+24(%rsi), %ymm5
    vfmadd231pd %ymm3, %ymm5, %ymm4
    vmovapd %ymm4, 96(%rdi)
    vzeroupper
    ret
    .globl MatrixMul4x4F64b_avx2
MatrixMul4x4F64b_avx2:
    vmovapd (%rdx), %ymm0
    vmovapd 32(%rdx), %ymm1
    vmovapd 64(%rdx), %ymm2
    vmovapd 96(%rdx), %ymm3
    vbroadcastsd 0(%rsi), %ymm5
    vmulpd %ymm0, %ymm5, %ymm4
    vbroadcastsd 0+8(%rsi), %ymm5
    vmulpd %ymm1, %ymm5, %ymm5
    vaddpd %ymm4, %ymm5, %ymm4
    vbroadcastsd 0+16(%rsi), %ymm5
    vmulpd %ymm2, %ymm5, %ymm5
    vaddpd %ymm4, %ymm5, %ymm4
    vbroadcastsd 0+24(%rsi), %ymm5
    vmulpd %ymm3, %ymm5, %ymm5
    vaddpd %ymm4, %ymm5, %ymm4
    vmovapd %ymm4, 0(%rdi)
    vbroadcastsd 32(%rsi), %ymm5
    vmulpd %ymm0, %ymm5, %ymm4
    vbroadcastsd 32+8(%rsi), %ymm5
    vmulpd %ymm1, %ymm5, %ymm5
    vaddpd %ymm4, %ymm5, %ymm4
    vbroadcastsd 32+16(%rsi), %ymm5
    vmulpd %ymm2, %ymm5, %ymm5
    vaddpd %ymm4, %ymm5, %ymm4
    vbroadcastsd 32+24(%rsi), %ymm5
    vmulpd %ymm3, %ymm5, %ymm5
    vaddpd %ymm4, %ymm5, %ymm4
    vmovapd %ymm4, 32(%rdi)
    vbroadcastsd 64(%rsi), %ymm5
    vmulpd %ymm0, %ymm5, %ymm4
    vbroadcastsd 64+8(%rsi), %ymm5
    vmulpd %ymm1, %ymm5, %ymm5
    vaddpd %ymm4, %ymm5, %ymm4
    vbroadcastsd 64+16(%rsi), %ymm5
    vmulpd %ymm2, %ymm5, %ymm5
    vaddpd %ymm4, %ymm5, %ymm4
    vbroadcastsd 64+24(%rsi), %ymm5
    vmulpd %ymm3, %ymm5, %ymm5
    vaddpd %ymm4, %ymm5, %ymm4
    vmovapd %ymm4, 64(%rdi)
    vbroadcastsd 96(%rsi), %ymm5
    vmulpd %ymm0, %ymm5, %ymm4
    vbroadcastsd 96+8(%rsi), %ymm5
    vmulpd %ymm1, %ymm5, %ymm5
    vaddpd %ymm4, %ymm5, %ymm4
    vbroadcastsd 96+16(%rsi), %ymm5
    vmulpd %ymm2, %ymm5, %ymm5
    vaddpd %ymm4, %ymm5, %ymm4
    vbroadcastsd 96+24(%rsi), %ymm5
    vmulpd %ymm3, %ymm5, %ymm5
    vaddpd %ymm4, %ymm5, %ymm4
    vmovapd %ymm4, 96(%rdi)
    vzeroupper
    ret
