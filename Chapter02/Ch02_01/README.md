# Ch02_01 — 32 位整数加减表达式

## exe 功能
演示 C++ 如何调用汇编函数。程序取 `a=10、b=40、c=9、d=6`，分别用 C++ 表达式和汇编函数计算 `(a + b) - (c + d) + 7`（结果 42），再由 `DisplayResults()` 打印输入和两个结果，便于核对两种方式是否一致。

## 汇编代码功能
- `Ch02_01_fasm.asm`（MASM）与 `Ch02_01_fasm.s`（NASM）实现 `int AddSubI32_a(int a, int b, int c, int d)`。
- Windows x64 调用约定下，前 4 个 32 位参数依次放在 `ecx/edx/r8d/r9d`。汇编直接在这些寄存器上运算：`ecx = a+b`，`r8d = c+d`，`ecx -= r8d`，`ecx += 7`，最后 `eax = ecx` 作为返回值。
- 该例展示了 C++ 与汇编代码之间的参数传递、寄存器使用和 `extern "C"` 链接方式。
