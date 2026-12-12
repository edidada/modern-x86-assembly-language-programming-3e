//------------------------------------------------------------------------------
// Ch12_01_gas.S  --  GNU as (GAS), AT&T syntax, System V AMD64
// Auto-converted from Ch12_01_fasm.s (NASM).  Do not edit by hand.
//------------------------------------------------------------------------------

#include "ModX86Asm3eGAS.inc"
    .balign 32
    .section .rodata
Mat4x4I:
    .float 1.0, 0.0, 0.0, 0.0
    .float 0.0, 1.0, 0.0, 0.0
    .float 0.0, 0.0, 1.0, 0.0
    .float 0.0, 0.0, 0.0, 1.0
F32_SignBitMask:
    .rept 4
    .long 0x80000000
    .endr
F32_AbsMask:
    .rept 4
    .long 0x7fffffff
    .endr
F32_1p0:
    .float 1.0
F32_N1p0:
    .float -1.0
F32_N0p5:
    .float -0.5
F32_N0p333:
    .float -0.33333333333333
F32_N0p25:
    .float -0.25
    .text
    .globl Mat4x4MulF32_avx2
Mat4x4MulF32_avx2:
    vmovaps (%rdx), %xmm0
    vmovaps 16(%rdx), %xmm1
    vmovaps 32(%rdx), %xmm2
    vmovaps 48(%rdx), %xmm3
    vbroadcastss 0(%rsi), %xmm5
    vmulps %xmm0, %xmm5, %xmm4
    vbroadcastss 0+4(%rsi), %xmm5
    vfmadd231ps %xmm1, %xmm5, %xmm4
    vbroadcastss 0+8(%rsi), %xmm5
    vfmadd231ps %xmm2, %xmm5, %xmm4
    vbroadcastss 0+12(%rsi), %xmm5
    vfmadd231ps %xmm3, %xmm5, %xmm4
    vmovaps %xmm4, 0(%rdi)
    vbroadcastss 16(%rsi), %xmm5
    vmulps %xmm0, %xmm5, %xmm4
    vbroadcastss 16+4(%rsi), %xmm5
    vfmadd231ps %xmm1, %xmm5, %xmm4
    vbroadcastss 16+8(%rsi), %xmm5
    vfmadd231ps %xmm2, %xmm5, %xmm4
    vbroadcastss 16+12(%rsi), %xmm5
    vfmadd231ps %xmm3, %xmm5, %xmm4
    vmovaps %xmm4, 16(%rdi)
    vbroadcastss 32(%rsi), %xmm5
    vmulps %xmm0, %xmm5, %xmm4
    vbroadcastss 32+4(%rsi), %xmm5
    vfmadd231ps %xmm1, %xmm5, %xmm4
    vbroadcastss 32+8(%rsi), %xmm5
    vfmadd231ps %xmm2, %xmm5, %xmm4
    vbroadcastss 32+12(%rsi), %xmm5
    vfmadd231ps %xmm3, %xmm5, %xmm4
    vmovaps %xmm4, 32(%rdi)
    vbroadcastss 48(%rsi), %xmm5
    vmulps %xmm0, %xmm5, %xmm4
    vbroadcastss 48+4(%rsi), %xmm5
    vfmadd231ps %xmm1, %xmm5, %xmm4
    vbroadcastss 48+8(%rsi), %xmm5
    vfmadd231ps %xmm2, %xmm5, %xmm4
    vbroadcastss 48+12(%rsi), %xmm5
    vfmadd231ps %xmm3, %xmm5, %xmm4
    vmovaps %xmm4, 48(%rdi)
    ret
    .equ OffsetM2, 0
    .equ OffsetM3, 64
    .equ OffsetM4, 128
    .equ Offset_m_inv, 192
    .equ Offset_m, 200
    .equ Offset_epsilon, 208
    .equ OffsetExtra, 216
    .equ StkSizeLocal, 224
    .globl Mat4x4InvF32_avx2
