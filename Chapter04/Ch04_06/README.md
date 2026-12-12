# Ch04_06 — 数组复制与填充（串操作指令）

## exe 功能
演示两个数组操作：把含负数的 10 元素 `int32_t` 数组 a[] 复制到 b[] 并逐项打印；再把 10 元素 `int64_t` 数组全部填充为 -7 并打印结果。

## 汇编代码功能
`Ch04_06_fasm.asm` / `Ch04_06_fasm.s` 实现两个函数：
- `void CopyArrayI32_a(int32_t* b, const int32_t* a, size_t n)`：把源/目标地址放入 rsi/rdi、元素个数放入 rcx，用 `rep movsd` 批量复制 32 位元素。
- `void FillArrayI64_a(const int64_t* a, int64_t fill_val, size_t n)`：把填充值放入 rax、目标地址放入 rdi、个数放入 rcx，用 `rep stosq` 批量写入 64 位元素。MASM 版还演示了非易失寄存器 rsi/rdi 的保存与恢复。
