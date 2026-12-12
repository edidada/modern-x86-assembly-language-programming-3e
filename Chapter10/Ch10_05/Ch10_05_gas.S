//------------------------------------------------------------------------------
// Ch10_05_gas.S  --  GNU as (GAS), AT&T syntax, System V AMD64
// Auto-converted from Ch10_05_fasm.s (NASM).  Do not edit by hand.
//------------------------------------------------------------------------------

#include "ModX86Asm3eGAS.inc"
    .equ NSE, 32
    .text
    .extern g_LUT_U8ToF32
    .globl ConvertU8ToF32_avx2
ConvertU8ToF32_avx2:
    testq %rdx, %rdx
    jz Done
    testq $0x1f, %rdi
    jnz Done
    testq $0x1f, %rsi
    jnz Done
    leaq g_LUT_U8ToF32(%rip), %r9
    vpcmpeqb %ymm5, %ymm5, %ymm5
    movq $-1, %rax
    cmpq $NSE, %rdx
    jb Loop2
    movq $-NSE, %rax
Loop1:
    addq $NSE, %rax
    vpmovzxbd (%rsi,%rax), %ymm0
    vmovdqa %ymm5, %ymm1
    vgatherdps %ymm1, (%r9,%ymm0,4), %ymm2
    vmovaps %ymm2, (%rdi,%rax,4)
    vpmovzxbd 8(%rsi,%rax), %ymm0
    vmovdqa %ymm5, %ymm1
    vgatherdps %ymm1, (%r9,%ymm0,4), %ymm2
    vmovaps %ymm2, 32(%rdi,%rax,4)
    vpmovzxbd 16(%rsi,%rax), %ymm0
    vmovdqa %ymm5, %ymm1
    vgatherdps %ymm1, (%r9,%ymm0,4), %ymm2
    vmovaps %ymm2, 64(%rdi,%rax,4)
    vpmovzxbd 24(%rsi,%rax), %ymm0
    vmovdqa %ymm5, %ymm1
    vgatherdps %ymm1, (%r9,%ymm0,4), %ymm2
    vmovaps %ymm2, 96(%rdi,%rax,4)
    subq $NSE, %rdx
    cmpq $NSE, %rdx
    jae Loop1
    testq %rdx, %rdx
    jz Done
    addq $NSE-1, %rax
Loop2:
    addq $1, %rax
    movzbq (%rsi,%rax), %r10
    vmovss (%r9,%r10,4), %xmm0
    vmovss %xmm0, (%rdi,%rax,4)
    subq $1, %rdx
    jnz Loop2
Done:
    vzeroupper
    ret
