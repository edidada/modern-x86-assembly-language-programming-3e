//------------------------------------------------------------------------------
// Ch09_02_gas.S  --  GNU as (GAS), AT&T syntax, System V AMD64
// Auto-converted from Ch09_02_fasm.s (NASM).  Do not edit by hand.
//------------------------------------------------------------------------------

#include "ModX86Asm3eGAS.inc"
#include "cmpequ_fp_gas.inc"
    .text
    .globl PackedCompareF32_avx
PackedCompareF32_avx:
    vmovaps (%rsi), %ymm0
    vmovaps (%rdx), %ymm1
    vcmpps $CMP_EQ_OQ, %ymm1, %ymm0, %ymm2
    vmovaps %ymm2, (%rdi)
    vcmpps $CMP_NEQ_OQ, %ymm1, %ymm0, %ymm2
    vmovaps %ymm2, 32(%rdi)
    vcmpps $CMP_LT_OQ, %ymm1, %ymm0, %ymm2
    vmovaps %ymm2, 64(%rdi)
    vcmpps $CMP_LE_OQ, %ymm1, %ymm0, %ymm2
    vmovaps %ymm2, 96(%rdi)
    vcmpps $CMP_GT_OQ, %ymm1, %ymm0, %ymm2
    vmovaps %ymm2, 128(%rdi)
    vcmpps $CMP_GE_OQ, %ymm1, %ymm0, %ymm2
    vmovaps %ymm2, 160(%rdi)
    vcmpps $CMP_ORD_Q, %ymm1, %ymm0, %ymm2
    vmovaps %ymm2, 192(%rdi)
    vcmpps $CMP_UNORD_Q, %ymm1, %ymm0, %ymm2
    vmovaps %ymm2, 224(%rdi)
    vzeroupper
    ret
    .globl PackedCompareF64_avx
PackedCompareF64_avx:
    vmovapd (%rsi), %ymm0
    vmovapd (%rdx), %ymm1
    vcmppd $CMP_EQ_OQ, %ymm1, %ymm0, %ymm2
    vmovapd %ymm2, (%rdi)
    vcmppd $CMP_NEQ_OQ, %ymm1, %ymm0, %ymm2
    vmovapd %ymm2, 32(%rdi)
    vcmppd $CMP_LT_OQ, %ymm1, %ymm0, %ymm2
    vmovapd %ymm2, 64(%rdi)
    vcmppd $CMP_LE_OQ, %ymm1, %ymm0, %ymm2
    vmovapd %ymm2, 96(%rdi)
    vcmppd $CMP_GT_OQ, %ymm1, %ymm0, %ymm2
    vmovapd %ymm2, 128(%rdi)
    vcmppd $CMP_GE_OQ, %ymm1, %ymm0, %ymm2
    vmovapd %ymm2, 160(%rdi)
    vcmppd $CMP_ORD_Q, %ymm1, %ymm0, %ymm2
    vmovapd %ymm2, 192(%rdi)
    vcmppd $CMP_UNORD_Q, %ymm1, %ymm0, %ymm2
    vmovapd %ymm2, 224(%rdi)
    vzeroupper
    ret
