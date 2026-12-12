//------------------------------------------------------------------------------
// Ch03_03_gas.S  --  GNU as (GAS), AT&T syntax, System V AMD64
// Auto-converted from Ch03_03_fasm.s (NASM).  Do not edit by hand.
//------------------------------------------------------------------------------

#include "ModX86Asm3eGAS.inc"
    .section .rodata
PrimeNums:
    .long 2, 3, 5, 7, 11, 13, 17, 19, 23
    .long 29, 31, 37, 41, 43, 47, 53, 59
    .long 61, 67, 71, 73, 79, 83, 89, 97
    .globl g_NumPrimes_a
g_NumPrimes_a:
    .long (. - PrimeNums) / 4
    .data
    .globl g_SumPrimes_a
g_SumPrimes_a:
    .long -9999
    .text
    .globl MemAddressing_a
MemAddressing_a:
    cmpl $-1, %edi
    jle InvalidIndex
    cmpl g_NumPrimes_a(%rip), %edi
    jge InvalidIndex
    movslq %edi, %r10
    leaq PrimeNums(%rip), %r11
    movq %r10, %rdi
    shlq $2, %rdi
    movq %r11, %rax
    addq %rdi, %rax
    movl (%rax), %eax
    movl %eax, (%rsi)
    movq %r10, %rdi
    shlq $2, %rdi
    movl (%r11,%rdi), %eax
    movl %eax, (%rdx)
    movl (%r11,%r10,4), %eax
    movl %eax, (%rcx)
    subq $42, %r11
    movl 42(%r11,%r10,4), %eax
    movl %eax, (%r8)
    addl %eax, g_SumPrimes_a(%rip)
    movl $1, %eax
    ret
InvalidIndex:
    xorl %eax, %eax
    ret
