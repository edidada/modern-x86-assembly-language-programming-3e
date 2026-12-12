//------------------------------------------------------------------------------
// Ch09_01_gas.S  --  GNU as (GAS), AT&T syntax, System V AMD64
// Auto-converted from Ch09_01_fasm.s (NASM).  Do not edit by hand.
//------------------------------------------------------------------------------

#include "ModX86Asm3eGAS.inc"
    .section .rodata
F64_AbsMask:
    .quad 0x07fffffffffffffff
F32_AbsMask:
    .long 0x07fffffff
    .text
    .globl PackedMathF32_avx
PackedMathF32_avx:
    vmovaps (%rsi), %ymm0
    vmovaps (%rdx), %ymm1
    vaddps %ymm1, %ymm0, %ymm2
    vmovaps %ymm2, (%rdi)
    vsubps %ymm1, %ymm0, %ymm2
    vmovaps %ymm2, 32(%rdi)
    vmulps %ymm1, %ymm0, %ymm2
    vmovaps %ymm2, 64(%rdi)
    vdivps %ymm1, %ymm0, %ymm2
    vmovaps %ymm2, 96(%rdi)
    vminps %ymm1, %ymm0, %ymm2
    vmovaps %ymm2, 128(%rdi)
    vmaxps %ymm1, %ymm0, %ymm2
    vmovaps %ymm2, 160(%rdi)
    vsqrtps %ymm0, %ymm2
    vmovaps %ymm2, 192(%rdi)
    vbroadcastss F32_AbsMask(%rip), %ymm3
    vandps %ymm1, %ymm3, %ymm2
    vmovaps %ymm2, 224(%rdi)
    vzeroupper
    ret
    .globl PackedMathF64_avx
PackedMathF64_avx:
    vmovapd (%rsi), %ymm0
    vmovapd (%rdx), %ymm1
    vaddpd %ymm1, %ymm0, %ymm2
    vmovapd %ymm2, (%rdi)
    vsubpd %ymm1, %ymm0, %ymm2
    vmovapd %ymm2, 32(%rdi)
    vmulpd %ymm1, %ymm0, %ymm2
    vmovapd %ymm2, 64(%rdi)
    vdivpd %ymm1, %ymm0, %ymm2
    vmovapd %ymm2, 96(%rdi)
    vminpd %ymm1, %ymm0, %ymm2
    vmovapd %ymm2, 128(%rdi)
    vmaxpd %ymm1, %ymm0, %ymm2
    vmovapd %ymm2, 160(%rdi)
    vsqrtpd %ymm0, %ymm2
    vmovapd %ymm2, 192(%rdi)
    vbroadcastsd F64_AbsMask(%rip), %ymm3
    vandpd %ymm1, %ymm3, %ymm2
    vmovapd %ymm2, 224(%rdi)
    vzeroupper
    ret
