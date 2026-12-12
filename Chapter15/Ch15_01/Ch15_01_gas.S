//------------------------------------------------------------------------------
// Ch15_01_gas.S  --  GNU as (GAS), AT&T syntax, System V AMD64
// Auto-converted from Ch15_01_fasm.s (NASM).  Do not edit by hand.
//------------------------------------------------------------------------------

#include "ModX86Asm3eGAS.inc"
    .equ NSE, 16
    .equ NSE2, 8
    .equ NSE3, 4
    .equ SF, 4
    .text
    .globl Convolve1D_F32_avx512
Convolve1D_F32_avx512:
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
    vxorps %zmm0, %zmm0, %zmm0
    .balign 16
Loop1b:
    movq %rax, %r12
    subq %rbx, %r12
    leaq (%rbx,%r11), %r13
    vbroadcastss (%r8,%r13,4), %zmm2
    vfmadd231ps (%rdx,%r12,4), %zmm2, %zmm0
    addq $1, %rbx
    cmpq %r11, %rbx
    jle Loop1b
    vmovups %zmm0, (%rcx,%rax,4)
    addq $NSE, %rax
F1:
    leaq NSE(%rax), %r12
    cmpq %rsi, %r12
    jle Loop1a
    jmp F2
Loop2a:
    movq %rdi, %rbx
    vxorps %ymm0, %ymm0, %ymm0
    .balign 16
Loop2b:
    movq %rax, %r12
    subq %rbx, %r12
    leaq (%rbx,%r11), %r13
    vbroadcastss (%r8,%r13,4), %ymm2
    vfmadd231ps (%rdx,%r12,4), %ymm2, %ymm0
    addq $1, %rbx
    cmpq %r11, %rbx
    jle Loop2b
    vmovups %ymm0, (%rcx,%rax,4)
    addq $NSE2, %rax
F2:
    leaq NSE2(%rax), %r12
    cmpq %rsi, %r12
    jle Loop2a
    jmp F3
Loop3a:
    movq %rdi, %rbx
    vxorps %xmm0, %xmm0, %xmm0
    .balign 16
Loop3b:
    movq %rax, %r12
    subq %rbx, %r12
    leaq (%rbx,%r11), %r13
    vbroadcastss (%r8,%r13,4), %xmm2
    vfmadd231ps (%rdx,%r12,4), %xmm2, %xmm0
    addq $1, %rbx
    cmpq %r11, %rbx
    jle Loop3b
    vmovups %xmm0, (%rcx,%rax,4)
    addq $NSE3, %rax
F3:
    leaq NSE3(%rax), %r12
    cmpq %rsi, %r12
    jle Loop3a
    jmp F4
Loop4a:
    movq %rdi, %rbx
    vxorps %xmm0, %xmm0, %xmm0
    .balign 16
Loop4b:
    movq %rax, %r12
    subq %rbx, %r12
    leaq (%rbx,%r11), %r13
    vmovss (%r8,%r13,4), %xmm2
    vfmadd231ss (%rdx,%r12,4), %xmm2, %xmm0
    addq $1, %rbx
    cmpq %r11, %rbx
    jle Loop4b
    vmovss %xmm0, (%rcx,%rax,4)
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
