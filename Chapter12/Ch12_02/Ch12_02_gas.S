//------------------------------------------------------------------------------
// Ch12_02_gas.S  --  GNU as (GAS), AT&T syntax, System V AMD64
// Auto-converted from Ch12_02_fasm.s (NASM).  Do not edit by hand.
//------------------------------------------------------------------------------

#include "ModX86Asm3eGAS.inc"
    .section .rodata
    .balign 32
Mat4x4I:
    .double 1.0, 0.0, 0.0, 0.0
    .double 0.0, 1.0, 0.0, 0.0
    .double 0.0, 0.0, 1.0, 0.0
    .double 0.0, 0.0, 0.0, 1.0
F64_SignBitMask:
    .rept 2
    .quad 0x8000000000000000
    .endr
F64_AbsMask:
    .rept 2
    .quad 0x7fffffffffffffff
    .endr
F64_1p0:
    .double 1.0
F64_N1p0:
    .double -1.0
F64_N0p5:
    .double -0.5
F64_N0p333:
    .double -0.33333333333333
F64_N0p25:
    .double -0.25
    .text
    .globl Mat4x4MulF64_avx2
Mat4x4MulF64_avx2:
    vmovapd (%rdx), %ymm0
    vmovapd 32(%rdx), %ymm1
    vmovapd 64(%rdx), %ymm2
    vmovapd 96(%rdx), %ymm3
    vbroadcastsd 0(%rsi), %ymm5
    vmulpd %ymm0, %ymm5, %ymm4
    vbroadcastsd 0+8(%rsi), %ymm5
    vfmadd231pd %ymm1, %ymm5, %ymm4
    vbroadcastsd 0+16(%rsi), %ymm5
    vfmadd231pd %ymm2, %ymm5, %ymm4
    vbroadcastsd 0+24(%rsi), %ymm5
    vfmadd231pd %ymm3, %ymm5, %ymm4
    vmovapd %ymm4, 0(%rdi)
    vbroadcastsd 32(%rsi), %ymm5
    vmulpd %ymm0, %ymm5, %ymm4
    vbroadcastsd 32+8(%rsi), %ymm5
    vfmadd231pd %ymm1, %ymm5, %ymm4
    vbroadcastsd 32+16(%rsi), %ymm5
    vfmadd231pd %ymm2, %ymm5, %ymm4
    vbroadcastsd 32+24(%rsi), %ymm5
    vfmadd231pd %ymm3, %ymm5, %ymm4
    vmovapd %ymm4, 32(%rdi)
    vbroadcastsd 64(%rsi), %ymm5
    vmulpd %ymm0, %ymm5, %ymm4
    vbroadcastsd 64+8(%rsi), %ymm5
    vfmadd231pd %ymm1, %ymm5, %ymm4
    vbroadcastsd 64+16(%rsi), %ymm5
    vfmadd231pd %ymm2, %ymm5, %ymm4
    vbroadcastsd 64+24(%rsi), %ymm5
    vfmadd231pd %ymm3, %ymm5, %ymm4
    vmovapd %ymm4, 64(%rdi)
    vbroadcastsd 96(%rsi), %ymm5
    vmulpd %ymm0, %ymm5, %ymm4
    vbroadcastsd 96+8(%rsi), %ymm5
    vfmadd231pd %ymm1, %ymm5, %ymm4
    vbroadcastsd 96+16(%rsi), %ymm5
    vfmadd231pd %ymm2, %ymm5, %ymm4
    vbroadcastsd 96+24(%rsi), %ymm5
    vfmadd231pd %ymm3, %ymm5, %ymm4
    vmovapd %ymm4, 96(%rdi)
    vzeroupper
    ret
    .equ OffsetM2, 0
    .equ OffsetM3, 128
    .equ OffsetM4, 256
    .equ Offset_m_inv, 384
    .equ Offset_m, 392
    .equ Offset_epsilon, 400
    .equ OffsetExtra, 408
    .equ StkSizeLocal, 416
    .globl Mat4x4InvF64_avx2
