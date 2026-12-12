//------------------------------------------------------------------------------
// Ch05_06_gas.S  --  GNU as (GAS), AT&T syntax, System V AMD64
// Auto-converted from Ch05_06_fasm.s (NASM).  Do not edit by hand.
//------------------------------------------------------------------------------

#include "ModX86Asm3eGAS.inc"
    .equ MxcsrRcMask, 0x9fff
    .equ MxcsrRcShift, 13
    .equ MxcsrRSP, -8
    .text
    .globl ConvertScalar_avx
ConvertScalar_avx:
    cmpl $CvtOpTableCount, %edx
    jae BadCvtOp
    vstmxcsr MxcsrRSP(%rsp)
    movl MxcsrRSP(%rsp), %r10d
    shrl $MxcsrRcShift, %r10d
    andl $3, %r10d
    vstmxcsr MxcsrRSP(%rsp)
    movl MxcsrRSP(%rsp), %eax
    andl $3, %ecx
    shll $MxcsrRcShift, %ecx
    andl $MxcsrRcMask, %eax
    orl %ecx, %eax
    movl %eax, MxcsrRSP(%rsp)
    vldmxcsr MxcsrRSP(%rsp)
    movl %edx, %eax
    leaq CvtOpTable(%rip), %r11
    leaq (%r11,%rax,8), %r11
    jmp *(%r11)
I32_F32:
    movl (%rsi), %eax
    vcvtsi2ss %eax, %xmm0, %xmm0
    vmovss %xmm0, (%rdi)
    jmp Done
F32_I32:
    vmovss (%rsi), %xmm0
    vcvtss2si %xmm0, %eax
    movl %eax, (%rdi)
    jmp Done
I32_F64:
    movl (%rsi), %eax
    vcvtsi2sd %eax, %xmm0, %xmm0
    vmovsd %xmm0, (%rdi)
    jmp Done
F64_I32:
    vmovsd (%rsi), %xmm0
    vcvtsd2si %xmm0, %eax
    movl %eax, (%rdi)
    jmp Done
I64_F32:
    movq (%rsi), %rax
    vcvtsi2ss %rax, %xmm0, %xmm0
    vmovss %xmm0, (%rdi)
    jmp Done
F32_I64:
    vmovss (%rsi), %xmm0
    vcvtss2si %xmm0, %rax
    movq %rax, (%rdi)
    jmp Done
I64_F64:
    movq (%rsi), %rax
    vcvtsi2sd %rax, %xmm0, %xmm0
    vmovsd %xmm0, (%rdi)
    jmp Done
F64_I64:
    vmovsd (%rsi), %xmm0
    vcvtsd2si %xmm0, %rax
    movq %rax, (%rdi)
    jmp Done
F32_F64:
    vmovss (%rsi), %xmm0
    vcvtss2sd %xmm0, %xmm1, %xmm1
    vmovsd %xmm1, (%rdi)
    jmp Done
F64_F32:
    vmovsd (%rsi), %xmm0
    vcvtsd2ss %xmm0, %xmm1, %xmm1
    vmovss %xmm1, (%rdi)
    jmp Done
BadCvtOp:
    xorl %eax, %eax
    ret
Done:
    vstmxcsr MxcsrRSP(%rsp)
    movl MxcsrRSP(%rsp), %eax
    andl $3, %r10d
    shll $MxcsrRcShift, %r10d
    andl $MxcsrRcMask, %eax
    orl %r10d, %eax
    movl %eax, MxcsrRSP(%rsp)
    vldmxcsr MxcsrRSP(%rsp)
    movl $1, %eax
    ret
    .data
    .balign 8
CvtOpTable:
    .quad I32_F32, F32_I32
    .quad I32_F64, F64_I32
    .quad I64_F32, F32_I64
    .quad I64_F64, F64_I64
    .quad F32_F64, F64_F32
    .equ CvtOpTableCount, (. - CvtOpTable) / 8
