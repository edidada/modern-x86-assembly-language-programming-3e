# Ch04_05 — 数组比较并返回首个不匹配下标

## exe 功能
初始化两个各 10000 个 `int32_t` 元素的数组，覆盖 5 种场景：无效长度 `n=-10000`、首元素不同、中间元素不同、末尾元素不同、完全相同。对每种场景调用 C++ 与汇编版 `CompareArrays`，打印期望下标及两版结果。

## 汇编代码功能
`Ch04_05_fasm.asm` / `Ch04_05_fasm.s` 实现 `int64_t CompareArrays_a(const int32_t* x, const int32_t* y, int64_t n)`：
- `n <= 0` 直接返回 -1；否则把两个数组地址置入 rsi/rdi、长度置入 rcx，用 `repe cmpsd` 逐双字比较。
- 全部相等返回 n；发现不等则用 `n - rcx - 1` 计算首个不匹配元素的下标。MASM 版保存并恢复调用者的 rsi/rdi，NASM 版注释说明 rsi/rdi 已按 System V 约定指向两个数组。
