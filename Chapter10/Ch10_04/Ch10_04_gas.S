//------------------------------------------------------------------------------
// Ch10_04_gas.S  --  GNU as (GAS), AT&T syntax, System V AMD64
// Auto-converted from Ch10_04_fasm.s (NASM).  Do not edit by hand.
//------------------------------------------------------------------------------

#include "ModX86Asm3eGAS.inc"
    .section .rodata
F32_0p5:
    .float 0.5
F32_255p0:
    .float 255.0
I32_0xff:
    .long 0x0ff
    .equ NSE, 8
    .text
    .globl ConvertRgbToGs_avx2
ConvertRgbToGs_avx2:
    testq %rdx, %rdx
    jz Done
    testq $0x07, %rdx
    jnz Done
    testq $0x1f, %rsi
    jnz Done
    testq $0x1f, %rdi
    jnz Done
    vxorps %xmm0, %xmm0, %xmm0
    vmovss (%rcx), %xmm13
    vcomiss %xmm0, %xmm13
    jb Done
    vmovss 4(%rcx), %xmm14
    vcomiss %xmm0, %xmm14
    jb Done
    vmovss 8(%rcx), %xmm15
    vcomiss %xmm0, %xmm15
    jb Done
    vbroadcastss F32_0p5(%rip), %ymm4
    vbroadcastss F32_255p0(%rip), %ymm5
    vpbroadcastd I32_0xff(%rip), %ymm12
    vbroadcastss %xmm13, %ymm13
    vbroadcastss %xmm14, %ymm14
    vbroadcastss %xmm15, %ymm15
    movq $-NSE, %rax
Loop1:
    addq $NSE, %rax
    vmovdqa (%rsi,%rax,4), %ymm0
    vpand %ymm12, %ymm0, %ymm1
    vpsrld $8, %ymm0, %ymm0
    vpand %ymm12, %ymm0, %ymm2
    vpsrld $8, %ymm0, %ymm0
    vpand %ymm12, %ymm0, %ymm3
    vcvtdq2ps %ymm1, %ymm1
    vcvtdq2ps %ymm2, %ymm2
    vcvtdq2ps %ymm3, %ymm3
    vmulps %ymm13, %ymm1, %ymm1
    vmulps %ymm14, %ymm2, %ymm2
    vmulps %ymm15, %ymm3, %ymm3
    vaddps %ymm2, %ymm1, %ymm0
    vaddps %ymm4, %ymm3, %ymm1
    vaddps %ymm1, %ymm0, %ymm0
    vminps %ymm5, %ymm0, %ymm1
    vcvtps2dq %ymm1, %ymm0
    vpackusdw %ymm0, %ymm0, %ymm1
    vpermq $0x88, %ymm1, %ymm2
    vpackuswb %ymm2, %ymm2, %ymm3
    vmovq %xmm3, (%rdi,%rax)
    subq $NSE, %rdx
    jnz Loop1
Done:
    vzeroupper
    ret
