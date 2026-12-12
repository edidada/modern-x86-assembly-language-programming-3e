# Ch08_04 — 打包 16 位整数的左移、逻辑右移与算术右移

## exe 功能
对一组 8 个 16 位数据分别按指定位数执行三种移位：左移 8 位（`SllU16_avx()`）、逻辑右移 4 位（`SrlU16_avx()`）、算术右移 4 位（`SraU16_avx()`），以十六进制输出输入和结果，便于比较逻辑右移与算术右移对负数的不同处理。

## 汇编代码功能
`Ch08_04_fasm.asm` / `Ch08_04_fasm.s` 实现三个 `void XxxU16_avx(XmmVal* c, const XmmVal* a, uint32_t count)`：
- 用 `vmovd` 把 32 位移位计数从整型参数搬到 xmm1；
- `vpsllw` 执行按字逻辑左移，`vpsrlw` 按字逻辑右移（高位补 0），`vpsraw` 按字算术右移（高位补符号位）；
- 结果用 `vmovdqa` 写回 c。
