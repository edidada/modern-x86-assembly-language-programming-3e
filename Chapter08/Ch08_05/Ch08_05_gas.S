//------------------------------------------------------------------------------
// Ch08_05_gas.S  --  GNU as (GAS), AT&T syntax, System V AMD64
// Auto-converted from Ch08_05_fasm.s (NASM).  Do not edit by hand.
//------------------------------------------------------------------------------

#include "ModX86Asm3eGAS.inc"
    .equ NSE, 16
    .text
    .globl CalcMinMaxU8_avx
CalcMinMaxU8_avx:
    testq %rcx, %rcx
    jz BadArg
    testq $0x0f, %rcx
    jnz BadArg
    testq $0x0f, %rdx
    jnz BadArg
    vpcmpeqb %xmm4, %xmm4, %xmm4
    vpxor %xmm5, %xmm5, %xmm5
    subq $NSE, %rdx
Loop1:
    addq $NSE, %rdx
    vmovdqa (%rdx), %xmm0
    vpminub %xmm0, %xmm4, %xmm4
    vpmaxub %xmm0, %xmm5, %xmm5
    subq $NSE, %rcx
    jnz Loop1
    vpsrldq $8, %xmm4, %xmm0
    vpminub %xmm4, %xmm0, %xmm0
    vpsrldq $4, %xmm0, %xmm1
    vpminub %xmm1, %xmm0, %xmm1
    vpsrldq $2, %xmm1, %xmm2
    vpminub %xmm1, %xmm2, %xmm2
    vpsrldq $1, %xmm2, %xmm3
    vpminub %xmm2, %xmm3, %xmm3
    vpextrb $0, %xmm3, (%rdi)
    vpsrldq $8, %xmm5, %xmm0
    vpmaxub %xmm5, %xmm0, %xmm0
    vpsrldq $4, %xmm0, %xmm1
    vpmaxub %xmm1, %xmm0, %xmm1
    vpsrldq $2, %xmm1, %xmm2
    vpmaxub %xmm1, %xmm2, %xmm2
    vpsrldq $1, %xmm2, %xmm3
    vpmaxub %xmm2, %xmm3, %xmm3
    vpextrb $0, %xmm3, (%rsi)
    movl $1, %eax
    ret
BadArg:
    xorl %eax, %eax
    ret
