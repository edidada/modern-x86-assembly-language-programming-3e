//------------------------------------------------------------------------------
// Ch11_06_gas.S  --  GNU as (GAS), AT&T syntax, System V AMD64
// Auto-converted from Ch11_06_fasm.s (NASM).  Do not edit by hand.
//------------------------------------------------------------------------------

#include "ModX86Asm3eGAS.inc"
    .text
    .globl MatVecMulF32_avx2
MatVecMulF32_avx2:
    testq %rcx, %rcx
    jz Done
    testq $0x1f, %rdi
    jnz Done
    testq $0x1f, %rsi
    jnz Done
    testq $0x1f, %rdx
    jnz Done
    movq $-16, %rax
    vmovaps (%rsi), %ymm0
    vextractf128 $1, %ymm0, %xmm1
    vmovaps 32(%rsi), %ymm2
    vextractf128 $1, %ymm2, %xmm3
    vunpcklps %xmm1, %xmm0, %xmm4
    vunpckhps %xmm1, %xmm0, %xmm0
    vunpcklps %xmm3, %xmm2, %xmm5
    vunpckhps %xmm3, %xmm2, %xmm1
    vmovlhps %xmm1, %xmm0, %xmm2
    vmovhlps %xmm0, %xmm1, %xmm3
    vmovlhps %xmm5, %xmm4, %xmm0
    vmovhlps %xmm4, %xmm5, %xmm1
    .balign 16
Loop1:
    addq $16, %rax
    vbroadcastss (%rdx,%rax), %xmm5
    vmulps %xmm5, %xmm0, %xmm4
    vbroadcastss 4(%rdx,%rax), %xmm5
    vfmadd231ps %xmm5, %xmm1, %xmm4
    vbroadcastss 8(%rdx,%rax), %xmm5
    vfmadd231ps %xmm5, %xmm2, %xmm4
    vbroadcastss 12(%rdx,%rax), %xmm5
    vfmadd231ps %xmm5, %xmm3, %xmm4
    vmovaps %xmm4, (%rdi,%rax)
    subq $1, %rcx
    jnz Loop1
Done:
    vzeroupper
    ret
