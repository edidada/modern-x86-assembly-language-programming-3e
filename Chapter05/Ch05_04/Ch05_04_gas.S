//------------------------------------------------------------------------------
// Ch05_04_gas.S  --  GNU as (GAS), AT&T syntax, System V AMD64
// Auto-converted from Ch05_04_fasm.s (NASM).  Do not edit by hand.
//------------------------------------------------------------------------------

#include "ModX86Asm3eGAS.inc"
    .text
    .globl CompareF32_avx
CompareF32_avx:
    vucomiss %xmm1, %xmm0
    setp (%rdi)
    jnp L1
    xorb %al, %al
    movb %al, 1(%rdi)
    movb %al, 2(%rdi)
    movb %al, 3(%rdi)
    movb %al, 4(%rdi)
    movb %al, 5(%rdi)
    movb %al, 6(%rdi)
    ret
L1:
    setb 1(%rdi)
    setbe 2(%rdi)
    sete 3(%rdi)
    setne 4(%rdi)
    seta 5(%rdi)
    setae 6(%rdi)
    ret
