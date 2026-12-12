//------------------------------------------------------------------------------
// Ch16_04_gas2.S  --  GNU as (GAS), AT&T syntax, System V AMD64
// Auto-converted from Ch16_04_fasm2.s (NASM).  Do not edit by hand.
//------------------------------------------------------------------------------

    .equ VecSOA_NumVec, 0
    .equ VecSOA_X, 8
    .equ VecSOA_Y, 16
    .equ VecSOA_Z, 24
#include "ModX86Asm3eGAS.inc"
    .equ NSE, 4
    .text
    .extern CheckArgs
    .globl VecCrossProductsNT_avx2
VecCrossProductsNT_avx2:
    push %r12
    push %r13
    push %r14
    push %r15
    subq $8, %rsp
    movq %rdi, %r13
    movq %rsi, %r14
    movq %rdx, %r15
    call CheckArgs
    orl %eax, %eax
    jz Done
    movq VecSOA_NumVec(%r13), %r8
    movq VecSOA_X(%r13), %r9
    movq VecSOA_Y(%r13), %rcx
    movq VecSOA_Z(%r13), %rdx
    movq VecSOA_X(%r14), %r10
    movq VecSOA_Y(%r14), %r11
    movq VecSOA_Z(%r14), %r12
    movq VecSOA_X(%r15), %r13
    movq VecSOA_Y(%r15), %r14
    movq VecSOA_Z(%r15), %r15
    movq $-NSE, %rax
Loop1:
    addq $NSE, %rax
    vmovapd (%r10,%rax,8), %ymm0
    vmovapd (%r11,%rax,8), %ymm1
    vmovapd (%r12,%rax,8), %ymm2
    vmovapd (%r13,%rax,8), %ymm3
    vmovapd (%r14,%rax,8), %ymm4
    vmovapd (%r15,%rax,8), %ymm5
    vmulpd %ymm5, %ymm1, %ymm6
    vmulpd %ymm4, %ymm2, %ymm7
    vsubpd %ymm7, %ymm6, %ymm8
    vmovntpd %ymm8, (%r9,%rax,8)
    vmulpd %ymm3, %ymm2, %ymm6
    vmulpd %ymm5, %ymm0, %ymm7
    vsubpd %ymm7, %ymm6, %ymm8
    vmovntpd %ymm8, (%rcx,%rax,8)
    vmulpd %ymm4, %ymm0, %ymm6
    vmulpd %ymm3, %ymm1, %ymm7
    vsubpd %ymm7, %ymm6, %ymm8
    vmovntpd %ymm8, (%rdx,%rax,8)
    subq $NSE, %r8
    jnz Loop1
    movl $1, %eax
Done:
    vzeroupper
    addq $8, %rsp
    pop %r15
    pop %r14
    pop %r13
    pop %r12
    ret
