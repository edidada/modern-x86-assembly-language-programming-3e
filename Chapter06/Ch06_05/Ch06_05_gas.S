//------------------------------------------------------------------------------
// Ch06_05_gas.S  --  GNU as (GAS), AT&T syntax, System V AMD64
// Auto-converted from Ch06_05_fasm.s (NASM).  Do not edit by hand.
//------------------------------------------------------------------------------

#include "ModX86Asm3eGAS.inc"
    .equ RZ_A, -8
    .equ RZ_B, -16
    .equ RZ_C, -120
    .equ RZ_D, -128
    .equ ARG_G, 8
    .equ ARG_H, 16
    .text
    .globl MulIntegers_a
MulIntegers_a:
    movsbq %dil, %rdi
    movq %rdi, RZ_A(%rsp)
    movswq %si, %rsi
    movq %rsi, RZ_B(%rsp)
    movslq %edx, %rdx
    movq %rdx, RZ_C(%rsp)
    movq %rcx, RZ_D(%rsp)
    movsbq %r8b, %r8
    movswq %r9w, %r9
    movslq ARG_G(%rsp), %r10
    movq ARG_H(%rsp), %r11
    imulq RZ_A(%rsp), %r8
    imulq RZ_B(%rsp), %r9
    imulq RZ_C(%rsp), %r10
    imulq RZ_D(%rsp), %r11
    imulq %r9, %r8
    imulq %r11, %r10
    imulq %r10, %r8
    movq %r8, %rax
    ret
