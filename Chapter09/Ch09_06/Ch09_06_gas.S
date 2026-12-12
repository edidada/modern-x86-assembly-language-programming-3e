//------------------------------------------------------------------------------
// Ch09_06_gas.S  --  GNU as (GAS), AT&T syntax, System V AMD64
// Auto-converted from Ch09_06_fasm.s (NASM).  Do not edit by hand.
//------------------------------------------------------------------------------

#include "ModX86Asm3eGAS.inc"
    .equ NSE, 4
    .equ NSE2, 2
    .text
    .globl CalcColMeansF64_avx
CalcColMeansF64_avx:
    movq %rcx, %r9
    movq %rdx, %r8
    movq %rsi, %rdx
    movq %rdi, %rcx
    testq %r8, %r8
    jz Done
    testq %r9, %r9
    jz Done
    movq %rcx, %r10
    movq %rcx, %rdi
    movq %r9, %rcx
    xorl %eax, %eax
    rep stosq
    movq %rdx, %rcx
    movq %r10, %rdi
    xorq %r10, %r10
Loop1:
    cmpq %r8, %r10
    jae CalcCM
    xorq %r11, %r11
Loop2:
    cmpq %r9, %r11
    jb F1
    addq $1, %r10
    jmp Loop1
F1:
    movq %r10, %rax
    mulq %r9
    addq %r11, %rax
    leaq (%rcx,%rax,8), %rsi
    leaq (%rdi,%r11,8), %rdx
    movq %r11, %rax
    addq $NSE, %rax
    cmpq %r9, %rax
    ja F2
    vmovupd (%rdx), %ymm0
    vaddpd (%rsi), %ymm0, %ymm1
    vmovupd %ymm1, (%rdx)
    addq $NSE, %r11
    jmp Loop2
F2:
    movq %r11, %rax
    addq $NSE2, %rax
    cmpq %r9, %rax
    ja F3
    vmovupd (%rdx), %xmm0
    vaddpd (%rsi), %xmm0, %xmm1
    vmovupd %xmm1, (%rdx)
    addq $NSE2, %r11
    jmp Loop2
F3:
    vmovsd (%rdx), %xmm0
    vaddsd (%rsi), %xmm0, %xmm1
    vmovsd %xmm1, (%rdx)
    addq $1, %r11
    jmp Loop2
CalcCM:
    movq $-1, %rax
    vcvtsi2sd %r8, %xmm2, %xmm2
Loop3:
    addq $1, %rax
    vmovsd (%rdi,%rax,8), %xmm0
    vdivsd %xmm2, %xmm0, %xmm1
    vmovsd %xmm1, (%rdi,%rax,8)
    subq $1, %r9
    jnz Loop3
Done:
    vzeroupper
    ret
