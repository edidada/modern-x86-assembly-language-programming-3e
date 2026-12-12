//------------------------------------------------------------------------------
// Ch13_02_gas.S  --  GNU as (GAS), AT&T syntax, System V AMD64
// Auto-converted from Ch13_02_fasm.s (NASM).  Do not edit by hand.
//------------------------------------------------------------------------------

#include "ModX86Asm3eGAS.inc"
#include "cmpequ_int_gas.inc"
    .text
    .globl MaskOpI64a_avx512
MaskOpI64a_avx512:
    vmovdqa64 (%rdx), %zmm0
    vmovdqa64 (%rcx), %zmm1
    kmovb %esi, %k1
    vpaddq %zmm1, %zmm0, %zmm2{%k1}{z}
    vmovdqa64 %zmm2, (%rdi)
    vpsubq %zmm1, %zmm0, %zmm2{%k1}{z}
    vmovdqa64 %zmm2, 64(%rdi)
    vpmullq %zmm1, %zmm0, %zmm2{%k1}{z}
    vmovdqa64 %zmm2, 128(%rdi)
    vpsllvq %zmm1, %zmm0, %zmm2{%k1}{z}
    vmovdqa64 %zmm2, 192(%rdi)
    vpsravq %zmm1, %zmm0, %zmm2{%k1}{z}
    vmovdqa64 %zmm2, 256(%rdi)
    vzeroupper
    ret
    .globl MaskOpI64b_avx512
MaskOpI64b_avx512:
    vmovdqa64 (%rdx), %zmm0
    vmovdqa64 (%rcx), %zmm1
    vmovdqa64 (%r8), %zmm2
    kmovb %esi, %k1
    vpaddq %zmm2, %zmm1, %zmm0{%k1}
    vmovdqa64 %zmm0, (%rdi)
    vpsubq %zmm2, %zmm1, %zmm0{%k1}
    vmovdqa64 %zmm0, 64(%rdi)
    vpmullq %zmm2, %zmm1, %zmm0{%k1}
    vmovdqa64 %zmm0, 128(%rdi)
    vpsllvq %zmm2, %zmm1, %zmm0{%k1}
    vmovdqa64 %zmm0, 192(%rdi)
    vpsravq %zmm2, %zmm1, %zmm0{%k1}
    vmovdqa64 %zmm0, 256(%rdi)
    vzeroupper
    ret
    .globl MaskOpI64c_avx512
MaskOpI64c_avx512:
    vmovdqa64 (%rsi), %zmm0
    vpbroadcastq %rdx, %zmm1
    vpbroadcastq %rcx, %zmm2
    vpcmpq $CMP_GE, %zmm1, %zmm0, %k1
    vpaddq %zmm2, %zmm0, %zmm0{%k1}
    vmovdqa64 %zmm0, (%rdi)
    vzeroupper
    ret
