//------------------------------------------------------------------------------
// Ch10_02_gas.S  --  GNU as (GAS), AT&T syntax, System V AMD64
// Auto-converted from Ch10_02_fasm.s (NASM).  Do not edit by hand.
//------------------------------------------------------------------------------

#include "ModX86Asm3eGAS.inc"
    .text
    .globl ZeroExtU8_U16_avx2
ZeroExtU8_U16_avx2:
    vmovdqa (%rsi), %ymm0
    vextracti128 $1, %ymm0, %xmm1
    vpmovzxbw %xmm0, %ymm2
    vpmovzxbw %xmm1, %ymm3
    vmovdqa %ymm2, (%rdi)
    vmovdqa %ymm3, 32(%rdi)
    vzeroupper
    ret
    .globl ZeroExtU8_U32_avx2
ZeroExtU8_U32_avx2:
    vmovdqa (%rsi), %ymm0
    vextracti128 $1, %ymm0, %xmm1
    vpmovzxbd %xmm0, %ymm2
    vpsrldq $8, %xmm0, %xmm0
    vpmovzxbd %xmm0, %ymm3
    vpmovzxbd %xmm1, %ymm4
    vpsrldq $8, %xmm1, %xmm1
    vpmovzxbd %xmm1, %ymm5
    vmovdqa %ymm2, (%rdi)
    vmovdqa %ymm3, 32(%rdi)
    vmovdqa %ymm4, 64(%rdi)
    vmovdqa %ymm5, 96(%rdi)
    vzeroupper
    ret
    .globl SignExtI16_I32_avx2
SignExtI16_I32_avx2:
    vmovdqa (%rsi), %ymm0
    vextracti128 $1, %ymm0, %xmm1
    vpmovsxwd %xmm0, %ymm2
    vpmovsxwd %xmm1, %ymm3
    vmovdqa %ymm2, (%rdi)
    vmovdqa %ymm3, 32(%rdi)
    vzeroupper
    ret
    .globl SignExtI16_I64_avx2
SignExtI16_I64_avx2:
    vmovdqa (%rsi), %ymm0
    vextracti128 $1, %ymm0, %xmm1
    vpmovsxwq %xmm0, %ymm2
    vpsrldq $8, %xmm0, %xmm0
    vpmovsxwq %xmm0, %ymm3
    vpmovsxwq %xmm1, %ymm4
    vpsrldq $8, %xmm1, %xmm1
    vpmovsxwq %xmm1, %ymm5
    vmovdqa %ymm2, (%rdi)
    vmovdqa %ymm3, 32(%rdi)
    vmovdqa %ymm4, 64(%rdi)
    vmovdqa %ymm5, 96(%rdi)
    vzeroupper
    ret
