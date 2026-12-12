//------------------------------------------------------------------------------
// Ch15_03_gas.S  --  GNU as (GAS), AT&T syntax, System V AMD64
// Auto-converted from Ch15_03_fasm.s (NASM).  Do not edit by hand.
//------------------------------------------------------------------------------

#include "ModX86Asm3eGAS.inc"
    .equ NSE, 16
    .equ NSE2, 8
    .equ NSE3, 4
    .equ KS, 5
    .equ KS2, 2
    .equ SF, 4
    .text
    .globl Convolve1D_Ks5_F32_avx512
Convolve1D_Ks5_F32_avx512:
    movq %rcx, %r9
    movq %rdx, %r8
    movq %rsi, %rdx
    movq %rdi, %rcx
    cmpq $KS, %r9
    jl BadArg
    movq $KS2, %rax
    movq %r9, %r10
    subq $KS2, %r10
    vbroadcastss (%r8), %zmm0
    vbroadcastss 4(%r8), %zmm1
    vbroadcastss 8(%r8), %zmm2
    vbroadcastss 12(%r8), %zmm3
    vbroadcastss 16(%r8), %zmm4
    jmp F1
    .balign 16
Loop1:
    leaq KS2(%rax), %r11
    vmulps (%rdx,%r11,4), %zmm0, %zmm5
    vfmadd231ps -4(%rdx,%r11,4), %zmm1, %zmm5
    vfmadd231ps -8(%rdx,%r11,4), %zmm2, %zmm5
    vfmadd231ps -12(%rdx,%r11,4), %zmm3, %zmm5
    vfmadd231ps -16(%rdx,%r11,4), %zmm4, %zmm5
    vmovups %zmm5, (%rcx,%rax,4)
    addq $NSE, %rax
F1:
    leaq NSE(%rax), %rsi
    cmpq %r10, %rsi
    jle Loop1
    jmp F2
Loop2:
    leaq KS2(%rax), %r11
    vmulps (%rdx,%r11,4), %ymm0, %ymm5
    vfmadd231ps -4(%rdx,%r11,4), %ymm1, %ymm5
    vfmadd231ps -8(%rdx,%r11,4), %ymm2, %ymm5
    vfmadd231ps -12(%rdx,%r11,4), %ymm3, %ymm5
    vfmadd231ps -16(%rdx,%r11,4), %ymm4, %ymm5
    vmovups %ymm5, (%rcx,%rax,4)
    addq $NSE2, %rax
F2:
    leaq NSE2(%rax), %rsi
    cmpq %r10, %rsi
    jle Loop2
    jmp F3
Loop3:
    leaq KS2(%rax), %r11
    vmulps (%rdx,%r11,4), %xmm0, %xmm5
    vfmadd231ps -4(%rdx,%r11,4), %xmm1, %xmm5
    vfmadd231ps -8(%rdx,%r11,4), %xmm2, %xmm5
    vfmadd231ps -12(%rdx,%r11,4), %xmm3, %xmm5
    vfmadd231ps -16(%rdx,%r11,4), %xmm4, %xmm5
    vmovups %xmm5, (%rcx,%rax,4)
    addq $NSE3, %rax
F3:
    leaq NSE3(%rax), %rsi
    cmpq %r10, %rsi
    jle Loop3
    jmp F4
Loop4:
    leaq KS2(%rax), %r11
    vmulss (%rdx,%r11,4), %xmm0, %xmm5
    vfmadd231ss -4(%rdx,%r11,4), %xmm1, %xmm5
    vfmadd231ss -8(%rdx,%r11,4), %xmm2, %xmm5
    vfmadd231ss -12(%rdx,%r11,4), %xmm3, %xmm5
    vfmadd231ss -16(%rdx,%r11,4), %xmm4, %xmm5
    vmovss %xmm5, (%rcx,%rax,4)
    incq %rax
F4:
    cmpq %r10, %rax
    jl Loop4
    movl $1, %eax
Done:
    vzeroupper
    ret
BadArg:
    xorl %eax, %eax
    jmp Done
