# Ch11_02 — AVX2 单精度矩阵乘法（含尾部列掩码）

## exe 功能
计算 11×13 矩阵 a 与 13×19 矩阵 b 的乘积 c，分别用 C++ 和 AVX2 实现；用 `MatrixF32::IsEqual()`（epsilon=1e-9）比较并打印结果，保存矩阵到文件，随后运行基准测试。`Ch11_02_test.cpp` 提供 intrinsic 版实现供对照。

## 汇编代码功能
`Ch11_02_fasm.asm` / `Ch11_02_fasm.s` 实现 `void MatrixMulF32_avx2(float* c, const float* a, const float* b, const size_t* sizes)`：
- `sizes` 数组传入 c 的行数、列数和 a 的列数；`NSE=8`，每次对 c 的一行按 8 列分组，用广播 + packed FMA/乘加累加 `Σ a[i][k]*b[k][j:j+7]`。
- 用 `MaskMovLUT` 中的 8 种掩码配合 `vmaskmovps` 处理不足 8 列的尾部（c_ncols % 8），避免越界写；非易失寄存器通过宏保存/恢复。
