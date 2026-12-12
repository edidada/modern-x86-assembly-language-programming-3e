# Ch11_01 — AVX2 最小二乘直线拟合

## exe 功能
生成 59 个随机 `(x,y)` 点，分别用 C++ 和 AVX2 计算最小二乘回归直线的斜率 slope 与截距 intercept，打印 m1/b1（C++）和 m2/b2（汇编）；随后运行基准测试。

## 汇编代码功能
`Ch11_01_fasm.asm` / `Ch11_01_fasm.s` 实现 `void CalcLeastSquares_avx2(double* m, double* b, const double* x, const double* y, size_t n, double epsilon)`：
- 先把 m、b 置 0（错误值）；`n < 2` 或 x/y 未按 32 字节对齐则直接返回。
- `NSE=8`，用打包双精度累加 `Σx、Σy、Σx²、Σxy`；`ReducePD_M` 宏用 `vextractf128/vaddpd/vhaddpd` 把 4 路部分和归约为标量，不足 8 的尾部元素用标量循环补算。
- 按最小二乘公式求 slope、intercept；当分母绝对值小于 epsilon 时保持 m/b 为 0，避免除零或数值不稳定。
