//------------------------------------------------------------------------------
// Ch05_07_gas.S  --  GNU as (GAS), AT&T syntax, System V AMD64
// Auto-converted from Ch05_07_fasm.s (NASM).  Do not edit by hand.
//------------------------------------------------------------------------------

#include "ModX86Asm3eGAS.inc"
    .text
    .globl CalcMeanF64_avx
CalcMeanF64_avx:
    cmpq $1, %rdx
    jbe BadAr1
    subq $8, %rsi
    vxorpd %xmm0, %xmm0, %xmm0
    vcvtsi2sd %rdx, %xmm1, %xmm1
Loop1:
    addq $8, %rsi
    vaddsd (%rsi), %xmm0, %xmm0
    subq $1, %rdx
    jnz Loop1
    vdivsd %xmm1, %xmm0, %xmm1
    vmovsd %xmm1, (%rdi)
    movl $1, %eax
    ret
BadAr1:
    xorl %eax, %eax
    ret
    .globl CalcStDevF64_avx
CalcStDevF64_avx:
    cmpq $1, %rdx
    jbe BadAr2
    subq $8, %rsi
    movq %rdx, %r9
    subq $1, %r9
    vcvtsi2sd %r9, %xmm4, %xmm4
    vmovsd %xmm0, %xmm0, %xmm3
    vxorpd %xmm0, %xmm0, %xmm0
Loop2:
    addq $8, %rsi
    vmovsd (%rsi), %xmm1
    vsubsd %xmm3, %xmm1, %xmm2
    vmulsd %xmm2, %xmm2, %xmm2
    vaddsd %xmm2, %xmm0, %xmm0
    subq $1, %rdx
    jnz Loop2
    vdivsd %xmm4, %xmm0, %xmm0
    vsqrtsd %xmm0, %xmm0, %xmm0
    vmovsd %xmm0, (%rdi)
    movl $1, %eax
    ret
BadAr2:
    xorl %eax, %eax
    ret
