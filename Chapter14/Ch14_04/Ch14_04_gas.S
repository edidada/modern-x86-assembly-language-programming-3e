//------------------------------------------------------------------------------
// Ch14_04_gas.S  --  GNU as (GAS), AT&T syntax, System V AMD64
// Auto-converted from Ch14_04_fasm.s (NASM).  Do not edit by hand.
//------------------------------------------------------------------------------

#include "ModX86Asm3eGAS.inc"
    .equ NSE, 8
    .equ SF, 8
    .text
    .globl CalcCovMatF64_avx512
CalcCovMatF64_avx512:
    push %rbx
    push %r12
    push %r13
    movq %r8, %r10
    movq %rcx, %r9
    movq %rdx, %r8
    movq %rsi, %rdx
    movq %rdi, %rcx
    vcvtusi2sd %r10, %xmm5, %xmm5
    movq %r10, %rax
    subq $1, %rax
    vcvtusi2sd %rax, %xmm16, %xmm16
    xorl %eax, %eax
    jmp L1
Loop1:
    movq %rax, %rsi
    imulq %r10, %rsi
    xorl %ebx, %ebx
    vxorpd %zmm0, %zmm0, %zmm0
    jmp L2
    .balign 16
Loop2:
    leaq (%rsi,%rbx), %r11
    vaddpd (%r8,%r11,8), %zmm0, %zmm0
    addq $NSE, %rbx
L2:
    movq %rbx, %r11
    addq $NSE, %r11
    cmpq %r10, %r11
    jbe Loop2
    vextractf64x4 $1, %zmm0, %ymm1
    vaddpd %ymm0, %ymm1, %ymm0
    vextractf128 $1, %ymm0, %xmm1
    vaddpd %xmm0, %xmm1, %xmm0
    vhaddpd %xmm0, %xmm0, %xmm0
    jmp L3
Loop3:
    leaq (%rsi,%rbx), %r11
    vaddsd (%r8,%r11,8), %xmm0, %xmm0
    addq $1, %rbx
L3:
    cmpq %r10, %rbx
    jb Loop3
    vdivsd %xmm5, %xmm0, %xmm1
    vmovsd %xmm1, (%rdx,%rax,8)
    addq $1, %rax
L1:
    cmpq %r9, %rax
    jb Loop1
    xorl %eax, %eax
    jmp L4
Loop4:
    movq %rax, %r12
    imulq %r9, %r12
    movq %rax, %rsi
    imulq %r10, %rsi
    xorl %ebx, %ebx
    jmp L5
Loop5:
    cmpq %rbx, %rax
    ja NoCalc
    movq %rbx, %rdi
    imulq %r10, %rdi
    xorq %r13, %r13
    vxorpd %zmm0, %zmm0, %zmm0
    vbroadcastsd (%rdx,%rax,8), %zmm17
    jmp L6
    .balign 16
Loop6:
    vbroadcastsd (%rdx,%rbx,8), %zmm18
    leaq (%rsi,%r13), %r11
    vmovupd (%r8,%r11,8), %zmm1
    leaq (%rdi,%r13), %r11
    vmovupd (%r8,%r11,8), %zmm2
    vsubpd %zmm17, %zmm1, %zmm3
    vsubpd %zmm18, %zmm2, %zmm4
    vfmadd231pd %zmm4, %zmm3, %zmm0
    addq $NSE, %r13
L6:
    leaq NSE(%r13), %r11
    cmpq %r10, %r11
    jbe Loop6
    vextractf64x4 $1, %zmm0, %ymm1
    vaddpd %ymm0, %ymm1, %ymm0
    vextractf128 $1, %ymm0, %xmm1
    vaddpd %xmm0, %xmm1, %xmm0
    vhaddpd %xmm0, %xmm0, %xmm0
    jmp L7
Loop7:
    leaq (%rsi,%r13), %r11
    vmovsd (%r8,%r11,8), %xmm1
    leaq (%rdi,%r13), %r11
    vmovsd (%r8,%r11,8), %xmm2
    vsubsd %xmm17, %xmm1, %xmm3
    vsubsd %xmm18, %xmm2, %xmm4
    vfmadd231sd %xmm4, %xmm3, %xmm0
    addq $1, %r13
L7:
    cmpq %r10, %r13
    jb Loop7
    vdivsd %xmm16, %xmm0, %xmm1
    leaq (%r12,%rbx), %r11
    vmovsd %xmm1, (%rcx,%r11,8)
    jmp F1
NoCalc:
    movq %rbx, %r11
    imulq %r9, %r11
    addq %rax, %r11
    vmovsd (%rcx,%r11,8), %xmm0
    leaq (%r12,%rbx), %r11
    vmovsd %xmm0, (%rcx,%r11,8)
F1:
    addq $1, %rbx
L5:
    cmpq %r9, %rbx
    jb Loop5
    addq $1, %rax
L4:
    cmpq %r9, %rax
    jb Loop4
Done:
    vzeroupper
    pop %r13
    pop %r12
    pop %rbx
    ret
