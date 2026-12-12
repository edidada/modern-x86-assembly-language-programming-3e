//------------------------------------------------------------------------------
// Ch14_01_gas.S  --  GNU as (GAS), AT&T syntax, System V AMD64
// Auto-converted from Ch14_01_fasm.s (NASM).  Do not edit by hand.
//------------------------------------------------------------------------------

#include "ModX86Asm3eGAS.inc"
    .section .rodata
F64_AbsMask:
    .quad 0x07fffffffffffffff
F32_AbsMask:
    .long 0x07fffffff
    .text
    .globl PackedMathF32_avx512
PackedMathF32_avx512:
    vmovaps (%rsi), %zmm0
    vmovaps (%rdx), %zmm1
    vaddps %zmm1, %zmm0, %zmm2
    vmovaps %zmm2, (%rdi)
    vaddps {rd-sae}, %zmm1, %zmm0, %zmm2
    vmovaps %zmm2, 64(%rdi)
    vsubps %zmm1, %zmm0, %zmm2
    vmovaps %zmm2, 128(%rdi)
    vmulps %zmm1, %zmm0, %zmm2
    vmovaps %zmm2, 192(%rdi)
    vdivps %zmm1, %zmm0, %zmm2
    vmovaps %zmm2, 256(%rdi)
    vminps %zmm1, %zmm0, %zmm2
    vmovaps %zmm2, 320(%rdi)
    vmaxps %zmm1, %zmm0, %zmm2
    vmovaps %zmm2, 384(%rdi)
    vsqrtps %zmm0, %zmm2
    vmovaps %zmm2, 448(%rdi)
    vandps F32_AbsMask(%rip){1to16}, %zmm1, %zmm2
    vmovaps %zmm2, 512(%rdi)
    vzeroupper
    ret
    .globl PackedMathF64_avx512
PackedMathF64_avx512:
    vmovapd (%rsi), %zmm0
    vmovapd (%rdx), %zmm1
    vaddpd %zmm1, %zmm0, %zmm2
    vmovapd %zmm2, (%rdi)
    vsubpd %zmm1, %zmm0, %zmm2
    vmovapd %zmm2, 64(%rdi)
    vmulpd %zmm1, %zmm0, %zmm2
    vmovapd %zmm2, 128(%rdi)
    vdivpd %zmm1, %zmm0, %zmm2
    vmovapd %zmm2, 192(%rdi)
    vdivpd {ru-sae}, %zmm1, %zmm0, %zmm2
    vmovapd %zmm2, 256(%rdi)
    vminpd %zmm1, %zmm0, %zmm2
    vmovapd %zmm2, 320(%rdi)
    vmaxpd %zmm1, %zmm0, %zmm2
    vmovapd %zmm2, 384(%rdi)
    vsqrtpd %zmm0, %zmm2
    vmovapd %zmm2, 448(%rdi)
    vandpd F64_AbsMask(%rip){1to8}, %zmm1, %zmm2
    vmovapd %zmm2, 512(%rdi)
    vzeroupper
    ret
