//------------------------------------------------------------------------------
// Ch16_02_gas2.S  --  GNU as (GAS), AT&T syntax, System V AMD64
// Auto-converted from Ch16_02_fasm2.s (NASM).  Do not edit by hand.
//------------------------------------------------------------------------------

#include "ModX86Asm3eGAS.inc"
    .equ VENDOR_LEN_MIN, 13
    .equ BRAND_LEN_MIN, 49
    .text
    .globl GetProcessorVendorInfo_a
GetProcessorVendorInfo_a:
    push %rbx
    cmpq $VENDOR_LEN_MIN, %rsi
    jb BadArg
    cmpq $BRAND_LEN_MIN, %rcx
    jb BadArg
    movq %rdx, %r9
    xorl %eax, %eax
    cpuid
    movl %eax, %r11d
    movl %ebx, (%rdi)
    movl %edx, 4(%rdi)
    movl %ecx, 8(%rdi)
    movb $0, 12(%rdi)
    movl $0x80000000, %eax
    cpuid
    cmpl $0x80000004, %eax
    jb NoInfo
    movl $0x80000002, %eax
    cpuid
    movl %eax, 0(%r9)
    movl %ebx, 4(%r9)
    movl %ecx, 8(%r9)
    movl %edx, 12(%r9)
    movl $0x80000003, %eax
    cpuid
    movl %eax, 16(%r9)
    movl %ebx, 20(%r9)
    movl %ecx, 24(%r9)
    movl %edx, 28(%r9)
    movl $0x80000004, %eax
    cpuid
    movl %eax, 32(%r9)
    movl %ebx, 36(%r9)
    movl %ecx, 40(%r9)
    movl %edx, 44(%r9)
    movb $0, 48(%r9)
    jmp SetRC
NoInfo:
    movl $0x412F4e, %eax
    movl %eax, (%r9)
SetRC:
    movl %r11d, %eax
Done:
    pop %rbx
    ret
BadArg:
    xorl %eax, %eax
    jmp Done
