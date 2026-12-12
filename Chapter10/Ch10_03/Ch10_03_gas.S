//------------------------------------------------------------------------------
// Ch10_03_gas.S  --  GNU as (GAS), AT&T syntax, System V AMD64
// Auto-converted from Ch10_03_fasm.s (NASM).  Do not edit by hand.
//------------------------------------------------------------------------------

    .equ CD_PbSrc, 0
    .equ CD_PbDes, 8
    .equ CD_NumPixels, 16
    .equ CD_NumClippedPixels, 24
    .equ CD_ThreshLo, 32
    .equ CD_ThreshHi, 33
#include "ModX86Asm3eGAS.inc"
    .equ NSE, 32
    .text
    .globl ClipPixels_avx2
ClipPixels_avx2:
    push %rbx
    movq %rdi, %rcx
    xorq %r11, %r11
    movq CD_PbSrc(%rcx), %r8
    testq $0x1f, %r8
    jnz Done
    movq CD_PbDes(%rcx), %r9
    testq $0x1f, %r9
    jnz Done
    movq CD_NumPixels(%rcx), %r10
    testq %r10, %r10
    jz Done
    vpbroadcastb CD_ThreshLo(%rcx), %ymm4
    vpbroadcastb CD_ThreshHi(%rcx), %ymm5
    movq $-1, %rax
    cmpq $NSE, %r10
    jb Init2
    movq $-NSE, %rax
Loop1:
    addq $NSE, %rax
    vmovdqa (%r8,%rax), %ymm0
    vpmaxub %ymm4, %ymm0, %ymm1
    vpminub %ymm5, %ymm1, %ymm2
    vmovdqa %ymm2, (%r9,%rax)
    vpcmpeqb %ymm0, %ymm2, %ymm3
    vpmovmskb %ymm3, %edx
    notl %edx
    popcntl %edx, %esi
    addq %rsi, %r11
    subq $NSE, %r10
    cmpq $NSE, %r10
    jae Loop1
    testq %r10, %r10
    jz Done
    addq $NSE-1, %rax
Init2:
    movzbl CD_ThreshLo(%rcx), %esi
    movzbl CD_ThreshHi(%rcx), %edi
    xorl %ebx, %ebx
Loop2:
    addq $1, %rax
    movzbl (%r8,%rax), %edx
    cmpl %esi, %edx
    cmovbl %esi, %edx
    setbb %bl
    jb Save2
    cmpl %edi, %edx
    cmoval %edi, %edx
    setab %bl
Save2:
    movb %dl, (%r9,%rax)
    addq %rbx, %r11
    subq $1, %r10
    jnz Loop2
Done:
    movq %r11, CD_NumClippedPixels(%rcx)
    vzeroupper
    pop %rbx
    ret
