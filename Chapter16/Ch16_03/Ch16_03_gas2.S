//------------------------------------------------------------------------------
// Ch16_03_gas2.S  --  GNU as (GAS), AT&T syntax, System V AMD64
// Auto-converted from Ch16_03_fasm2.s (NASM).  Do not edit by hand.
//------------------------------------------------------------------------------

#include "ModX86Asm3eGAS.inc"
    .equ NSE, 32
    .text
    .extern CheckArgs
    .globl AbsImageNT_avx2
AbsImageNT_avx2:
    push %r12
    push %r13
    push %r14
    push %r15
    subq $8, %rsp
    movq %rdi, %r12
    movq %rsi, %r13
    movq %rdx, %r14
    movq %rcx, %r15
    call CheckArgs
    orl %eax, %eax
    jz Done
    vpxor %ymm15, %ymm15, %ymm15
    movq $-NSE, %rax
Loop1:
    addq $NSE, %rax
    vmovdqa (%r13,%rax), %ymm0
    vmovdqa (%r14,%rax), %ymm1
    vpunpcklbw %ymm15, %ymm0, %ymm2
    vpunpckhbw %ymm15, %ymm0, %ymm3
    vpunpcklbw %ymm15, %ymm1, %ymm4
    vpunpckhbw %ymm15, %ymm1, %ymm5
    vpsubw %ymm4, %ymm2, %ymm0
    vpsubw %ymm5, %ymm3, %ymm1
    vpabsw %ymm0, %ymm0
    vpabsw %ymm1, %ymm1
    vpackuswb %ymm1, %ymm0, %ymm2
    vmovntdq %ymm2, (%r12,%rax)
    subq $NSE, %r15
    jnz Loop1
    movl $1, %eax
Done:
    vzeroupper
    addq $8, %rsp
    pop %r15
    pop %r14
    pop %r13
    pop %r12
    ret
