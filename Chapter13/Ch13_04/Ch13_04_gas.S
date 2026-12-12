//------------------------------------------------------------------------------
// Ch13_04_gas.S  --  GNU as (GAS), AT&T syntax, System V AMD64
// Auto-converted from Ch13_04_fasm.s (NASM).  Do not edit by hand.
//------------------------------------------------------------------------------

    .equ IS_PixelBuffer, 0
    .equ IS_PixelMinVal, 8
    .equ IS_PixelMaxVal, 12
    .equ IS_NumPixels, 16
    .equ IS_NumPixelsInRange, 24
    .equ IS_PixelSum, 32
    .equ IS_PixelSumSquares, 40
    .equ IS_PixelMean, 48
    .equ IS_PixelStDev, 56
#include "ModX86Asm3eGAS.inc"
#include "cmpequ_int_gas.inc"
    .equ NSE, 64
    .text
    .extern CheckArgs
    .globl CalcImageStats_avx512
CalcImageStats_avx512:
    push %rdi
    call CheckArgs
    pop %rdi
    orl %eax, %eax
    jz Done
    movq IS_PixelBuffer(%rdi), %rdx
    movq IS_NumPixels(%rdi), %r8
    vpbroadcastb IS_PixelMinVal(%rdi), %zmm0
    vpbroadcastb IS_PixelMaxVal(%rdi), %zmm1
    vpxorq %zmm2, %zmm2, %zmm2
    vpxorq %zmm3, %zmm3, %zmm3
    xorq %r9, %r9
    leaq -NSE(%rdx,%r8), %rax
    subq $NSE, %rdx
    .balign 16
Loop1:
    addq $NSE, %rdx
    vmovdqa64 (%rdx), %zmm4
    vpcmpub $CMP_GE, %zmm0, %zmm4, %k1
    vpcmpub $CMP_LE, %zmm1, %zmm4, %k2
    kandq %k2, %k1, %k3
    vmovdqu8 %zmm4, %zmm5{%k3}{z}
    kmovq %k3, %r10
    popcntq %r10, %r10
    addq %r10, %r9
    vpxord %zmm16, %zmm16, %zmm16
    vpxord %zmm17, %zmm17, %zmm17
    vextracti64x2 $0, %zmm5, %xmm18
    vpmovzxbd %xmm18, %zmm18
    vpaddd %zmm18, %zmm16, %zmm16
    vpmulld %zmm18, %zmm18, %zmm18
    vpaddd %zmm18, %zmm17, %zmm17
    vextracti64x2 $1, %zmm5, %xmm18
    vpmovzxbd %xmm18, %zmm18
    vpaddd %zmm18, %zmm16, %zmm16
    vpmulld %zmm18, %zmm18, %zmm18
    vpaddd %zmm18, %zmm17, %zmm17
    vextracti64x2 $2, %zmm5, %xmm18
    vpmovzxbd %xmm18, %zmm18
    vpaddd %zmm18, %zmm16, %zmm16
    vpmulld %zmm18, %zmm18, %zmm18
    vpaddd %zmm18, %zmm17, %zmm17
    vextracti64x2 $3, %zmm5, %xmm18
    vpmovzxbd %xmm18, %zmm18
    vpaddd %zmm18, %zmm16, %zmm16
    vpmulld %zmm18, %zmm18, %zmm18
    vpaddd %zmm18, %zmm17, %zmm17
    vextracti32x8 $1, %zmm16, %ymm31
    vpaddd %ymm16, %ymm31, %ymm31
    vpmovzxdq %ymm31, %zmm31
    vpaddq %zmm31, %zmm2, %zmm2
    vextracti32x8 $1, %zmm17, %ymm31
    vpaddd %ymm17, %ymm31, %ymm31
    vpmovzxdq %ymm31, %zmm31
    vpaddq %zmm31, %zmm3, %zmm3
    cmpq %rax, %rdx
    jb Loop1
    vextracti64x4 $1, %zmm2, %ymm30
    vpaddq %ymm2, %ymm30, %ymm30
    vextracti64x2 $1, %ymm30, %xmm31
    vpaddq %xmm30, %xmm31, %xmm31
    vpextrq $0, %xmm31, %rax
    vpextrq $1, %xmm31, %r10
    addq %rax, %r10
    vextracti64x4 $1, %zmm3, %ymm30
    vpaddq %ymm3, %ymm30, %ymm30
    vextracti64x2 $1, %ymm30, %xmm31
    vpaddq %xmm30, %xmm31, %xmm31
    vpextrq $0, %xmm31, %rax
    vpextrq $1, %xmm31, %r11
    addq %rax, %r11
    movq %r9, IS_NumPixelsInRange(%rdi)
    movq %r10, IS_PixelSum(%rdi)
    movq %r11, IS_PixelSumSquares(%rdi)
    vcvtusi2sd %r9, %xmm16, %xmm16
    subq $1, %r9
    vcvtusi2sd %r9, %xmm16, %xmm17
    vcvtusi2sd %r10, %xmm18, %xmm18
    vcvtusi2sd %r11, %xmm19, %xmm19
    vmulsd %xmm19, %xmm16, %xmm0
    vmulsd %xmm18, %xmm18, %xmm1
    vsubsd %xmm1, %xmm0, %xmm2
    vmulsd %xmm17, %xmm16, %xmm3
    vdivsd %xmm3, %xmm2, %xmm4
    vdivsd %xmm16, %xmm18, %xmm0
    vmovsd %xmm0, IS_PixelMean(%rdi)
    vsqrtsd %xmm4, %xmm1, %xmm1
    vmovsd %xmm1, IS_PixelStDev(%rdi)
Done:
    vzeroupper
    ret
