# Ch08_02 — SIMD 整数乘法的三种精度策略

## exe 功能
演示三组打包乘法并逐项打印输入与结果：
1. `MulI16_avx()`：8 对 16 位整数相乘，输出 8 个 32 位乘积（分两个 XmmVal 保存）；
2. `MulI32a_avx()`：4 对 32 位整数相乘，只保留低 32 位乘积；
3. `MulI32b_avx()`：取 32 位整数的偶数/奇数下标对相乘，输出 4 个完整 64 位乘积。

## 汇编代码功能
`Ch08_02_fasm.asm` / `Ch08_02_fasm.s`：
- `MulI16_avx`：`vpmullw` 得到低 16 位、`vpmulhw` 得到高 16 位，再用 `vpunpcklwd/vpunpckhwd` 交错组合成 4 个 32 位结果，分别写入 c[0]、c[1]。
- `MulI32a_avx`：单条 `vpmulld` 得到 4 个低 32 位乘积。
- `MulI32b_avx`：`vpmuldq` 对偶数位置的双字做 64 位乘法；再用 `vpsrldq` 右移 4 字节处理奇数位置，把两组 64 位结果写入 c[0]、c[1]。