Mat4x4InvF32_avx2:
    push %rbp
    movq %rsp, %rbp
    andq $0x0ffffffffffffffe0, %rsp
    subq $StkSizeLocal, %rsp
    movq %rdi, Offset_m_inv(%rsp)
    movq %rsi, Offset_m(%rsp)
    vmovss %xmm0, Offset_epsilon(%rsp)
    leaq OffsetM2(%rsp), %rdi
    movq %rsi, %rdx
    call Mat4x4MulF32_avx2
    leaq OffsetM3(%rsp), %rdi
    leaq OffsetM2(%rsp), %rsi
    movq Offset_m(%rsp), %rdx
    call Mat4x4MulF32_avx2
    leaq OffsetM4(%rsp), %rdi
    leaq OffsetM3(%rsp), %rsi
    movq Offset_m(%rsp), %rdx
    call Mat4x4MulF32_avx2
    movq Offset_m(%rsp), %rdi
    vmovss (%rdi), %xmm0
    vmovss 20(%rdi), %xmm1
    vaddss 40(%rdi), %xmm0, %xmm0
    vaddss 60(%rdi), %xmm1, %xmm1
    vaddss %xmm1, %xmm0, %xmm0
    vmovss %xmm0, %xmm0, %xmm8
    leaq OffsetM2(%rsp), %rdi
    vmovss (%rdi), %xmm0
    vmovss 20(%rdi), %xmm1
    vaddss 40(%rdi), %xmm0, %xmm0
    vaddss 60(%rdi), %xmm1, %xmm1
    vaddss %xmm1, %xmm0, %xmm0
    vmovss %xmm0, %xmm0, %xmm9
    leaq OffsetM3(%rsp), %rdi
    vmovss (%rdi), %xmm0
    vmovss 20(%rdi), %xmm1
    vaddss 40(%rdi), %xmm0, %xmm0
    vaddss 60(%rdi), %xmm1, %xmm1
    vaddss %xmm1, %xmm0, %xmm0
    vmovss %xmm0, %xmm0, %xmm10
    leaq OffsetM4(%rsp), %rdi
    vmovss (%rdi), %xmm0
    vmovss 20(%rdi), %xmm1
    vaddss 40(%rdi), %xmm0, %xmm0
    vaddss 60(%rdi), %xmm1, %xmm1
    vaddss %xmm1, %xmm0, %xmm0
    vmovss %xmm0, %xmm0, %xmm11
    vxorps F32_SignBitMask(%rip), %xmm8, %xmm12
    vmulss %xmm8, %xmm12, %xmm13
    vaddss %xmm9, %xmm13, %xmm13
    vmulss F32_N0p5(%rip), %xmm13, %xmm13
    vmulss %xmm8, %xmm13, %xmm14
    vmulss %xmm9, %xmm12, %xmm0
    vaddss %xmm0, %xmm14, %xmm14
    vaddss %xmm10, %xmm14, %xmm14
    vmulss F32_N0p333(%rip), %xmm14, %xmm14
    vmulss %xmm8, %xmm14, %xmm15
    vmulss %xmm9, %xmm13, %xmm0
    vmulss %xmm10, %xmm12, %xmm1
    vaddss %xmm1, %xmm0, %xmm2
    vaddss %xmm2, %xmm15, %xmm15
    vaddss %xmm11, %xmm15, %xmm15
    vmulss F32_N0p25(%rip), %xmm15, %xmm15
    vandps F32_AbsMask(%rip), %xmm15, %xmm0
    vcomiss Offset_epsilon(%rsp), %xmm0
    setpb %al
    setbb %ah
    orb %ah, %al
    jnz IsSing
    vbroadcastss %xmm14, %xmm14
    leaq Mat4x4I(%rip), %rdi
    vmulps (%rdi), %xmm14, %xmm0
    vmulps 16(%rdi), %xmm14, %xmm1
    vmulps 32(%rdi), %xmm14, %xmm2
    vmulps 48(%rdi), %xmm14, %xmm3
    vbroadcastss %xmm13, %xmm13
    movq Offset_m(%rsp), %rdi
    vfmadd231ps (%rdi), %xmm13, %xmm0
    vfmadd231ps 16(%rdi), %xmm13, %xmm1
    vfmadd231ps 32(%rdi), %xmm13, %xmm2
    vfmadd231ps 48(%rdi), %xmm13, %xmm3
    vbroadcastss %xmm12, %xmm12
    leaq OffsetM2(%rsp), %rdi
    vfmadd231ps (%rdi), %xmm12, %xmm0
    vfmadd231ps 16(%rdi), %xmm12, %xmm1
    vfmadd231ps 32(%rdi), %xmm12, %xmm2
    vfmadd231ps 48(%rdi), %xmm12, %xmm3
    leaq OffsetM3(%rsp), %rdi
    vaddps (%rdi), %xmm0, %xmm0
    vaddps 16(%rdi), %xmm1, %xmm1
    vaddps 32(%rdi), %xmm2, %xmm2
    vaddps 48(%rdi), %xmm3, %xmm3
    vmovss F32_N1p0(%rip), %xmm4
    vdivss %xmm15, %xmm4, %xmm4
    vbroadcastss %xmm4, %xmm4
    vmulps %xmm4, %xmm0, %xmm0
    vmulps %xmm4, %xmm1, %xmm1
    vmulps %xmm4, %xmm2, %xmm2
    vmulps %xmm4, %xmm3, %xmm3
    movq Offset_m_inv(%rsp), %rdi
    vmovaps %xmm0, (%rdi)
    vmovaps %xmm1, 16(%rdi)
    vmovaps %xmm2, 32(%rdi)
    vmovaps %xmm3, 48(%rdi)
    movl $1, %eax
Done:
    movq %rbp, %rsp
    pop %rbp
    ret
IsSing:
    xorl %eax, %eax
    jmp Done
