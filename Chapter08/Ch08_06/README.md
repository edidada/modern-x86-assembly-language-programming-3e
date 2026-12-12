# Ch08_06 — 用 SIMD 字节扩展求数组总和与均值

## exe 功能
对 16384 个 16 字节对齐的 `uint8_t` 元素（固定种子生成），分别用 C++ 和 AVX 求 64 位总和 sum_x 及 double 均值 mean_x，打印两版的 rc、sum、mean。

## 汇编代码功能
`Ch08_06_fasm.asm` / `Ch08_06_fasm.s` 实现 `bool CalcMeanU8_avx(double* mean_x, uint64_t* sum_x, const uint8_t* x, uint32_t n)`：
- 检查 `n > 0`、n 是 64 的倍数且 x 按 16 字节对齐；用宏 `CreateFrame_M/SaveXmmRegs_M/EndProlog_M` 建立栈帧并保存非易失 XMM15。
- 每轮处理 64 个字节：用 `vpunpcklbw/vpunpckhbw` 把字节零扩展到字，再用 `vpaddw` 累加到多个字累加器，避免 8 位累加溢出；随后把字逐级扩展到双字、四字并归约为 64 位总和。
- 用 `vcvtsi2sd/vdivsd` 计算均值，sum 和 mean 分别写入指针；参数非法时返回 false。
