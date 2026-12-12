//------------------------------------------------------------------------------
// Ch05_05_gas.S  --  GNU as (GAS), AT&T syntax, System V AMD64
// Auto-converted from Ch05_05_fasm.s (NASM).  Do not edit by hand.
//------------------------------------------------------------------------------

#include "ModX86Asm3eGAS.inc"
#include "cmpequ_fp_gas.inc"
    .text
    .globl CompareF32_avx
CompareF32_avx:
    vcmpss $CMP_EQ_OQ, %xmm1, %xmm0, %xmm5
    vmovd %xmm5, %eax
    andb $1, %al
    movb %al, (%rdi)
    vcmpss $CMP_NEQ_OQ, %xmm1, %xmm0, %xmm5
    vmovd %xmm5, %eax
    andb $1, %al
    movb %al, 1(%rdi)
    vcmpss $CMP_LT_OQ, %xmm1, %xmm0, %xmm5
    vmovd %xmm5, %eax
    andb $1, %al
    movb %al, 2(%rdi)
    vcmpss $CMP_LE_OQ, %xmm1, %xmm0, %xmm5
    vmovd %xmm5, %eax
    andb $1, %al
    movb %al, 3(%rdi)
    vcmpss $CMP_GT_OQ, %xmm1, %xmm0, %xmm5
    vmovd %xmm5, %eax
    andb $1, %al
    movb %al, 4(%rdi)
    vcmpss $CMP_GE_OQ, %xmm1, %xmm0, %xmm5
    vmovd %xmm5, %eax
    andb $1, %al
    movb %al, 5(%rdi)
    vcmpss $CMP_ORD_Q, %xmm1, %xmm0, %xmm5
    vmovd %xmm5, %eax
    andb $1, %al
    movb %al, 6(%rdi)
    vcmpss $CMP_UNORD_Q, %xmm1, %xmm0, %xmm5
    vmovd %xmm5, %eax
    andb $1, %al
    movb %al, 7(%rdi)
    ret
