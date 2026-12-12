//------------------------------------------------------------------------------
// Ch06_06_gas.S  --  GNU as (GAS), AT&T syntax, System V AMD64
// Auto-converted from Ch06_06_fasm.s (NASM).  Do not edit by hand.
//------------------------------------------------------------------------------

#include "ModX86Asm3eGAS.inc"
    .equ TEMP_A, -8
    .equ TEMP_B, -16
    .equ TEMP_C, -24
    .equ TEMP_D, -32
    .equ STK_LOCAL, 32
    .equ ARG_G, 32
    .equ ARG_H, 40
    .text
    .globl AddIntegers_a
AddIntegers_a:
    push %rbp
    push %r14
    push %r15
    movq %rsp, %rbp
    subq $STK_LOCAL, %rsp
    movsbq %dil, %rdi
    movq %rdi, TEMP_A(%rbp)
    movswq %si, %rsi
    movq %rsi, TEMP_B(%rbp)
    movslq %edx, %rdx
    movq %rdx, TEMP_C(%rbp)
    movq %rcx, TEMP_D(%rbp)
    movsbq %r8b, %rcx
    movswq %r9w, %rdx
    movslq ARG_G(%rbp), %r8
    movq ARG_H(%rbp), %r9
    addq TEMP_A(%rbp), %rcx
    addq TEMP_B(%rbp), %rdx
    addq TEMP_C(%rbp), %r8
    addq TEMP_D(%rbp), %r9
    addq %rdx, %rcx
    addq %r9, %r8
    addq %r8, %rcx
    movq %rcx, %rax
    movq %rbp, %rsp
    pop %r15
    pop %r14
    pop %rbp
    ret
