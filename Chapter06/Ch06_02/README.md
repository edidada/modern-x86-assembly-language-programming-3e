# Ch06_02 — 栈帧布局与四个输出指针

## exe 功能
对两个各 6 个 `int64_t` 元素的数组 a[]、b[]，调用 `CalcSumProd_avx()` 计算两数组各自的元素和与元素连乘，输出 sum_a、sum_b、prod_a、prod_b，并先打印输入数组。

## 汇编代码功能
`Ch06_02_fasm.asm` 实现 `void CalcSumProd_avx(const int64_t* a, const int64_t* b, int32_t n, int64_t* sum_a, int64_t* sum_b, int64_t* prod_a, int64_t* prod_b)`：
- 演示复杂栈帧：`NUM_PUSHREG=4`（保存 rbp/rbx/r12/r13）、两块局部栈区加 16 字节对齐填充，用 `lea rbp,[rsp+STK_LOCAL2]` 定位帧指针，并把寄存器参数写入 home area。
- `n <= 0` 时直接结束；否则用公共偏移遍历两个数组，用 `add` 累加、`imul` 累乘，四个结果通过栈上取回的输出指针写回，最后按逆序弹出非易失寄存器。
函数名中的 `_avx` 来自章节示例命名，本例核心是栈帧与多指针参数管理。
