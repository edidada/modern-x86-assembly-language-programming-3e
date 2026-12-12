//------------------------------------------------------------------------------
// Ch09_04_gas.S  --  GNU as (GAS), AT&T syntax, System V AMD64
// Auto-converted from Ch09_04_fasm.s (NASM).  Do not edit by hand.
//------------------------------------------------------------------------------

#include "ModX86Asm3eGAS.inc"
    .equ NSE, 4
    .text
    .globl CalcMeanF64_avx
CalcMeanF64_avx:
    cmpq $2, %rdx
    jb BadAr1
    testq $0x01f, %rsi
    jnz BadAr1
    movq %rdx, %r9
    vxorpd %ymm5, %ymm5, %ymm5
    leaq -8(%rsi), %r10
    cmpq $NSE, %rdx
    jb Loop2
    leaq -NSE*8(%rsi), %r10
Loop1:
    addq $NSE*8, %r10
    vaddpd (%r10), %ymm5, %ymm5
    subq $NSE, %rdx
    cmpq $NSE, %rdx
    jae Loop1
    vextractf128 $1, %ymm5, %xmm1
    vaddpd %xmm5, %xmm1, %xmm2
    vhaddpd %xmm2, %xmm2, %xmm5
    testq %rdx, %rdx
    jz CalcMN
    addq $NSE*8-8, %r10
Loop2:
    addq $8, %r10
    vaddsd (%r10), %xmm5, %xmm5
    subq $1, %rdx
    jnz Loop2
CalcMN:
    vcvtsi2sd %r9, %xmm0, %xmm0
    vdivsd %xmm0, %xmm5, %xmm1
    vmovsd %xmm1, (%rdi)
    movl $1, %eax
    vzeroupper
    ret
BadAr1:
    xorl %eax, %eax
    ret
    .globl CalcStDevF64_avx
CalcStDevF64_avx:
    cmpq $2, %rdx
    jb BadAr2
    testq $0x01f, %rsi
    jnz BadAr2
    movq %rdx, %r9
    vxorpd %ymm5, %ymm5, %ymm5
    vmovsd %xmm0, -8(%rsp)
    vbroadcastsd -8(%rsp), %ymm4
    leaq -8(%rsi), %r10
    cmpq $NSE, %rdx
    jb Loop4
    leaq -NSE*8(%rsi), %r10
Loop3:
    addq $NSE*8, %r10
    vmovapd (%r10), %ymm0
    vsubpd %ymm4, %ymm0, %ymm1
    vmulpd %ymm1, %ymm1, %ymm1
    vaddpd %ymm1, %ymm5, %ymm5
    subq $NSE, %rdx
    cmpq $NSE, %rdx
    jae Loop3
    vextractf128 $1, %ymm5, %xmm1
    vaddpd %xmm5, %xmm1, %xmm2
    vhaddpd %xmm2, %xmm2, %xmm5
    testq %rdx, %rdx
    jz CalcSD
    addq $NSE*8-8, %r10
Loop4:
    addq $8, %r10
    vmovsd (%r10), %xmm0
    vsubsd %xmm4, %xmm0, %xmm1
    vmulsd %xmm1, %xmm1, %xmm2
    vaddsd %xmm2, %xmm5, %xmm5
    subq $1, %rdx
    jnz Loop4
CalcSD:
    subq $1, %r9
    vcvtsi2sd %r9, %xmm0, %xmm0
    vdivsd %xmm0, %xmm5, %xmm1
    vsqrtsd %xmm1, %xmm2, %xmm2
    vmovsd %xmm2, (%rdi)
    movl $1, %eax
    vzeroupper
    ret
BadAr2:
    xorl %eax, %eax
    ret
