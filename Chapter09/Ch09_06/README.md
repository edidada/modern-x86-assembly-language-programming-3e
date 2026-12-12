# Ch09_06 — AVX 计算矩阵各列均值

## exe 功能
用固定种子初始化 21×15 的随机双精度矩阵，分别用 C++ 和 AVX 计算每列均值，打印矩阵、col_means1、col_means2，并在比较失败时输出 `MT::CompareVectorsFP() failed`。

## 汇编代码功能
`Ch09_06_fasm.asm` / `Ch09_06_fasm.s` 实现 `void CalcColMeansF64_avx(double* col_means, const double* x, size_t nrows, size_t ncols)`：
- 校验 nrows/ncols 非 0，用 `rep stosq` 把 col_means 清零；外层遍历行、内层遍历列。
- 每次按 `x[i][j]`（行主序）取数，用 4 路 `vaddpd` 一次更新 4 列的累加和，随后处理剩余 2 列或 1 列；最后把各列累加和除以 nrows 得到列均值。展示二维矩阵按列归约的 SIMD 模式。
