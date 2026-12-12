//------------------------------------------------------------------------------
// Ch13_01_gas.S  --  GNU as (GAS), AT&T syntax, System V AMD64
// Auto-converted from Ch13_01_fasm.s (NASM).  Do not edit by hand.
//------------------------------------------------------------------------------

#include "ModX86Asm3eGAS.inc"
    .text
    .globl MathI16_avx512
MathI16_avx512:
    vmovdqa64 (%rsi), %zmm0
    vmovdqa64 (%rdx), %zmm1
    vpaddw %zmm1, %zmm0, %zmm2
    vmovdqa64 %zmm2, (%rdi)
    vpaddsw %zmm1, %zmm0, %zmm2
    vmovdqa64 %zmm2, 64(%rdi)
    vpsubw %zmm1, %zmm0, %zmm2
    vmovdqa64 %zmm2, 128(%rdi)
    vpsubsw %zmm1, %zmm0, %zmm2
    vmovdqa64 %zmm2, 192(%rdi)
    vpminsw %zmm1, %zmm0, %zmm2
    vmovdqa64 %zmm2, 256(%rdi)
    vpmaxsw %zmm1, %zmm0, %zmm2
    vmovdqa64 %zmm2, 320(%rdi)
    vzeroupper
    ret
    .globl MathI64_avx512
MathI64_avx512:
    vmovdqa64 (%rsi), %zmm16
    vmovdqa64 (%rdx), %zmm17
    vpaddq %zmm17, %zmm16, %zmm18
    vmovdqa64 %zmm18, (%rdi)
    vpsubq %zmm17, %zmm16, %zmm18
    vmovdqa64 %zmm18, 64(%rdi)
    vpmullq %zmm17, %zmm16, %zmm18
    vmovdqa64 %zmm18, 128(%rdi)
    vpsllvq %zmm17, %zmm16, %zmm18
    vmovdqa64 %zmm18, 192(%rdi)
    vpsravq %zmm17, %zmm16, %zmm18
    vmovdqa64 %zmm18, 256(%rdi)
    vpabsq %zmm16, %zmm18
    vmovdqa64 %zmm18, 320(%rdi)
    ret
