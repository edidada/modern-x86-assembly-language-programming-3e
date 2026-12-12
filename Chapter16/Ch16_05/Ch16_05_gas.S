//------------------------------------------------------------------------------
// Ch16_05_gas.S  --  GNU as (GAS), AT&T syntax, System V AMD64
// Auto-converted from Ch16_05_fasm.s (NASM).  Do not edit by hand.
//------------------------------------------------------------------------------

#include "ModX86Asm3eGAS.inc"
    .text
    .globl ReplaceChar_avx2
ReplaceChar_avx2:
    xorq %r9, %r9
    subq $1, %rdi
Loop1:
    addq $1, %rdi
    testq $0x0f, %rdi
    jz Aln16
    movb (%rdi), %r10b
    orb %r10b, %r10b
    jz Done
    cmpb %sil, %r10b
    jne Loop1
    movb %dl, (%rdi)
    addq $1, %r9
    jmp Loop1
Aln16:
    subq $16, %rdi
    vpxor %xmm0, %xmm0, %xmm0
    vmovd %esi, %xmm1
    vpbroadcastb %xmm1, %xmm1
    vmovd %edx, %xmm2
    vpbroadcastb %xmm2, %xmm2
Loop2:
    addq $16, %rdi
    vmovdqa (%rdi), %xmm3
    vpcmpeqb %xmm0, %xmm3, %xmm4
    vpmovmskb %xmm4, %r10
    orq %r10, %r10
    jnz NullCh
    vpcmpeqb %xmm1, %xmm3, %xmm4
    vpmovmskb %xmm4, %r10
    popcntq %r10, %r10
    jz Loop2
    addq %r10, %r9
    vpandn %xmm3, %xmm4, %xmm5
    vpand %xmm2, %xmm4, %xmm3
    vpor %xmm5, %xmm3, %xmm3
    vmovdqa %xmm3, (%rdi)
    jmp Loop2
NullCh:
    subq $1, %rdi
Loop3:
    addq $1, %rdi
    movb (%rdi), %r10b
    orb %r10b, %r10b
    jz Done
    cmpb %sil, %r10b
    jne Loop3
    movb %dl, (%rdi)
    addq $1, %r9
    jmp Loop3
Done:
    movq %r9, %rax
    ret
