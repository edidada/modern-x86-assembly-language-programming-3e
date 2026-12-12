//------------------------------------------------------------------------------
// Ch09_05_gas.S  --  GNU as (GAS), AT&T syntax, System V AMD64
// Auto-converted from Ch09_05_fasm.s (NASM).  Do not edit by hand.
//------------------------------------------------------------------------------

#include "ModX86Asm3eGAS.inc"
#include "cmpequ_fp_gas.inc"
    .section .rodata
F64_minus1:
    .double -1.0
    .equ NSE, 4
    .text
    .extern CheckArgs
    .globl CalcDistances_avx
CalcDistances_avx:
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
    jz BadArg
    movq $-NSE*8, %rax
    movq (%rsp), %r10
    vbroadcastsd 8(%rsp), %ymm14
    vbroadcastsd F64_minus1(%rip), %ymm15
Loop1:
    addq $NSE*8, %rax
    vmovapd (%r12,%rax), %ymm0
    vsubpd (%r14,%rax), %ymm0, %ymm1
    vmulpd %ymm1, %ymm1, %ymm1
    vmovapd (%r13,%rax), %ymm2
    vsubpd (%r15,%rax), %ymm2, %ymm3
    vmulpd %ymm3, %ymm3, %ymm3
    vaddpd %ymm3, %ymm1, %ymm4
    vsqrtpd %ymm4, %ymm0
    vcmppd $CMP_GE_OQ, %ymm14, %ymm0, %ymm1
    vandpd %ymm15, %ymm1, %ymm2
    vmulpd %ymm0, %ymm2, %ymm3
    vandnpd %ymm0, %ymm1, %ymm4
    vorpd %ymm4, %ymm3, %ymm5
    vmovapd %ymm5, (%rbx,%rax)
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
BadArg:
    xorl %eax, %eax
    jmp Done
