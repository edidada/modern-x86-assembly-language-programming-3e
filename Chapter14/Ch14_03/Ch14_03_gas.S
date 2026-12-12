//------------------------------------------------------------------------------
// Ch14_03_gas.S  --  GNU as (GAS), AT&T syntax, System V AMD64
// Auto-converted from Ch14_03_fasm.s (NASM).  Do not edit by hand.
//------------------------------------------------------------------------------

#include "ModX86Asm3eGAS.inc"
#include "cmpequ_fp_gas.inc"
    .section .rodata
F64_minus1:
    .double -1.0
    .equ NSE, 8
    .text
    .extern CheckArgs
    .globl CalcDistances_avx512
CalcDistances_avx512:
    push %rbx
    push %r12
    push %r13
    push %r14
    push %r15
    subq $16, %rsp
    movq %rdi, %rbx
    movq %rsi, %r12
    movq %rdx, %r13
    movq %rcx, %r14
    movq %r8, %r15
    movq %r9, (%rsp)
    vmovsd %xmm0, 8(%rsp)
    call CheckArgs
    orl %eax, %eax
    jz Err
    movq $-NSE*8, %rax
    movq (%rsp), %r10
    vbroadcastsd 8(%rsp), %zmm16
    vbroadcastsd F64_minus1(%rip), %zmm17
Loop1:
    addq $NSE*8, %rax
    vmovapd (%r12,%rax), %zmm0
    vsubpd (%r14,%rax), %zmm0, %zmm1
    vmulpd %zmm1, %zmm1, %zmm1
    vmovapd (%r13,%rax), %zmm2
    vsubpd (%r15,%rax), %zmm2, %zmm3
    vmulpd %zmm3, %zmm3, %zmm3
    vaddpd %zmm3, %zmm1, %zmm4
    vsqrtpd %zmm4, %zmm0
    vcmppd $CMP_GE_OQ, %zmm16, %zmm0, %k1
    vmovapd %zmm17, %zmm2{%k1}{z}
    vmulpd %zmm0, %zmm2, %zmm3
    knotb %k1, %k2
    vmovapd %zmm0, %zmm4{%k2}{z}
    vorpd %zmm3, %zmm4, %zmm5
    vmovapd %zmm5, (%rbx,%rax)
    subq $NSE, %r10
    jnz Loop1
    movl $1, %eax
Done:
    vzeroupper
    addq $16, %rsp
    pop %r15
    pop %r14
    pop %r13
    pop %r12
    pop %rbx
    ret
Err:
    xorl %eax, %eax
    jmp Done
