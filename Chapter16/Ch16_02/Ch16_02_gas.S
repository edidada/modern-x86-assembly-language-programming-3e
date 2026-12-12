//------------------------------------------------------------------------------
// Ch16_02_gas.S  --  GNU as (GAS), AT&T syntax, System V AMD64
// Auto-converted from Ch16_02_fasm.s (NASM).  Do not edit by hand.
//------------------------------------------------------------------------------

#include "ModX86Asm3eGAS.inc"
    .equ FL_POPCNT, 0
    .equ FL_AVX, 1
    .equ FL_AVX2, 2
    .equ FL_FMA, 3
    .equ FL_AVX512F, 4
    .equ FL_AVX512VL, 5
    .equ FL_AVX512DQ, 6
    .equ FL_AVX512BW, 7
    .equ FL_AVX512_VBMI, 8
    .equ FL_AVX512_VBMI2, 9
    .equ FL_AVX512_FP16, 10
    .equ FL_AVX512_BF16, 11
    .equ FL_NUM_FLAGS, 12
    .equ BIT_FMA, 1 << 12
    .equ BIT_POPCNT, 1 << 23
    .equ BIT_OSXSAVE, 1 << 27
    .equ BIT_AVX, 1 << 28
    .equ BIT_AVX2, 1 << 5
    .equ BIT_AVX512F, 1 << 16
    .equ BIT_AVX512DQ, 1 << 17
    .equ BIT_AVX512BW, 1 << 30
    .equ BIT_AVX512VL, 1 << 31
    .equ BIT_AVX512_VBMI, 1 << 1
    .equ BIT_AVX512_VBMI2, 1 << 6
    .equ BIT_AVX512_FP16, 1 << 23
    .equ BIT_AVX512_BF16, 1 << 5
    .equ STATE_AVX, 0x06
    .equ STATE_AVX512, 0x0e0
    .text
    .globl GetCpuidFlags_a
GetCpuidFlags_a:
    push %rbx
    cmpq $FL_NUM_FLAGS, %rsi
    jb BadArg
    xorl %eax, %eax
    movq %rdi, %r10
    movq $FL_NUM_FLAGS, %rcx
    rep stosb
    xorl %eax, %eax
    cpuid
    cmpl $7, %eax
    jb Done
    movl $1, %eax
    cpuid
    testl $BIT_OSXSAVE, %ecx
    jz Done
    movl %ecx, %r8d
    xorl %ecx, %ecx
    xgetbv
    movl %eax, %r9d
    andl $STATE_AVX, %eax
    cmpl $STATE_AVX, %eax
    jne Done
    testl $BIT_AVX, %r8d
    setnzb FL_AVX(%r10)
    testl $BIT_FMA, %r8d
    setnzb FL_FMA(%r10)
    testl $BIT_POPCNT, %r8d
    setnzb FL_POPCNT(%r10)
    movl $7, %eax
    xorl %ecx, %ecx
    cpuid
    testl $BIT_AVX2, %ebx
    setnzb FL_AVX2(%r10)
    andl $STATE_AVX512, %r9d
    cmpl $STATE_AVX512, %r9d
    jne Done
    testl $BIT_AVX512F, %ebx
    setnzb FL_AVX512F(%r10)
    testl $BIT_AVX512VL, %ebx
    setnzb FL_AVX512VL(%r10)
    testl $BIT_AVX512DQ, %ebx
    setnzb FL_AVX512DQ(%r10)
    testl $BIT_AVX512BW, %ebx
    setnzb FL_AVX512BW(%r10)
    testl $BIT_AVX512_VBMI, %ecx
    setnzb FL_AVX512_VBMI(%r10)
    testl $BIT_AVX512_VBMI2, %ecx
    setnzb FL_AVX512_VBMI2(%r10)
    testl $BIT_AVX512_FP16, %edx
    setnzb FL_AVX512_FP16(%r10)
    movl $7, %eax
    movl $1, %ecx
    cpuid
    testl $BIT_AVX512_BF16, %eax
    setnzb FL_AVX512_BF16(%r10)
Done:
    movl $1, %eax
    pop %rbx
    ret
BadArg:
    xorl %eax, %eax
    jmp Done
