//------------------------------------------------------------------------------
// Ch10_01_gas.S  --  GNU as (GAS), AT&T syntax, System V AMD64
// Auto-converted from Ch10_01_fasm.s (NASM).  Do not edit by hand.
//------------------------------------------------------------------------------

#include "ModX86Asm3eGAS.inc"
    .text
    .globl MathI16_avx2
MathI16_avx2:
    vmovdqa (%rsi), %ymm0
    vmovdqa (%rdx), %ymm1
    vpaddw %ymm1, %ymm0, %ymm2
    vmovdqa %ymm2, (%rdi)
    vpaddsw %ymm1, %ymm0, %ymm2
    vmovdqa %ymm2, 32(%rdi)
    vpsubw %ymm1, %ymm0, %ymm2
    vmovdqa %ymm2, 64(%rdi)
    vpsubsw %ymm1, %ymm0, %ymm2
    vmovdqa %ymm2, 96(%rdi)
    vpminsw %ymm1, %ymm0, %ymm2
    vmovdqa %ymm2, 128(%rdi)
    vpmaxsw %ymm1, %ymm0, %ymm2
    vmovdqa %ymm2, 160(%rdi)
    vzeroupper
    ret
    .globl MathI32_avx2
MathI32_avx2:
    vmovdqa (%rsi), %ymm0
    vmovdqa (%rdx), %ymm1
    vpaddd %ymm1, %ymm0, %ymm2
    vmovdqa %ymm2, (%rdi)
    vpsubd %ymm1, %ymm0, %ymm2
    vmovdqa %ymm2, 32(%rdi)
    vpmulld %ymm1, %ymm0, %ymm2
    vmovdqa %ymm2, 64(%rdi)
    vpsllvd %ymm1, %ymm0, %ymm2
    vmovdqa %ymm2, 96(%rdi)
    vpsravd %ymm1, %ymm0, %ymm2
    vmovdqa %ymm2, 128(%rdi)
    vpabsd %ymm0, %ymm2
    vmovdqa %ymm2, 160(%rdi)
    vzeroupper
    ret
