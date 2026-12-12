# Ch11_08 — AVX2 计算协方差矩阵

## exe 功能
对 12 个变量、103 个观测的数据矩阵，分别用 C++（`CalcCovMatF64_cmd0/cmd1`）和 AVX2 计算各变量均值与 12×12 协方差矩阵；打印变量均值、两个协方差矩阵和 `CompareResults` 结论，随后运行基准测试。

## 汇编代码功能
`Ch11_08_fasm.asm` / `Ch11_08_fasm.s` 实现 `void CalcCovMatF64_avx2(double* cov_mat, double* var_means, const double* x, size_t n_vars, size_t n_obvs)`：
- `NSE=4`；先用打包加法 `vaddpd` 求每一行的和，经 `vextractf128/vaddpd/vhaddpd` 归约，尾部元素标量补算，除以 `n_obvs` 得变量均值。
- 再按协方差公式 `Σ((x[i][k]-mean_i)*(x[j][k]-mean_j))/(n_obvs-1)` 用打包乘加求 cov_mat[i][j]；利用矩阵对称性只算上三角，下三角直接赋 `cov_mat[j][i]`。
