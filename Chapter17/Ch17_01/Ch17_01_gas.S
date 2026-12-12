//------------------------------------------------------------------------------
// Ch17_01_gas.S  --  GNU as (GAS), AT&T syntax, System V AMD64
// Auto-converted from Ch17_01_fasm.s (NASM).  Do not edit by hand.
//------------------------------------------------------------------------------

#include "ModX86Asm3eGAS.inc"
    .equ NSE, 8
    .section .rodata
F64_2p0:
    .double 2.0
    .text
    .globl CalcResult_avx
CalcResult_avx:
    movq %rdx, %r8
    movq %rsi, %rdx
    movq %rdi, %rcx
    testq %r8, %r8
    jz Error
    testq $0x07, %r8
    jnz Error
    testq $0x1f, %rcx
    jnz Error
    testq $0x1f, %rdx
    jnz Error
    movq $-NSE*8, %rax
    vbroadcastsd F64_2p0(%rip), %ymm5
    .balign 16
Loop1:
    addq $NSE*8, %rax
    vmovapd (%rdx,%rax), %ymm0
    vdivpd %ymm5, %ymm0, %ymm1
    vsqrtpd %ymm1, %ymm2
    vmovapd %ymm2, (%rcx,%rax)
    vmovapd 32(%rdx,%rax), %ymm0
    vdivpd %ymm5, %ymm0, %ymm1
    vsqrtpd %ymm1, %ymm2
    vmovapd %ymm2, 32(%rcx,%rax)
    subq $NSE, %r8
    jnz Loop1
    movl $1, %eax
    vzeroupper
    ret
Error:
    xorl %eax, %eax
    ret
