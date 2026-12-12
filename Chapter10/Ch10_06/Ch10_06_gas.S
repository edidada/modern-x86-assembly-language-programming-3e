//------------------------------------------------------------------------------
// Ch10_06_gas.S  --  GNU as (GAS), AT&T syntax, System V AMD64
// Auto-converted from Ch10_06_fasm.s (NASM).  Do not edit by hand.
//------------------------------------------------------------------------------

#include "ModX86Asm3eGAS.inc"
    .section .rodata
    .balign 32
HistoOffsets:
    .long 256 * 0, 256 * 1, 256 * 2, 256 * 3
    .long 256 * 4, 256 * 5, 256 * 6, 256 * 7
    .equ HS, 256 * 4
    .text
    .globl BuildHistogram_avx2
BuildHistogram_avx2:
    movq %rsp, %r11
    movq %rdx, %r8
    movq %rsi, %rdx
    movq %rdi, %r10
    testq $0x1f, %r10
    jnz BadArg
    testq $0x1f, %rdx
    jnz BadArg
    testq %r8, %r8
    jz BadArg
    testq $0x1f, %r8
    jnz BadArg
    andq $0x0ffffffffffffffe0, %rsp
    subq $HS*8, %rsp
    xorl %eax, %eax
    movq %rsp, %rdi
    movq $HS*8/8, %rcx
    rep stosq
    movl $1, %eax
    vmovd %eax, %xmm0
    vpbroadcastd %xmm0, %ymm0
    vmovdqa HistoOffsets(%rip), %ymm1
    movq $-8, %rax
Loop1:
    addq $8, %rax
    vpmovzxbd (%rdx,%rax), %ymm2
    vpaddd %ymm1, %ymm2, %ymm2
    vpcmpeqb %ymm3, %ymm3, %ymm3
    vpgatherdd %ymm3, (%rsp,%ymm2,4), %ymm4
    vpaddd %ymm0, %ymm4, %ymm4
    vextracti128 $1, %ymm2, %xmm3
    vextracti128 $1, %ymm4, %xmm5
    vmovd %xmm2, %r9d
    vmovd %xmm4, (%rsp,%r9,4)
    vpsrldq $4, %xmm2, %xmm2
    vpsrldq $4, %xmm4, %xmm4
    vmovd %xmm2, %r9d
    vmovd %xmm4, (%rsp,%r9,4)
    vpsrldq $4, %xmm2, %xmm2
    vpsrldq $4, %xmm4, %xmm4
    vmovd %xmm2, %r9d
    vmovd %xmm4, (%rsp,%r9,4)
    vpsrldq $4, %xmm2, %xmm2
    vpsrldq $4, %xmm4, %xmm4
    vmovd %xmm2, %r9d
    vmovd %xmm4, (%rsp,%r9,4)
    vmovd %xmm3, %r9d
    vmovd %xmm5, (%rsp,%r9,4)
    vpsrldq $4, %xmm3, %xmm3
    vpsrldq $4, %xmm5, %xmm5
    vmovd %xmm3, %r9d
    vmovd %xmm5, (%rsp,%r9,4)
    vpsrldq $4, %xmm3, %xmm3
    vpsrldq $4, %xmm5, %xmm5
    vmovd %xmm3, %r9d
    vmovd %xmm5, (%rsp,%r9,4)
    vpsrldq $4, %xmm3, %xmm3
    vpsrldq $4, %xmm5, %xmm5
    vmovd %xmm3, %r9d
    vmovd %xmm5, (%rsp,%r9,4)
    subq $8, %r8
    jnz Loop1
    movq $-8, %rax
Loop2:
    addq $8, %rax
    vmovdqa HS*0(%rsp,%rax,4), %ymm0
    vmovdqa HS*1(%rsp,%rax,4), %ymm1
    vpaddd HS*2(%rsp,%rax,4), %ymm0, %ymm0
    vpaddd HS*3(%rsp,%rax,4), %ymm1, %ymm1
    vpaddd HS*4(%rsp,%rax,4), %ymm0, %ymm0
    vpaddd HS*5(%rsp,%rax,4), %ymm1, %ymm1
    vpaddd HS*6(%rsp,%rax,4), %ymm0, %ymm0
    vpaddd HS*7(%rsp,%rax,4), %ymm1, %ymm1
    vpaddd %ymm1, %ymm0, %ymm2
    vmovdqa %ymm2, (%r10,%rax,4)
    cmpq $248, %rax
    jb Loop2
    movl $1, %eax
Done:
    movq %r11, %rsp
    vzeroupper
    ret
BadArg:
    xorl %eax, %eax
    jmp Done
