# Ch02_02 — 32 位无符号整数按位运算

## exe 功能
以 `a=0xffffffff、b=0x12345678、c=0x87654321、d=0x55555555` 为输入，对比 C++ 版本 `BitOpsU32_cpp()` 与汇编版本 `BitOpsU32_a()` 计算 `~(((a & b) | c) ^ d)` 的结果。`DisplayResults()` 以十六进制输出两个结果；若两者不一致，会打印 `Compare check failed`。

## 汇编代码功能
- `Ch02_02_fasm.asm` / `Ch02_02_fasm.s` 实现 `unsigned int BitOpsU32_a(unsigned int a, unsigned int b, unsigned int c, unsigned int d)`。
- MASM 版依次使用 `and ecx,edx`、`or ecx,r8d`、`xor ecx,r9d`、`not ecx`，最后把结果放入 `eax` 返回；NASM 版以 System V 寄存器约定完成同样的运算。
- 演示按位与、或、异或、取反指令以及 32 位结果通过 `eax` 返回的方法。
