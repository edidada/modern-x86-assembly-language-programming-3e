//------------------------------------------------------------------------------
// Ch04_04_gas.S  --  GNU as (GAS), AT&T syntax, System V AMD64
// Auto-converted from Ch04_04_fasm.s (NASM).  Do not edit by hand.
//------------------------------------------------------------------------------

#include "ModX86Asm3eGAS.inc"
    .text
    .globl CountChars_a
CountChars_a:
    movb %sil, %dl
    movq %rdi, %rsi
    xorl %ecx, %ecx
    xorl %r8d, %r8d
Loop1:
    lodsb
    testb %al, %al
    jz Done
    cmpb %dl, %al
    seteb %r8b
    addq %r8, %rcx
    jmp Loop1
Done:
    movq %rcx, %rax
    ret
