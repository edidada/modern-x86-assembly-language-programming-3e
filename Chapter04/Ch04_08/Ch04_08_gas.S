//------------------------------------------------------------------------------
// Ch04_08_gas.S  --  GNU as (GAS), AT&T syntax, System V AMD64
// Auto-converted from Ch04_08_fasm.s (NASM).  Do not edit by hand.
//------------------------------------------------------------------------------

    .equ TestStruct_Val8, 0
    .equ TestStruct_PadA, 1
    .equ TestStruct_Val64, 8
    .equ TestStruct_Val16, 16
    .equ TestStruct_PadB, 18
    .equ TestStruct_Val32, 20
#include "ModX86Asm3eGAS.inc"
    .text
    .globl SumStructVals_a
SumStructVals_a:
    movsbl TestStruct_Val8(%rdi), %eax
    movswl TestStruct_Val16(%rdi), %edx
    addl %edx, %eax
    movslq %eax, %rax
    movslq TestStruct_Val32(%rdi), %rdx
    addq %rdx, %rax
    addq TestStruct_Val64(%rdi), %rax
    ret
