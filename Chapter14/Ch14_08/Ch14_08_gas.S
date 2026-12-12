//------------------------------------------------------------------------------
// Ch14_08_gas.S  --  GNU as (GAS), AT&T syntax, System V AMD64
// Auto-converted from Ch14_08_fasm.s (NASM).  Do not edit by hand.
//------------------------------------------------------------------------------

#include "ModX86Asm3eGAS.inc"
    .balign 64
    .section .rodata
MatIndCol0:
    .quad 0, 4,  8, 12, 0, 4,  8, 12
MatIndCol1:
    .quad 1, 5,  9, 13, 1, 5,  9, 13
MatIndCol2:
    .quad 2, 6, 10, 14, 2, 6, 10, 14
MatIndCol3:
    .quad 3, 7, 11, 15, 3, 7, 11, 15
VecIndW:
    .quad 0, 0, 0, 0, 4, 4, 4, 4
VecIndX:
    .quad 1, 1, 1, 1, 5, 5, 5, 5
VecIndY:
    .quad 2, 2, 2, 2, 6, 6, 6, 6
VecIndZ:
    .quad 3, 3, 3, 3, 7, 7, 7, 7
    .equ NVPI, 2
    .equ SIZEVEC, 32
    .text
    .globl MatVecMulF64_avx512
MatVecMulF64_avx512:
    testq %rcx, %rcx
    jz Done
    testq $0x3f, %rdi
    jnz Done
    testq $0x3f, %rsi
    jnz Done
    testq $0x3f, %rdx
    jnz Done
    vmovdqa64 MatIndCol0(%rip), %zmm20
    vmovdqa64 MatIndCol1(%rip), %zmm21
    vmovdqa64 MatIndCol2(%rip), %zmm22
    vmovdqa64 MatIndCol3(%rip), %zmm23
    vmovdqa64 VecIndW(%rip), %zmm24
    vmovdqa64 VecIndX(%rip), %zmm25
    vmovdqa64 VecIndY(%rip), %zmm26
    vmovdqa64 VecIndZ(%rip), %zmm27
    vmovapd (%rsi), %zmm0
    vmovapd 64(%rsi), %zmm1
    vpermi2pd %zmm1, %zmm0, %zmm20
    vpermi2pd %zmm1, %zmm0, %zmm21
    vpermi2pd %zmm1, %zmm0, %zmm22
    vpermi2pd %zmm1, %zmm0, %zmm23
    xorl %eax, %eax
    cmpq $NVPI, %rcx
    jb FinalV
    movq $-SIZEVEC*NVPI, %rax
    .balign 16
Loop1:
    addq $SIZEVEC*NVPI, %rax
    vmovapd (%rdx,%rax), %zmm4
    vpermpd %zmm4, %zmm24, %zmm0
    vpermpd %zmm4, %zmm25, %zmm1
    vpermpd %zmm4, %zmm26, %zmm2
    vpermpd %zmm4, %zmm27, %zmm3
    vmulpd %zmm0, %zmm20, %zmm4
    vfmadd231pd %zmm1, %zmm21, %zmm4
    vfmadd231pd %zmm2, %zmm22, %zmm4
    vfmadd231pd %zmm3, %zmm23, %zmm4
    vmovntpd %zmm4, (%rdi,%rax)
    subq $NVPI, %rcx
    cmpq $NVPI, %rcx
    jae Loop1
    testq %rcx, %rcx
    jz Done
    addq $SIZEVEC*NVPI, %rax
FinalV:
    vbroadcastsd (%rdx,%rax), %ymm0
    vbroadcastsd 8(%rdx,%rax), %ymm1
    vbroadcastsd 16(%rdx,%rax), %ymm2
    vbroadcastsd 24(%rdx,%rax), %ymm3
    vmulpd %ymm0, %ymm20, %ymm4
    vfmadd231pd %ymm1, %ymm21, %ymm4
    vfmadd231pd %ymm2, %ymm22, %ymm4
    vfmadd231pd %ymm3, %ymm23, %ymm4
    vmovntpd %ymm4, (%rdi,%rax)
Done:
    vzeroupper
    ret
