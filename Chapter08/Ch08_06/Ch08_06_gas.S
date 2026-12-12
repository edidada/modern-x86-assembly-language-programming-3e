//------------------------------------------------------------------------------
// Ch08_06_gas.S  --  GNU as (GAS), AT&T syntax, System V AMD64
// Auto-converted from Ch08_06_fasm.s (NASM).  Do not edit by hand.
//------------------------------------------------------------------------------

#include "ModX86Asm3eGAS.inc"
    .equ NSE, 64
    .text
    .globl CalcMeanU8_avx
CalcMeanU8_avx:
    testl %ecx, %ecx
    jz BadArg
    testl $0x3f, %ecx
    jnz BadArg
    testq $0x0f, %rdx
    jnz BadArg
    vpxor %xmm5, %xmm5, %xmm5
    vpxor %xmm15, %xmm15, %xmm15
    movl %ecx, %r10d
    subq $NSE, %rdx
Loop1:
    addq $NSE, %rdx
    vpxor %xmm0, %xmm0, %xmm0
    vpxor %xmm1, %xmm1, %xmm1
    vmovdqa (%rdx), %xmm2
    vpunpcklbw %xmm15, %xmm2, %xmm3
    vpaddw %xmm3, %xmm0, %xmm0
    vpunpckhbw %xmm15, %xmm2, %xmm4
    vpaddw %xmm4, %xmm1, %xmm1
    vmovdqa 16(%rdx), %xmm2
    vpunpcklbw %xmm15, %xmm2, %xmm3
    vpaddw %xmm3, %xmm0, %xmm0
    vpunpckhbw %xmm15, %xmm2, %xmm4
    vpaddw %xmm4, %xmm1, %xmm1
    vmovdqa 32(%rdx), %xmm2
    vpunpcklbw %xmm15, %xmm2, %xmm3
    vpaddw %xmm3, %xmm0, %xmm0
    vpunpckhbw %xmm15, %xmm2, %xmm4
    vpaddw %xmm4, %xmm1, %xmm1
    vmovdqa 48(%rdx), %xmm2
    vpunpcklbw %xmm15, %xmm2, %xmm3
    vpaddw %xmm3, %xmm0, %xmm0
    vpunpckhbw %xmm15, %xmm2, %xmm4
    vpaddw %xmm4, %xmm1, %xmm1
    vpaddw %xmm1, %xmm0, %xmm0
    vpunpcklwd %xmm15, %xmm0, %xmm1
    vpunpckhwd %xmm15, %xmm0, %xmm2
    vpaddd %xmm2, %xmm1, %xmm3
    vpunpckldq %xmm15, %xmm3, %xmm0
    vpunpckhdq %xmm15, %xmm3, %xmm1
    vpaddq %xmm0, %xmm5, %xmm5
    vpaddq %xmm1, %xmm5, %xmm5
    subl $NSE, %r10d
    jnz Loop1
    vpextrq $0, %xmm5, %rax
    vpextrq $1, %xmm5, %r10
    addq %r10, %rax
    movq %rax, (%rsi)
    vcvtsi2sd %rax, %xmm0, %xmm0
    vcvtsi2sd %ecx, %xmm1, %xmm1
    vdivsd %xmm1, %xmm0, %xmm2
    vmovsd %xmm2, (%rdi)
    movl $1, %eax
    ret
BadArg:
    xorl %eax, %eax
    ret
