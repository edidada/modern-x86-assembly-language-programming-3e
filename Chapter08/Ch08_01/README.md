# Ch08_01 — 打包 16 位整数的环绕与饱和加减

## exe 功能
以 8 个 `int16_t` 通道的 XmmVal 数据为输入，分别演示加法和减法：
- `AddI16_avx()` 输出环绕加法结果 c1 和饱和加法结果 c2；
- `SubI16_avx()` 输出环绕减法结果 c1 和饱和减法结果 c2。
测试数据包含接近 ±32767 的边界值，便于观察越界时的行为差异。

## 汇编代码功能
`Ch08_01_fasm.asm` / `Ch08_01_fasm.s`：
- `void AddI16_avx(XmmVal* c1, XmmVal* c2, const XmmVal* a, const XmmVal* b)`：`vpaddw` 做环绕（wraparound）加法，`vpaddsw` 做饱和（saturating）加法。
- `void SubI16_avx(...)`：`vpsubw` 环绕减法，`vpsubsw` 饱和减法。
输入用 `vmovdqa` 对齐载入，两个结果分别写入 c1、c2 指向的 XmmVal。
