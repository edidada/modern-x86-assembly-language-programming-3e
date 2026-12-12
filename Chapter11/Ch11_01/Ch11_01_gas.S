//------------------------------------------------------------------------------
// Ch11_01_gas.S  --  GNU as (GAS), AT&T syntax, System V AMD64
// Auto-converted from Ch11_01_fasm.s (NASM).  Do not edit by hand.
//------------------------------------------------------------------------------

#include "ModX86Asm3eGAS.inc"
    .equ NSE, 8
    .text
    .globl CalcLeastSquares_avx2
CalcLeastSquares_avx2:
    xorl %eax, %eax
    movq %rax, (%rdi)
    movq %rax, (%rsi)
    cmpq $2, %r8
    jl Done
    testq $0x1f, %rdx
    jnz Done
    testq $0x1f, %rcx
    jnz Done
    vmovapd %xmm0, %xmm11
    vxorpd %ymm12, %ymm12, %ymm12
    vxorpd %ymm13, %ymm13, %ymm13
    vxorpd %ymm14, %ymm14, %ymm14
    vxorpd %ymm15, %ymm15, %ymm15
    movq %r8, %r11
    movq $-8, %rax
    cmpq $NSE, %r8
    jb Loop2
    movq $-NSE*8, %rax
Loop1:
    addq $NSE*8, %rax
    vmovapd (%rdx,%rax), %ymm0
    vmovapd (%rcx,%rax), %ymm1
    vaddpd %ymm0, %ymm12, %ymm12
    vaddpd %ymm1, %ymm13, %ymm13
    vfmadd231pd %ymm0, %ymm0, %ymm14
    vfmadd231pd %ymm1, %ymm0, %ymm15
    vmovapd 32(%rdx,%rax), %ymm0
    vmovapd 32(%rcx,%rax), %ymm1
    vaddpd %ymm0, %ymm12, %ymm12
    vaddpd %ymm1, %ymm13, %ymm13
    vfmadd231pd %ymm0, %ymm0, %ymm14
    vfmadd231pd %ymm1, %ymm0, %ymm15
    subq $NSE, %r8
    cmpq $NSE, %r8
    jae Loop1
    vextractf128 $1, %ymm12, %xmm0
    vaddpd %xmm12, %xmm0, %xmm12
    vhaddpd %xmm12, %xmm12, %xmm12
    vextractf128 $1, %ymm13, %xmm0
    vaddpd %xmm13, %xmm0, %xmm13
    vhaddpd %xmm13, %xmm13, %xmm13
    vextractf128 $1, %ymm14, %xmm0
    vaddpd %xmm14, %xmm0, %xmm14
    vhaddpd %xmm14, %xmm14, %xmm14
    vextractf128 $1, %ymm15, %xmm0
    vaddpd %xmm15, %xmm0, %xmm15
    vhaddpd %xmm15, %xmm15, %xmm15
    testq %r8, %r8
    jz CalcLS
    addq $NSE*8-8, %rax
Loop2:
    addq $8, %rax
    vmovsd (%rdx,%rax), %xmm0
    vmovsd (%rcx,%rax), %xmm1
    vaddsd %xmm0, %xmm12, %xmm12
    vaddsd %xmm1, %xmm13, %xmm13
    vfmadd231sd %xmm0, %xmm0, %xmm14
    vfmadd231sd %xmm1, %xmm0, %xmm15
    subq $1, %r8
    jnz Loop2
CalcLS:
    vcvtsi2sd %r11, %xmm5, %xmm5
    vmulsd %xmm14, %xmm5, %xmm0
    vmulsd %xmm12, %xmm12, %xmm1
    vsubsd %xmm1, %xmm0, %xmm0
    movq $0x7fffffffffffffff, %rax
    vmovq %rax, %xmm1
    vandpd %xmm1, %xmm0, %xmm4
    vcomisd %xmm11, %xmm4
    jb Done
    vmulsd %xmm15, %xmm5, %xmm0
    vmulsd %xmm13, %xmm12, %xmm1
    vsubsd %xmm1, %xmm0, %xmm2
    vdivsd %xmm4, %xmm2, %xmm3
    vmovsd %xmm3, (%rdi)
    vmulsd %xmm13, %xmm14, %xmm0
    vmulsd %xmm15, %xmm12, %xmm1
    vsubsd %xmm1, %xmm0, %xmm2
    vdivsd %xmm4, %xmm2, %xmm3
    vmovsd %xmm3, (%rsi)
Done:
    vzeroupper
    ret
