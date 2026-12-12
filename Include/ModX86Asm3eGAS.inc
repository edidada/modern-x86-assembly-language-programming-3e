//-----------------------------------------------------------------------------
// ModX86Asm3eGAS.inc
//-----------------------------------------------------------------------------

// Mark the stack as non-executable for Binutils 2.39+ (GNU as / ELF64).
// The NASM version's "default rel" has no GAS equivalent and is not needed:
// RIP-relative addressing is written explicitly at each memory operand.
    .section .note.GNU-stack,"",@progbits
