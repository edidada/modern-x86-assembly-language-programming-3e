//------------------------------------------------------------------------------
// Ch11_04_gas.S  --  GNU as (GAS), AT&T syntax, System V AMD64
// Auto-converted from Ch11_04_fasm.s (NASM).  Do not edit by hand.
//------------------------------------------------------------------------------

#include "ModX86Asm3eGAS.inc"
    .text
    .globl MatrixMul4x4F32a_avx2
MatrixMul4x4F32a_avx2:
    vmovaps (%rdx), %ymm0
    vextractf128 $1, %ymm0, %xmm1
    vmovaps 32(%rdx), %ymm2
    vextractf128 $1, %ymm2, %xmm3
    vbroadcastss 0(%rsi), %xmm5
    vmulps %xmm0, %xmm5, %xmm4
    vbroadcastss 0+4(%rsi), %xmm5
    vfmadd231ps %xmm1, %xmm5, %xmm4
    vbroadcastss 0+8(%rsi), %xmm5
    vfmadd231ps %xmm2, %xmm5, %xmm4
    vbroadcastss 0+12(%rsi), %xmm5
    vfmadd231ps %xmm3, %xmm5, %xmm4
    vmovaps %xmm4, 0(%rdi)
    vbroadcastss 16(%rsi), %xmm5
    vmulps %xmm0, %xmm5, %xmm4
    vbroadcastss 16+4(%rsi), %xmm5
    vfmadd231ps %xmm1, %xmm5, %xmm4
    vbroadcastss 16+8(%rsi), %xmm5
    vfmadd231ps %xmm2, %xmm5, %xmm4
    vbroadcastss 16+12(%rsi), %xmm5
    vfmadd231ps %xmm3, %xmm5, %xmm4
    vmovaps %xmm4, 16(%rdi)
    vbroadcastss 32(%rsi), %xmm5
    vmulps %xmm0, %xmm5, %xmm4
    vbroadcastss 32+4(%rsi), %xmm5
    vfmadd231ps %xmm1, %xmm5, %xmm4
    vbroadcastss 32+8(%rsi), %xmm5
    vfmadd231ps %xmm2, %xmm5, %xmm4
    vbroadcastss 32+12(%rsi), %xmm5
    vfmadd231ps %xmm3, %xmm5, %xmm4
    vmovaps %xmm4, 32(%rdi)
    vbroadcastss 48(%rsi), %xmm5
    vmulps %xmm0, %xmm5, %xmm4
    vbroadcastss 48+4(%rsi), %xmm5
    vfmadd231ps %xmm1, %xmm5, %xmm4
    vbroadcastss 48+8(%rsi), %xmm5
    vfmadd231ps %xmm2, %xmm5, %xmm4
    vbroadcastss 48+12(%rsi), %xmm5
    vfmadd231ps %xmm3, %xmm5, %xmm4
    vmovaps %xmm4, 48(%rdi)
    vzeroupper
    ret
    .globl MatrixMul4x4F32b_avx2
MatrixMul4x4F32b_avx2:
    vmovaps (%rdx), %ymm0
    vextractf128 $1, %ymm0, %xmm1
    vmovaps 32(%rdx), %ymm2
    vextractf128 $1, %ymm2, %xmm3
    vbroadcastss 0(%rsi), %xmm5
    vmulps %xmm0, %xmm5, %xmm4
    vbroadcastss 0+4(%rsi), %xmm5
    vmulps %xmm1, %xmm5, %xmm5
    vaddps %xmm4, %xmm5, %xmm4
    vbroadcastss 0+8(%rsi), %xmm5
    vmulps %xmm2, %xmm5, %xmm5
    vaddps %xmm4, %xmm5, %xmm4
    vbroadcastss 0+12(%rsi), %xmm5
    vmulps %xmm3, %xmm5, %xmm5
    vaddps %xmm4, %xmm5, %xmm4
    vmovaps %xmm4, 0(%rdi)
    vbroadcastss 16(%rsi), %xmm5
    vmulps %xmm0, %xmm5, %xmm4
    vbroadcastss 16+4(%rsi), %xmm5
    vmulps %xmm1, %xmm5, %xmm5
    vaddps %xmm4, %xmm5, %xmm4
    vbroadcastss 16+8(%rsi), %xmm5
    vmulps %xmm2, %xmm5, %xmm5
    vaddps %xmm4, %xmm5, %xmm4
    vbroadcastss 16+12(%rsi), %xmm5
    vmulps %xmm3, %xmm5, %xmm5
    vaddps %xmm4, %xmm5, %xmm4
    vmovaps %xmm4, 16(%rdi)
    vbroadcastss 32(%rsi), %xmm5
    vmulps %xmm0, %xmm5, %xmm4
    vbroadcastss 32+4(%rsi), %xmm5
    vmulps %xmm1, %xmm5, %xmm5
    vaddps %xmm4, %xmm5, %xmm4
    vbroadcastss 32+8(%rsi), %xmm5
    vmulps %xmm2, %xmm5, %xmm5
    vaddps %xmm4, %xmm5, %xmm4
    vbroadcastss 32+12(%rsi), %xmm5
    vmulps %xmm3, %xmm5, %xmm5
    vaddps %xmm4, %xmm5, %xmm4
    vmovaps %xmm4, 32(%rdi)
    vbroadcastss 48(%rsi), %xmm5
    vmulps %xmm0, %xmm5, %xmm4
    vbroadcastss 48+4(%rsi), %xmm5
    vmulps %xmm1, %xmm5, %xmm5
    vaddps %xmm4, %xmm5, %xmm4
    vbroadcastss 48+8(%rsi), %xmm5
    vmulps %xmm2, %xmm5, %xmm5
    vaddps %xmm4, %xmm5, %xmm4
    vbroadcastss 48+12(%rsi), %xmm5
    vmulps %xmm3, %xmm5, %xmm5
    vaddps %xmm4, %xmm5, %xmm4
    vmovaps %xmm4, 48(%rdi)
    vzeroupper
    ret
