//------------------------------------------------------------------------------
// Ch15_02_gas.S  --  GNU as (GAS), AT&T syntax, System V AMD64
// Auto-converted from Ch15_02_fasm.s (NASM).  Do not edit by hand.
//------------------------------------------------------------------------------

#include "ModX86Asm3eGAS.inc"
    .equ NSE, 8
    .equ NSE2, 4
    .equ NSE3, 2
    .equ SF, 8
    .text
    .globl Convolve1D_F64_avx512
Convolve1D_F64_avx512:
    push %rbx
    push %r12
    push %r13
    movq %r8, %r10
    movq %rcx, %r9
    movq %rdx, %r8
    movq %rsi, %rdx
    movq %rdi, %rcx
    cmpq $3, %r10
    jl BadArg
    testq $1, %r10
    jz BadArg
    cmpq %r10, %r9
    jl BadArg
    movq %r10, %r11
    shrq $1, %r11
    movq %r9, %rsi
    subq %r11, %rsi
    movq %r11, %rdi
    negq %rdi
    movq %r11, %rax
    jmp F1
Loop1a:
    movq %rdi, %rbx
    vxorpd %zmm0, %zmm0, %zmm0
    .balign 16
Loop1b:
    movq %rax, %r12
    subq %rbx, %r12
    leaq (%rbx,%r11), %r13
    vbroadcastsd (%r8,%r13,8), %zmm2
    vfmadd231pd (%rdx,%r12,8), %zmm2, %zmm0
    addq $1, %rbx
    cmpq %r11, %rbx
    jle Loop1b
    vmovupd %zmm0, (%rcx,%rax,8)
    addq $NSE, %rax
F1:
    leaq NSE(%rax), %r12
    cmpq %rsi, %r12
    jle Loop1a
    jmp F2
Loop2a:
    movq %rdi, %rbx
    vxorpd %ymm0, %ymm0, %ymm0
    .balign 16
Loop2b:
    movq %rax, %r12
    subq %rbx, %r12
    leaq (%rbx,%r11), %r13
    vbroadcastsd (%r8,%r13,8), %ymm2
    vfmadd231pd (%rdx,%r12,8), %ymm2, %ymm0
    addq $1, %rbx
    cmpq %r11, %rbx
    jle Loop2b
    vmovupd %ymm0, (%rcx,%rax,8)
    addq $NSE2, %rax
F2:
    leaq NSE2(%rax), %r12
    cmpq %rsi, %r12
    jle Loop2a
    jmp F3
Loop3a:
    movq %rdi, %rbx
    vxorpd %xmm0, %xmm0, %xmm0
    .balign 16
Loop3b:
    movq %rax, %r12
    subq %rbx, %r12
    leaq (%rbx,%r11), %r13
    vmovddup (%r8,%r13,8), %xmm2
    vfmadd231pd (%rdx,%r12,8), %xmm2, %xmm0
    addq $1, %rbx
    cmpq %r11, %rbx
    jle Loop3b
    vmovupd %xmm0, (%rcx,%rax,8)
    addq $NSE3, %rax
F3:
    leaq NSE3(%rax), %r12
    cmpq %rsi, %r12
    jle Loop3a
    jmp F4
Loop4a:
    movq %rdi, %rbx
    vxorpd %xmm0, %xmm0, %xmm0
    .balign 16
Loop4b:
    movq %rax, %r12
    subq %rbx, %r12
    leaq (%rbx,%r11), %r13
    vmovsd (%r8,%r13,8), %xmm2
    vfmadd231sd (%rdx,%r12,8), %xmm2, %xmm0
    addq $1, %rbx
    cmpq %r11, %rbx
    jle Loop4b
    vmovsd %xmm0, (%rcx,%rax,8)
    addq $1, %rax
F4:
    cmpq %rsi, %rax
    jl Loop4a
    movl $1, %eax
Done:
    vzeroupper
    pop %r13
    pop %r12
    pop %rbx
    ret
BadArg:
    xorl %eax, %eax
    jmp Done