Mat4x4InvF64_avx2:
    push %rbp
    movq %rsp, %rbp
    andq $0x0ffffffffffffffe0, %rsp
    subq $StkSizeLocal, %rsp
    movq %rdi, Offset_m_inv(%rsp)
    movq %rsi, Offset_m(%rsp)
    vmovsd %xmm0, Offset_epsilon(%rsp)
    leaq OffsetM2(%rsp), %rdi
    movq %rsi, %rdx
    call Mat4x4MulF64_avx2
    leaq OffsetM3(%rsp), %rdi
    leaq OffsetM2(%rsp), %rsi
    movq Offset_m(%rsp), %rdx
    call Mat4x4MulF64_avx2
    leaq OffsetM4(%rsp), %rdi
    leaq OffsetM3(%rsp), %rsi
    movq Offset_m(%rsp), %rdx
    call Mat4x4MulF64_avx2
    movq Offset_m(%rsp), %rdi
    vmovsd (%rdi), %xmm0
    vmovsd 40(%rdi), %xmm1
    vaddsd 80(%rdi), %xmm0, %xmm0
    vaddsd 120(%rdi), %xmm1, %xmm1
    vaddsd %xmm1, %xmm0, %xmm0
    vmovsd %xmm0, %xmm0, %xmm8
    leaq OffsetM2(%rsp), %rdi
    vmovsd (%rdi), %xmm0
    vmovsd 40(%rdi), %xmm1
    vaddsd 80(%rdi), %xmm0, %xmm0
    vaddsd 120(%rdi), %xmm1, %xmm1
    vaddsd %xmm1, %xmm0, %xmm0
    vmovsd %xmm0, %xmm0, %xmm9
    leaq OffsetM3(%rsp), %rdi
    vmovsd (%rdi), %xmm0
    vmovsd 40(%rdi), %xmm1
    vaddsd 80(%rdi), %xmm0, %xmm0
    vaddsd 120(%rdi), %xmm1, %xmm1
    vaddsd %xmm1, %xmm0, %xmm0
    vmovsd %xmm0, %xmm0, %xmm10
    leaq OffsetM4(%rsp), %rdi
    vmovsd (%rdi), %xmm0
    vmovsd 40(%rdi), %xmm1
    vaddsd 80(%rdi), %xmm0, %xmm0
    vaddsd 120(%rdi), %xmm1, %xmm1
    vaddsd %xmm1, %xmm0, %xmm0
    vmovsd %xmm0, %xmm0, %xmm11
    vxorpd F64_SignBitMask(%rip), %xmm8, %xmm12
    vmulsd %xmm8, %xmm12, %xmm13
    vaddsd %xmm9, %xmm13, %xmm13
    vmulsd F64_N0p5(%rip), %xmm13, %xmm13
    vmulsd %xmm8, %xmm13, %xmm14
    vmulsd %xmm9, %xmm12, %xmm0
    vaddsd %xmm0, %xmm14, %xmm14
    vaddsd %xmm10, %xmm14, %xmm14
    vmulsd F64_N0p333(%rip), %xmm14, %xmm14
    vmulsd %xmm8, %xmm14, %xmm15
    vmulsd %xmm9, %xmm13, %xmm0
    vmulsd %xmm10, %xmm12, %xmm1
    vaddsd %xmm1, %xmm0, %xmm2
    vaddsd %xmm2, %xmm15, %xmm15
    vaddsd %xmm11, %xmm15, %xmm15
    vmulsd F64_N0p25(%rip), %xmm15, %xmm15
    vandpd F64_AbsMask(%rip), %xmm15, %xmm0
    vcomisd Offset_epsilon(%rsp), %xmm0
    setpb %al
    setbb %ah
    orb %ah, %al
    jnz IsSing
    vbroadcastsd %xmm14, %ymm14
    leaq Mat4x4I(%rip), %rdi
    vmulpd (%rdi), %ymm14, %ymm0
    vmulpd 32(%rdi), %ymm14, %ymm1
    vmulpd 64(%rdi), %ymm14, %ymm2
    vmulpd 96(%rdi), %ymm14, %ymm3
    vbroadcastsd %xmm13, %ymm13
    movq Offset_m(%rsp), %rdi
    vfmadd231pd (%rdi), %ymm13, %ymm0
    vfmadd231pd 32(%rdi), %ymm13, %ymm1
    vfmadd231pd 64(%rdi), %ymm13, %ymm2
    vfmadd231pd 96(%rdi), %ymm13, %ymm3
    vbroadcastsd %xmm12, %ymm12
    leaq OffsetM2(%rsp), %rdi
    vfmadd231pd (%rdi), %ymm12, %ymm0
    vfmadd231pd 32(%rdi), %ymm12, %ymm1
    vfmadd231pd 64(%rdi), %ymm12, %ymm2
    vfmadd231pd 96(%rdi), %ymm12, %ymm3
    leaq OffsetM3(%rsp), %rdi
    vaddpd (%rdi), %ymm0, %ymm0
    vaddpd 32(%rdi), %ymm1, %ymm1
    vaddpd 64(%rdi), %ymm2, %ymm2
    vaddpd 96(%rdi), %ymm3, %ymm3
    vmovsd F64_N1p0(%rip), %xmm4
    vdivsd %xmm15, %xmm4, %xmm4
    vbroadcastsd %xmm4, %ymm4
    vmulpd %ymm4, %ymm0, %ymm0
    vmulpd %ymm4, %ymm1, %ymm1
    vmulpd %ymm4, %ymm2, %ymm2
    vmulpd %ymm4, %ymm3, %ymm3
    movq Offset_m_inv(%rsp), %rdi
    vmovapd %ymm0, (%rdi)
    vmovapd %ymm1, 32(%rdi)
    vmovapd %ymm2, 64(%rdi)
    vmovapd %ymm3, 96(%rdi)
    movl $1, %eax
Done:
    vzeroupper
    movq %rbp, %rsp
    pop %rbp
    ret
IsSing:
    xorl %eax, %eax
    jmp Done
