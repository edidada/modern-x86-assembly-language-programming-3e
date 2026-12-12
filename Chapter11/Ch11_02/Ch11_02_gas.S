//------------------------------------------------------------------------------
// Ch11_02_gas.S  --  GNU as (GAS), AT&T syntax, System V AMD64
// Auto-converted from Ch11_02_fasm.s (NASM).  Do not edit by hand.
//------------------------------------------------------------------------------

#include "ModX86Asm3eGAS.inc"
    .section .rodata
MaskMovLUT:
mask0:
    .rept 8
    .long 0
    .endr
mask1:
    .rept 1
    .long 0x80000000
    .endr
    .rept 7
    .long 0
    .endr
mask2:
    .rept 2
    .long 0x80000000
    .endr
    .rept 6
    .long 0
    .endr
mask3:
    .rept 3
    .long 0x80000000
    .endr
    .rept 5
    .long 0
    .endr
mask4:
    .rept 4
    .long 0x80000000
    .endr
    .rept 4
    .long 0
    .endr
mask5:
    .rept 5
    .long 0x80000000
    .endr
    .rept 3
    .long 0
    .endr
mask6:
    .rept 6
    .long 0x80000000
    .endr
    .rept 2
    .long 0
    .endr
mask7:
    .rept 7
    .long 0x80000000
    .endr
    .rept 1
    .long 0
    .endr
    .equ NSE, 8
    .equ NSE_MOD, 0x07
    .equ SIZE_F32, 4
    .text
    .globl MatrixMulF32_avx2
MatrixMulF32_avx2:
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
    leaq (%rdx,%r15,4), %rdx
    xorq %r9, %r9
    .balign 16
Loop2:
    leaq NSE(%r9), %r11
    cmpq %r14, %r11
    ja ChkRes
    movq %rdi, %rbx
    leaq (%r8,%r9,4), %rsi
    vxorps %ymm2, %ymm2, %ymm2
    movq %r15, %r10
    .balign 16
Loop3a:
    vbroadcastss (%rbx), %ymm0
    vfmadd231ps (%rsi), %ymm0, %ymm2
    addq $SIZE_F32, %rbx
    leaq (%rsi,%r14,4), %rsi
    subq $1, %r10
    jnz Loop3a
    vmovups %ymm2, (%rcx)
    addq $NSE, %r9
    addq $NSE*SIZE_F32, %rcx
    jmp Loop2
ChkRes:
    testq %r12, %r12
    jz Loop1
    movq %rdi, %rbx
    leaq (%r8,%r9,4), %rsi
    vxorps %ymm2, %ymm2, %ymm2
    movq %r15, %r10
    .balign 16
Loop3b:
    vbroadcastss (%rbx), %ymm0
    vmaskmovps (%rsi), %ymm5, %ymm1
    vfmadd231ps %ymm0, %ymm1, %ymm2
    addq $SIZE_F32, %rbx
    leaq (%rsi,%r14,4), %rsi
    subq $1, %r10
    jnz Loop3b
    vmaskmovps %ymm2, %ymm5, (%rcx)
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
