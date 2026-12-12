//------------------------------------------------------------------------------
// Ch14_02_gas.S  --  GNU as (GAS), AT&T syntax, System V AMD64
// Auto-converted from Ch14_02_fasm.s (NASM).  Do not edit by hand.
//------------------------------------------------------------------------------

#include "ModX86Asm3eGAS.inc"
#include "cmpequ_fp_gas.inc"
    .text
    .globl PackedCompareF32_avx512
PackedCompareF32_avx512:
    vmovaps (%rsi), %zmm0
    vmovaps (%rdx), %zmm1
    vcmpps $CMP_EQ_OQ, %zmm1, %zmm0, %k1
    kmovw %k1, (%rdi)
    vcmpps $CMP_NEQ_OQ, %zmm1, %zmm0, %k1
    kmovw %k1, 2(%rdi)
    vcmpps $CMP_LT_OQ, %zmm1, %zmm0, %k1
    kmovw %k1, 4(%rdi)
    vcmpps $CMP_LE_OQ, %zmm1, %zmm0, %k1
    kmovw %k1, 6(%rdi)
    vcmpps $CMP_GT_OQ, %zmm1, %zmm0, %k1
    kmovw %k1, 8(%rdi)
    vcmpps $CMP_GE_OQ, %zmm1, %zmm0, %k1
    kmovw %k1, 10(%rdi)
    vcmpps $CMP_ORD_Q, %zmm1, %zmm0, %k1
    kmovw %k1, 12(%rdi)
    vcmpps $CMP_UNORD_Q, %zmm1, %zmm0, %k1
    kmovw %k1, 14(%rdi)
    vzeroupper
    ret
    .globl PackedCompareF64_avx512
PackedCompareF64_avx512:
    vmovapd (%rsi), %zmm0
    vmovapd (%rdx), %zmm1
    vcmppd $CMP_EQ_OQ, %zmm1, %zmm0, %k1
    kmovb %k1, (%rdi)
    vcmppd $CMP_NEQ_OQ, %zmm1, %zmm0, %k1
    kmovb %k1, 1(%rdi)
    vcmppd $CMP_LT_OQ, %zmm1, %zmm0, %k1
    kmovb %k1, 2(%rdi)
    vcmppd $CMP_LE_OQ, %zmm1, %zmm0, %k1
    kmovb %k1, 3(%rdi)
    vcmppd $CMP_GT_OQ, %zmm1, %zmm0, %k1
    kmovb %k1, 4(%rdi)
    vcmppd $CMP_GE_OQ, %zmm1, %zmm0, %k1
    kmovb %k1, 5(%rdi)
    vcmppd $CMP_ORD_Q, %zmm1, %zmm0, %k1
    kmovb %k1, 6(%rdi)
    vcmppd $CMP_UNORD_Q, %zmm1, %zmm0, %k1
    kmovb %k1, 7(%rdi)
    vzeroupper
    ret
