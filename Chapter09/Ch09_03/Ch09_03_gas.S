//------------------------------------------------------------------------------
// Ch09_03_gas.S  --  GNU as (GAS), AT&T syntax, System V AMD64
// Auto-converted from Ch09_03_fasm.s (NASM).  Do not edit by hand.
//------------------------------------------------------------------------------

#include "ModX86Asm3eGAS.inc"
    .text
    .globl PackedConvertFP_avx
PackedConvertFP_avx:
    cmpl $CvtOpTableCount, %edx
    jae InvalidCvtOp
    movl $1, %eax
    movl %edx, %edx
    leaq CvtOpTable(%rip), %r9
    movq (%r9,%rdx,8), %r10
    jmp *%r10
I32_F32:
    vmovdqa (%rdi), %xmm0
    vcvtdq2ps %xmm0, %xmm1
    vmovaps %xmm1, (%rsi)
    ret
F32_I32:
    vmovaps (%rdi), %xmm0
    vcvtps2dq %xmm0, %xmm1
    vmovdqa %xmm1, (%rsi)
    ret
I32_F64:
    vmovdqa (%rdi), %xmm0
    vcvtdq2pd %xmm0, %xmm1
    vmovapd %xmm1, (%rsi)
    ret
F64_I32:
    vmovapd (%rdi), %xmm0
    vcvtpd2dq %xmm0, %xmm1
    vmovdqa %xmm1, (%rsi)
    ret
F32_F64:
    vmovaps (%rdi), %xmm0
    vcvtps2pd %xmm0, %xmm1
    vmovapd %xmm1, (%rsi)
    ret
F64_F32:
    vmovapd (%rdi), %xmm0
    vcvtpd2ps %xmm0, %xmm1
    vmovaps %xmm1, (%rsi)
    ret
InvalidCvtOp:
    xorl %eax, %eax
    ret
    .data
    .balign 8
CvtOpTable:
    .quad I32_F32, F32_I32
    .quad I32_F64, F64_I32
    .quad F32_F64, F64_F32
    .equ CvtOpTableCount, (. - CvtOpTable) / 8
