//------------------------------------------------------------------------------
// Ch03_02_gas.S  --  GNU as (GAS), AT&T syntax, System V AMD64
// Auto-converted from Ch03_02_fasm.s (NASM).  Do not edit by hand.
//------------------------------------------------------------------------------

#include "ModX86Asm3eGAS.inc"
    .text
    .globl CalcResultI64_a
CalcResultI64_a:
    movsbq %dil, %rax
    movswq %si, %r10
    imulq %r10, %rax
    movslq %edx, %r10
    imulq %rcx, %r10
    imulq %r10, %rax
    movsbq %r8b, %r10
    movswq %r9w, %r11
    imulq %r11, %r10
    movslq 8(%rsp), %r11
    imulq 16(%rsp), %r11
    imulq %r11, %r10
    addq %r10, %rax
    ret
    .globl CalcResultU64_a
CalcResultU64_a:
    movzbq %dil, %rax
    movzwq %si, %r10
    addq %r10, %rax
    movl %edx, %r11d
    addq %rcx, %r11
    addq %r11, %rax
    movzbq %r8b, %r10
    movzwq %r9w, %r11
    addq %r11, %r10
    movl 8(%rsp), %r11d
    addq 16(%rsp), %r11
    addq %r11, %r10
    xorl %edx, %edx
    divq %r10
    movq 24(%rsp), %rcx
    movq %rax, (%rcx)
    movq 32(%rsp), %rcx
    movq %rdx, (%rcx)
    ret
