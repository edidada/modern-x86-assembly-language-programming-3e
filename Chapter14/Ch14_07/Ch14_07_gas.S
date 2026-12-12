//------------------------------------------------------------------------------
// Ch14_07_gas.S  --  GNU as (GAS), AT&T syntax, System V AMD64
// Auto-converted from Ch14_07_fasm.s (NASM).  Do not edit by hand.
//------------------------------------------------------------------------------

#include "ModX86Asm3eGAS.inc"
    .section .rodata
    .balign 64
MatIndCol0:
    .long 0, 4,  8, 12, 0, 4,  8, 12, 0, 4,  8, 12, 0, 4,  8, 12
MatIndCol1:
    .long 1, 5,  9, 13, 1, 5,  9, 13, 1, 5,  9, 13, 1, 5,  9, 13
MatIndCol2:
    .long 2, 6, 10, 14, 2, 6, 10, 14, 2, 6, 10, 14, 2, 6, 10, 14
MatIndCol3:
    .long 3, 7, 11, 15, 3, 7, 11, 15, 3, 7, 11, 15, 3, 7, 11, 15
VecIndW:
    .long 0, 0, 0, 0, 4, 4, 4, 4,  8,  8,  8,  8, 12, 12, 12, 12
VecIndX:
    .long 1, 1, 1, 1, 5, 5, 5, 5,  9,  9,  9,  9, 13, 13, 13, 13
VecIndY:
    .long 2, 2, 2, 2, 6, 6, 6, 6, 10, 10, 10, 10, 14, 14, 14, 14
VecIndZ:
    .long 3, 3, 3, 3, 7, 7, 7, 7, 11, 11, 11, 11, 15, 15, 15, 15
    .equ NVPI, 4
    .equ SIZEVEC, 16
    .text
    .globl MatVecMulF32_avx512
MatVecMulF32_avx512:
    testq %rcx, %rcx
    jz Done
    testq $0x3f, %rdi
    jnz Done
    testq $0x3f, %rsi
    jnz Done
    testq $0x3f, %rdx
    jnz Done
    vmovdqa32 MatIndCol0(%rip), %zmm16
    vmovdqa32 MatIndCol1(%rip), %zmm17
    vmovdqa32 MatIndCol2(%rip), %zmm18
    vmovdqa32 MatIndCol3(%rip), %zmm19
    vmovdqa32 VecIndW(%rip), %zmm24
    vmovdqa32 VecIndX(%rip), %zmm25
    vmovdqa32 VecIndY(%rip), %zmm26
    vmovdqa32 VecIndZ(%rip), %zmm27
    vmovaps (%rsi), %zmm0
    vpermps %zmm0, %zmm16, %zmm20
    vpermps %zmm0, %zmm17, %zmm21
    vpermps %zmm0, %zmm18, %zmm22
    vpermps %zmm0, %zmm19, %zmm23
    movq $-SIZEVEC, %rax
    cmpq $NVPI, %rcx
    jb Loop2
    movq $-SIZEVEC*NVPI, %rax
    .balign 16
Loop1:
    addq $SIZEVEC*NVPI, %rax
    vmovaps (%rdx,%rax), %zmm4
    vpermps %zmm4, %zmm24, %zmm0
    vpermps %zmm4, %zmm25, %zmm1
    vpermps %zmm4, %zmm26, %zmm2
    vpermps %zmm4, %zmm27, %zmm3
    vmulps %zmm0, %zmm20, %zmm4
    vfmadd231ps %zmm1, %zmm21, %zmm4
    vfmadd231ps %zmm2, %zmm22, %zmm4
    vfmadd231ps %zmm3, %zmm23, %zmm4
    vmovntps %zmm4, (%rdi,%rax)
    subq $NVPI, %rcx
    cmpq $NVPI, %rcx
    jae Loop1
    testq %rcx, %rcx
    jz Done
    addq $SIZEVEC*NVPI-SIZEVEC, %rax
    .balign 16
Loop2:
    addq $SIZEVEC, %rax
    vbroadcastss (%rdx,%rax), %xmm0
    vbroadcastss 4(%rdx,%rax), %xmm1
    vbroadcastss 8(%rdx,%rax), %xmm2
    vbroadcastss 12(%rdx,%rax), %xmm3
    vmulps %xmm0, %xmm20, %xmm4
    vfmadd231ps %xmm1, %xmm21, %xmm4
    vfmadd231ps %xmm2, %xmm22, %xmm4
    vfmadd231ps %xmm3, %xmm23, %xmm4
    vmovntps %xmm4, (%rdi,%rax)
    subq $1, %rcx
    jnz Loop2
Done:
    vzeroupper
    ret
