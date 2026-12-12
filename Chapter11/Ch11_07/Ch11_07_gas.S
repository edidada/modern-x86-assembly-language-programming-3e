//------------------------------------------------------------------------------
// Ch11_07_gas.S  --  GNU as (GAS), AT&T syntax, System V AMD64
// Auto-converted from Ch11_07_fasm.s (NASM).  Do not edit by hand.
//------------------------------------------------------------------------------

#include "ModX86Asm3eGAS.inc"
    .text
    .globl MatVecMulF64_avx2
MatVecMulF64_avx2:
    testq %rcx, %rcx
    jz Done
    testq $0x1f, %rdi
    jnz Done
    testq $0x1f, %rsi
    jnz Done
    testq $0x1f, %rdx
    jnz Done
    movq $-32, %rax
    vmovapd (%rsi), %ymm0
    vmovapd 32(%rsi), %ymm1
    vmovapd 64(%rsi), %ymm2
    vmovapd 96(%rsi), %ymm3
    vunpcklpd %ymm1, %ymm0, %ymm4
    vunpckhpd %ymm1, %ymm0, %ymm5
    vunpcklpd %ymm3, %ymm2, %ymm6
    vunpckhpd %ymm3, %ymm2, %ymm7
    vperm2f128 $0x20, %ymm6, %ymm4, %ymm0
    vperm2f128 $0x20, %ymm7, %ymm5, %ymm1
    vperm2f128 $0x31, %ymm6, %ymm4, %ymm2
    vperm2f128 $0x31, %ymm7, %ymm5, %ymm3
    .balign 16
Loop1:
    addq $32, %rax
    vbroadcastsd (%rdx,%rax), %ymm5
    vmulpd %ymm5, %ymm0, %ymm4
    vbroadcastsd 8(%rdx,%rax), %ymm5
    vfmadd231pd %ymm5, %ymm1, %ymm4
    vbroadcastsd 16(%rdx,%rax), %ymm5
    vfmadd231pd %ymm5, %ymm2, %ymm4
    vbroadcastsd 24(%rdx,%rax), %ymm5
    vfmadd231pd %ymm5, %ymm3, %ymm4
    vmovapd %ymm4, (%rdi,%rax)
    subq $1, %rcx
    jnz Loop1
Done:
    vzeroupper
    ret
