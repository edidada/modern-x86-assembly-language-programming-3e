# Ch08_03 — 打包按位与/或/异或

## exe 功能
对两组各 8 个 `uint16_t` 数据执行三种按位逻辑运算，分别调用 `AndU16_avx()`、`OrU16_avx()`、`XorU16_avx()`，并以十六进制字符串打印 a、b、c。

## 汇编代码功能
`Ch08_03_fasm.asm` / `Ch08_03_fasm.s` 实现三个 `void XxxU16_avx(XmmVal* c, const XmmVal* a, const XmmVal* b)`：
- `AndU16_avx`：`vpand` 逐位与；
- `OrU16_avx`：`vpor` 逐位或；
- `XorU16_avx`：`vpxor` 逐位异或。
每个函数用 `vmovdqa` 对齐载入 128 位数据，运算后用 `vmovdqa` 对齐写回 c。
