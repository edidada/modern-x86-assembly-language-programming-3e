# Ch03_03 — 内存寻址方式与质数查找表

## exe 功能
以只读查找表（25 个两位以内质数）为数据源，对索引 `i = -1 … g_NumPrimes_a` 调用 `MemAddressing_a()`。程序打印返回码和四个输出值，验证用不同寻址方式取到的都是同一个 `PrimeNums[i]`，最后输出有效元素之和 `g_SumPrimes_a`。索引越界时返回码为 0。

## 汇编代码功能
`Ch03_03_fasm.asm` / `Ch03_03_fasm.s` 定义：
- 只读数据 `PrimeNums`（MASM `.const` / NASM `.rdata`）和导出的 `g_NumPrimes_a`（元素个数）；可读写的 `g_SumPrimes_a`（初值 -9999，C++ 侧先清零）。
- `MemAddressing_a(int32_t i, int32_t* v1, int32_t* v2, int32_t* v3, int32_t* v4)`：先检查 `i` 是否在 `[0, g_NumPrimes_a)` 内；随后分别用「基址寄存器 + 手工偏移」「基址 + 变址」「基址 + 变址×比例因子」「基址 + 变址×比例 + 位移」四种方式读取 `PrimeNums[i]`，写入 v1～v4；其中最后一例通过 `r11 -= 42` 再 `+42` 演示位移；最后用 RIP 相对寻址把该值累加到 `g_SumPrimes_a`（NASM 版注释为 RIP relative），成功返回 1，索引非法返回 0。
