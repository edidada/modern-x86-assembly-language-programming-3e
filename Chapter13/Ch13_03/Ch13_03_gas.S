//------------------------------------------------------------------------------
// Ch13_03_gas.S  --  GNU as (GAS), AT&T syntax, System V AMD64
// Auto-converted from Ch13_03_fasm.s (NASM).  Do not edit by hand.
//------------------------------------------------------------------------------

#include "ModX86Asm3eGAS.inc"
#include "cmpequ_int_gas.inc"
    .equ NSE, 64
    .text
    .globl ComparePixels_avx512
ComparePixels_avx512:
    movl $1, %eax
    testq %rdx, %rdx
    jz Done
    testq $0x3f, %rdx
    jnz Done
    testq $0x3f, %rdi
    jnz Done
    testq $0x3f, %rsi
    jnz Done
    cmpq $CmpOpTableCount, %rcx
    jae Done
    movl $0x0ff, %eax
    vmovd %eax, %xmm0
    vpbroadcastb %xmm0, %zmm0
    vmovd %r8d, %xmm1
    vpbroadcastb %xmm1, %zmm1
    movq $-NSE, %rax
    leaq CmpOpTable(%rip), %r10
    movq (%r10,%rcx,8), %r11
    jmp *%r11
CmpEQ:
    .balign 16
LL1_1:
    addq $NSE, %rax
    vmovdqa64 (%rsi,%rax), %zmm2
    vpcmpub $CMP_EQ, %zmm1, %zmm2, %k1
    vmovdqu8 %zmm0, %zmm3{%k1}{z}
    vmovdqa64 %zmm3, (%rdi,%rax)
    subq $NSE, %rdx
    jnz LL1_1
    jmp Done
CmpNE:
    .balign 16
LL1_2:
    addq $NSE, %rax
    vmovdqa64 (%rsi,%rax), %zmm2
    vpcmpub $CMP_NEQ, %zmm1, %zmm2, %k1
    vmovdqu8 %zmm0, %zmm3{%k1}{z}
    vmovdqa64 %zmm3, (%rdi,%rax)
    subq $NSE, %rdx
    jnz LL1_2
    jmp Done
CmpLT:
    .balign 16
LL1_3:
    addq $NSE, %rax
    vmovdqa64 (%rsi,%rax), %zmm2
    vpcmpub $CMP_LT, %zmm1, %zmm2, %k1
    vmovdqu8 %zmm0, %zmm3{%k1}{z}
    vmovdqa64 %zmm3, (%rdi,%rax)
    subq $NSE, %rdx
    jnz LL1_3
    jmp Done
CmpLE:
    .balign 16
LL1_4:
    addq $NSE, %rax
    vmovdqa64 (%rsi,%rax), %zmm2
    vpcmpub $CMP_LE, %zmm1, %zmm2, %k1
    vmovdqu8 %zmm0, %zmm3{%k1}{z}
    vmovdqa64 %zmm3, (%rdi,%rax)
    subq $NSE, %rdx
    jnz LL1_4
    jmp Done
CmpGT:
    .balign 16
LL1_5:
    addq $NSE, %rax
    vmovdqa64 (%rsi,%rax), %zmm2
    vpcmpub $CMP_GT, %zmm1, %zmm2, %k1
    vmovdqu8 %zmm0, %zmm3{%k1}{z}
    vmovdqa64 %zmm3, (%rdi,%rax)
    subq $NSE, %rdx
    jnz LL1_5
    jmp Done
CmpGE:
    .balign 16
LL1_6:
    addq $NSE, %rax
    vmovdqa64 (%rsi,%rax), %zmm2
    vpcmpub $CMP_GE, %zmm1, %zmm2, %k1
    vmovdqu8 %zmm0, %zmm3{%k1}{z}
    vmovdqa64 %zmm3, (%rdi,%rax)
    subq $NSE, %rdx
    jnz LL1_6
    jmp Done
Done:
    vzeroupper
    ret
    .data
    .balign 8
CmpOpTable:
    .quad CmpEQ
    .quad CmpNE
    .quad CmpLT
    .quad CmpLE
    .quad CmpGT
    .quad CmpGE
    .equ CmpOpTableCount, (. - CmpOpTable) / 8
