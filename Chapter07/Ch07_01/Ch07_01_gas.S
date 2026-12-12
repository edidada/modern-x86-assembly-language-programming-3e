//------------------------------------------------------------------------------
// Ch07_01_gas.S  --  GNU as (GAS), AT&T syntax, System V AMD64
// Auto-converted from Ch07_01_fasm.s (NASM).  Do not edit by hand.
//------------------------------------------------------------------------------

#include "ModX86Asm3eGAS.inc"
    .equ NSE, 8
    .text
    .globl CalcZ_avx
CalcZ_avx:
    testq %rcx, %rcx
    jz Done
    movq $-1, %rax
    cmpq $NSE, %rcx
    jb Loop2
    movq $-NSE, %rax
Loop1:
    addq $NSE, %rax
    vmovups (%rsi,%rax,4), %ymm0
    vaddps (%rdx,%rax,4), %ymm0, %ymm1
    vmovups %ymm1, (%rdi,%rax,4)
    subq $NSE, %rcx
    cmpq $NSE, %rcx
    jae Loop1
    testq %rcx, %rcx
    jz Done
    addq $NSE-1, %rax
Loop2:
    addq $1, %rax
    vmovss (%rsi,%rax,4), %xmm0
    vaddss (%rdx,%rax,4), %xmm0, %xmm1
    vmovss %xmm1, (%rdi,%rax,4)
    subq $1, %rcx
    jnz Loop2
Done:
    vzeroupper
    ret
