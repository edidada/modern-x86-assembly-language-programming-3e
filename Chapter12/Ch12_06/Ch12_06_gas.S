//------------------------------------------------------------------------------
// Ch12_06_gas.S  --  GNU as (GAS), AT&T syntax, System V AMD64
// Auto-converted from Ch12_06_fasm.s (NASM).  Do not edit by hand.
//------------------------------------------------------------------------------

#include "ModX86Asm3eGAS.inc"
    .equ NSE, 4
    .equ NSE2, 2
    .equ KS, 5
    .equ KS2, 2
    .equ SF, 8
    .text
    .globl Convolve1D_Ks5_F64_avx2
Convolve1D_Ks5_F64_avx2:
    movq %rcx, %r9
    movq %rdx, %r8
    movq %rsi, %rdx
    movq %rdi, %rcx
    cmpq $KS, %r9
    jl BadArg
    movq $KS2, %rax
    movq %r9, %r10
    subq $KS2, %r10
    vbroadcastsd (%r8), %ymm0
    vbroadcastsd 8(%r8), %ymm1
    vbroadcastsd 16(%r8), %ymm2
    vbroadcastsd 24(%r8), %ymm3
    vbroadcastsd 32(%r8), %ymm4
    jmp F1
    .balign 16
Loop1:
    leaq KS2(%rax), %r11
    vmulpd (%rdx,%r11,8), %ymm0, %ymm5
    vfmadd231pd -8(%rdx,%r11,8), %ymm1, %ymm5
    vfmadd231pd -16(%rdx,%r11,8), %ymm2, %ymm5
    vfmadd231pd -24(%rdx,%r11,8), %ymm3, %ymm5
    vfmadd231pd -32(%rdx,%r11,8), %ymm4, %ymm5
    vmovupd %ymm5, (%rcx,%rax,8)
    addq $NSE, %rax
F1:
    leaq NSE(%rax), %rsi
    cmpq %r10, %rsi
    jle Loop1
    jmp F2
Loop2:
    leaq KS2(%rax), %r11
    vmulpd (%rdx,%r11,8), %xmm0, %xmm5
    vfmadd231pd -8(%rdx,%r11,8), %xmm1, %xmm5
    vfmadd231pd -16(%rdx,%r11,8), %xmm2, %xmm5
    vfmadd231pd -24(%rdx,%r11,8), %xmm3, %xmm5
    vfmadd231pd -32(%rdx,%r11,8), %xmm4, %xmm5
    vmovupd %xmm5, (%rcx,%rax,8)
    addq $NSE2, %rax
F2:
    leaq NSE2(%rax), %rsi
    cmpq %r10, %rsi
    jle Loop2
    jmp F3
Loop3:
    leaq KS2(%rax), %r11
    vmulsd (%rdx,%r11,8), %xmm0, %xmm5
    vfmadd231sd -8(%rdx,%r11,8), %xmm1, %xmm5
    vfmadd231sd -16(%rdx,%r11,8), %xmm2, %xmm5
    vfmadd231sd -24(%rdx,%r11,8), %xmm3, %xmm5
    vfmadd231sd -32(%rdx,%r11,8), %xmm4, %xmm5
    vmovsd %xmm5, (%rcx,%rax,8)
    addq $1, %rax
F3:
    cmpq %r10, %rax
    jl Loop3
    movl $1, %eax
Done:
    vzeroupper
    ret
BadArg:
    xorl %eax, %eax
    jmp Done
