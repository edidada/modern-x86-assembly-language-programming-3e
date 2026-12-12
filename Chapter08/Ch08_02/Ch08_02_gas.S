//------------------------------------------------------------------------------
// Ch08_02_gas.S  --  GNU as (GAS), AT&T syntax, System V AMD64
// Auto-converted from Ch08_02_fasm.s (NASM).  Do not edit by hand.
//------------------------------------------------------------------------------

#include "ModX86Asm3eGAS.inc"
    .text
    .globl MulI16_avx
MulI16_avx:
    vmovdqa (%rsi), %xmm0
    vmovdqa (%rdx), %xmm1
    vpmullw %xmm1, %xmm0, %xmm2
    vpmulhw %xmm1, %xmm0, %xmm3
    vpunpcklwd %xmm3, %xmm2, %xmm4
    vpunpckhwd %xmm3, %xmm2, %xmm5
    vmovdqa %xmm4, (%rdi)
    vmovdqa %xmm5, 16(%rdi)
    ret
    .globl MulI32a_avx
MulI32a_avx:
    vmovdqa (%rsi), %xmm0
    vmovdqa (%rdx), %xmm1
    vpmulld %xmm1, %xmm0, %xmm2
    vmovdqa %xmm2, (%rdi)
    ret
    .globl MulI32b_avx
MulI32b_avx:
    vmovdqa (%rsi), %xmm0
    vmovdqa (%rdx), %xmm1
    vpmuldq %xmm1, %xmm0, %xmm2
    vpsrldq $4, %xmm0, %xmm3
    vpsrldq $4, %xmm1, %xmm4
    vpmuldq %xmm4, %xmm3, %xmm5
    vpextrq $0, %xmm2, (%rdi)
    vpextrq $0, %xmm5, 8(%rdi)
    vpextrq $1, %xmm2, 16(%rdi)
    vpextrq $1, %xmm5, 24(%rdi)
    ret
