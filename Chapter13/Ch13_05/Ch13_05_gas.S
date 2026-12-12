//------------------------------------------------------------------------------
// Ch13_05_gas.S  --  GNU as (GAS), AT&T syntax, System V AMD64
// Auto-converted from Ch13_05_fasm.s (NASM).  Do not edit by hand.
//------------------------------------------------------------------------------

#include "ModX86Asm3eGAS.inc"
    .balign 64
    .section .rodata
HistoOffsets:
    .long 256 *  0, 256 *  1, 256 *  2, 256 *  3
    .long 256 *  4, 256 *  5, 256 *  6, 256 *  7
    .long 256 *  8, 256 *  9, 256 * 10, 256 * 11
    .long 256 * 12, 256 * 13, 256 * 14, 256 * 15
    .equ HS, 256 * 4
    .text
    .globl BuildHistogram_avx512
BuildHistogram_avx512:
    movq %rsp, %r11
    movq %rdi, %r10
    testq $0x3f, %r10
    jnz BadArg
    testq $0x3f, %rsi
    jnz BadArg
    testq %rdx, %rdx
    jz BadArg
    testq $0x3f, %rdx
    jnz BadArg
    andq $0x0ffffffffffffffc0, %rsp
    subq $HS*16, %rsp
    xorl %eax, %eax
    movq %rsp, %rdi
    movq $HS*16/8, %rcx
    rep stosq
    movl $1, %eax
    vpbroadcastd %eax, %zmm16
    vmovdqa32 HistoOffsets(%rip), %zmm17
    kxnord %k0, %k0, %k0
    movq $-16, %rax
Loop1:
    addq $16, %rax
    vpmovzxbd (%rsi,%rax), %zmm1
    vpaddd %zmm17, %zmm1, %zmm2
    kmovd %k0, %k1
    vpgatherdd (%rsp,%zmm2,4), %zmm3{%k1}
    vpaddd %zmm16, %zmm3, %zmm4
    kmovd %k0, %k2
    vpscatterdd %zmm4, (%rsp,%zmm2,4){%k2}
    subq $16, %rdx
    jnz Loop1
    movq $-16, %rax
Loop2:
    addq $16, %rax
    vmovdqa32 HS*0(%rsp,%rax,4), %zmm0
    vmovdqa32 HS*1(%rsp,%rax,4), %zmm1
    vpaddd HS*2(%rsp,%rax,4), %zmm0, %zmm0
    vpaddd HS*3(%rsp,%rax,4), %zmm1, %zmm1
    vpaddd HS*4(%rsp,%rax,4), %zmm0, %zmm0
    vpaddd HS*5(%rsp,%rax,4), %zmm1, %zmm1
    vpaddd HS*6(%rsp,%rax,4), %zmm0, %zmm0
    vpaddd HS*7(%rsp,%rax,4), %zmm1, %zmm1
    vpaddd HS*8(%rsp,%rax,4), %zmm0, %zmm0
    vpaddd HS*9(%rsp,%rax,4), %zmm1, %zmm1
    vpaddd HS*10(%rsp,%rax,4), %zmm0, %zmm0
    vpaddd HS*11(%rsp,%rax,4), %zmm1, %zmm1
    vpaddd HS*12(%rsp,%rax,4), %zmm0, %zmm0
    vpaddd HS*13(%rsp,%rax,4), %zmm1, %zmm1
    vpaddd HS*14(%rsp,%rax,4), %zmm0, %zmm0
    vpaddd HS*15(%rsp,%rax,4), %zmm1, %zmm1
    vpaddd %zmm1, %zmm0, %zmm2
    vmovdqa32 %zmm2, (%r10,%rax,4)
    cmpq $240, %rax
    jb Loop2
    movl $1, %eax
Done:
    movq %r11, %rsp
    vzeroupper
    ret
BadArg:
    xorl %eax, %eax
    jmp Done
