# Ch08_05 — 用 SIMD 求 1000 万字节数组的最小值与最大值

## exe 功能
用固定种子填充 1000 万个 16 字节对齐的 `uint8_t` 元素，分别用 C++ 和 AVX 求全局最小值/最大值，打印 rc、min、max 供对比。数组长度要求是 16 的整数倍。

## 汇编代码功能
`Ch08_05_fasm.asm` / `Ch08_05_fasm.s` 实现 `bool CalcMinMaxU8_avx(uint8_t* x_min, uint8_t* x_max, const uint8_t* x, size_t n)`：
- 校验 `n > 0`、n 是 16 的倍数且 x 按 16 字节对齐，否则返回 false。
- 初始化打包最小值寄存器为全 1（`vpcmpeqb`）、最大值寄存器为全 0（`vpxor`）；循环用对齐载入 + `vpminub/vpmaxub` 更新 16 个字节通道的极值。
- 循环结束后用 `vpsrldq` 移位配合 `vpminub/vpmaxub` 逐级归约（16→8→4→2→1 字节），把最终最小值和最大值写入输出指针。
