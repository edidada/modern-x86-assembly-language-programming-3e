//------------------------------------------------------------------------------
// Ch11_03_gas.S  --  GNU as (GAS), AT&T syntax, System V AMD64
// Auto-converted from Ch11_03_fasm.s (NASM).  Do not edit by hand.
//------------------------------------------------------------------------------

#include "ModX86Asm3eGAS.inc"
    .section .rodata
MaskMovLUT:
mask0:
    .rept 4
    .quad 0
    .endr
mask1:
    .rept 1
    .quad 0x8000000000000000
    .endr
    .rept 3
    .quad 0
    .endr
mask2:
    .rept 2
    .quad 0x8000000000000000
    .endr
    .rept 2
    .quad 0
    .endr
mask3:
    .rept 3
    .quad 0x8000000000000000
    .endr
    .rept 1
    .quad 0
    .endr
    .equ NSE, 4
    .equ NSE_MOD, 0x03
    .equ SIZE_F64, 8
    .text
    .globl MatrixMulF64_avx2
MatrixMulF64_avx2:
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
    movq %r12, %rax
    shlq $5, %rax
    leaq MaskMovLUT(%rip), %r11
    addq %r11, %rax
    vmovdqu (%rax), %ymm5
    movq $-1, %rax
    .balign 16
Loop1:
    addq $1, %rax
    cmpq %r13, %rax
    jae Done
    movq %rdx, %rdi
    leaq (%rdx,%r15,8), %rdx
    xorq %r9, %r9
    .balign 16
Loop2:
    leaq NSE(%r9), %r11
    cmpq %r14, %r11
    ja ChkRes
    movq %rdi, %rbx
    leaq (%r8,%r9,8), %rsi
    vxorpd %ymm2, %ymm2, %ymm2
    movq %r15, %r10
    .balign 16
Loop3a:
    vbroadcastsd (%rbx), %ymm0
    vfmadd231pd (%rsi), %ymm0, %ymm2
    addq $SIZE_F64, %rbx
    leaq (%rsi,%r14,8), %rsi
    subq $1, %r10
    jnz Loop3a
    vmovupd %ymm2, (%rcx)
    addq $NSE, %r9
    addq $NSE*SIZE_F64, %rcx
    jmp Loop2
ChkRes:
    testq %r12, %r12
    jz Loop1
    movq %rdi, %rbx
    leaq (%r8,%r9,8), %rsi
    vxorpd %ymm2, %ymm2, %ymm2
    movq %r15, %r10
    .balign 16
Loop3b:
    vbroadcastsd (%rbx), %ymm0
    vmaskmovpd (%rsi), %ymm5, %ymm1
    vfmadd231pd %ymm0, %ymm1, %ymm2
    addq $SIZE_F64, %rbx
    leaq (%rsi,%r14,8), %rsi
    subq $1, %r10
    jnz Loop3b
    vmaskmovpd %ymm2, %ymm5, (%rcx)
    leaq (%rcx,%r12,8), %rcx
    jmp Loop1
Done:
    vzeroupper
    pop %r15
    pop %r14
    pop %r13
    pop %r12
    pop %rbx
    ret
