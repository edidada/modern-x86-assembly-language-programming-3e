//------------------------------------------------------------------------------
// Ch14_05_gas.S  --  GNU as (GAS), AT&T syntax, System V AMD64
// Auto-converted from Ch14_05_fasm.s (NASM).  Do not edit by hand.
//------------------------------------------------------------------------------

#include "ModX86Asm3eGAS.inc"
    .equ NSE, 16
    .equ NSE_MOD, 0x0f
    .equ SF, 4
    .text
    .globl MatrixMulF32_avx512
MatrixMulF32_avx512:
    push %rbx
    push %r12
    push %r13
    push %r14
    push %r15
    movq %rcx, %r9
    movq %rdx, %r8
    movq %rsi, %rdx
    movq %rdi, %rcx
    movq (%r9), %r13
    movq 8(%r9), %r14
    movq 16(%r9), %r15
    movq %r14, %r12
    andq $NSE_MOD, %r12
    movq %rcx, %r9
    movq %r12, %rcx
    movl $1, %eax
    shll %cl, %eax
    subl $1, %eax
    kmovb %eax, %k1
    movq %r9, %rcx
    movq $-1, %rax
    .balign 16
Loop1:
    addq $1, %rax
    cmpq %r13, %rax
    jae Done
    movq %rdx, %rdi
    leaq (%rdx,%r15,4), %rdx
    xorq %r9, %r9
    .balign 16
Loop2:
    leaq NSE(%r9), %r11
    cmpq %r14, %r11
    ja ChkRes
    movq %rdi, %rbx
    leaq (%r8,%r9,4), %rsi
    vxorps %zmm2, %zmm2, %zmm2
    movq %r15, %r10
    .balign 16
Loop3a:
    vbroadcastss (%rbx), %zmm0
    vfmadd231ps (%rsi), %zmm0, %zmm2
    addq $SF, %rbx
    leaq (%rsi,%r14,4), %rsi
    subq $1, %r10
    jnz Loop3a
    vmovups %zmm2, (%rcx)
    addq $NSE, %r9
    addq $NSE*SF, %rcx
    jmp Loop2
ChkRes:
    testq %r12, %r12
    jz Loop1
    movq %rdi, %rbx
    leaq (%r8,%r9,4), %rsi
    vxorps %zmm2, %zmm2, %zmm2
    movq %r15, %r10
    .balign 16
Loop3b:
    vbroadcastss (%rbx), %zmm0
    vmovups (%rsi), %zmm1{%k1}
    vfmadd231ps %zmm1, %zmm0, %zmm2
    addq $SF, %rbx
    leaq (%rsi,%r14,4), %rsi
    subq $1, %r10
    jnz Loop3b
    vmovups %zmm2, (%rcx){%k1}
    leaq (%rcx,%r12,4), %rcx
    jmp Loop1
Done:
    vzeroupper
    pop %r15
    pop %r14
    pop %r13
    pop %r12
    pop %rbx
    ret
