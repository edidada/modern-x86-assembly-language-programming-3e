# Ch04_01 — 遍历 32 位整数数组求和

## exe 功能
用固定种子填充一个 20 元素的 `int32_t` 数组，分别用 C++（`SumElementsI32_cpp`）和汇编（`SumElementsI32_a`）求元素之和，并打印数组内容与 sum1/sum2 以便核对。

## 汇编代码功能
`Ch04_01_fasm.asm` / `Ch04_01_fasm.s` 实现 `int64_t SumElementsI32_a(const int32_t* x, size_t n)`：
- 用 `xor eax,eax` 清零 64 位累加器，并检查 `n == 0` 时直接返回。
- 将数组指针减 4（使循环内先 `add` 再取元素），循环中每次用 `movsxd` 把 32 位元素符号扩展到 64 位后累加，`n` 递减到 0 后返回累加结果。演示数组指针遍历与符号扩展累加。
