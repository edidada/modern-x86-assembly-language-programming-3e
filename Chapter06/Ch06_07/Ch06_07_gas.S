//------------------------------------------------------------------------------
// Ch06_07_gas.S  --  GNU as (GAS), AT&T syntax, System V AMD64
// Auto-converted from Ch06_07_fasm.s (NASM).  Do not edit by hand.
//------------------------------------------------------------------------------

#include "ModX86Asm3eGAS.inc"
    .section .rodata
F64_0p007184:
    .double 0.007184
F64_0p725:
    .double 0.725
F64_0p425:
    .double 0.425
F64_0p0235:
    .double 0.0235
F64_0p42246:
    .double 0.42246
F64_0p51456:
    .double 0.51456
F64_3600p0:
    .double 3600.0
F64_3p0:
    .double 3.0
    .equ STK_BSA3, 16
    .equ STK_TEMP1_F64, 8
    .equ STK_TEMP2_F64, 0
    .equ STK_LOCAL, 24
    .equ STK_PAD, 0
    .equ ARG_BSA_MEAN, 80
    .text
    .extern pow
    .globl CalcBSA_avx
CalcBSA_avx:
    push %rbp
    push %rbx
    push %r12
    push %r13
    push %r14
    push %r15
    subq $STK_LOCAL+STK_PAD, %rsp
    testl %edx, %edx
    jle BadVal
    movl %edx, %ebp
    movq %rdi, %r12
    movq %rsi, %r13
    movq %rcx, %r14
    movq %r8, %r15
    movq %r9, STK_BSA3(%rsp)
    movq $-8, %rbx
Loop1:
    addq $8, %rbx
    vmovsd (%r12,%rbx), %xmm0
    vmovsd F64_0p725(%rip), %xmm1
    call pow
    vmovsd %xmm0, STK_TEMP1_F64(%rsp)
    vmovsd (%r13,%rbx), %xmm0
    vmovsd F64_0p425(%rip), %xmm1
    call pow
    vmulsd STK_TEMP1_F64(%rsp), %xmm0, %xmm1
    vmulsd F64_0p007184(%rip), %xmm1, %xmm2
    vmovsd %xmm2, (%r14,%rbx)
    vmovsd (%r12,%rbx), %xmm0
    vmovsd F64_0p42246(%rip), %xmm1
    call pow
    vmovsd %xmm0, STK_TEMP2_F64(%rsp)
    vmovsd (%r13,%rbx), %xmm0
    vmovsd F64_0p51456(%rip), %xmm1
    call pow
    vmulsd STK_TEMP2_F64(%rsp), %xmm0, %xmm1
    vmulsd F64_0p0235(%rip), %xmm1, %xmm5
    vmovsd %xmm5, (%r15,%rbx)
    vmovsd (%r12,%rbx), %xmm0
    vmulsd (%r13,%rbx), %xmm0, %xmm1
    vdivsd F64_3600p0(%rip), %xmm1, %xmm2
    vsqrtsd %xmm2, %xmm2, %xmm3
    movq STK_BSA3(%rsp), %rax
    vmovsd %xmm3, (%rax,%rbx)
    vaddsd (%r14,%rbx), %xmm3, %xmm0
    vaddsd %xmm5, %xmm0, %xmm1
    vdivsd F64_3p0(%rip), %xmm1, %xmm2
    movq ARG_BSA_MEAN(%rsp), %rax
    vmovsd %xmm2, (%rax,%rbx)
    subl $1, %ebp
    jnz Loop1
    movl $1, %eax
Done:
    addq $STK_LOCAL+STK_PAD, %rsp
    pop %r15
    pop %r14
    pop %r13
    pop %r12
    pop %rbx
    pop %rbp
    ret
BadVal:
    xorl %eax, %eax
    jmp Done
