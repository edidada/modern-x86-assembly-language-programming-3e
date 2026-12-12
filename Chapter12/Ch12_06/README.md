# Ch12_06 — AVX2 双精度一维卷积（核长固定为 5）

## exe 功能
与 Ch12_04 相同的 67 点双精度信号和 5 点核卷积，函数接口固定 KS=5；C++ 与 AVX2 结果保存到结果文件，随后运行基准测试。

## 汇编代码功能
`Ch12_06_fasm.asm` / `Ch12_06_fasm.s` 实现 `bool Convolve1D_Ks5_F64_avx2(double* y, const double* x, const double* kernel, int64_t num_pts)`：
- 检查 `num_pts >= 5`；用 `vbroadcastsd` 将 5 个核系数广播到 ymm0～ymm4。
- 主循环 `NSE=4`，对每个输出组用 5 次 `vmulpd/vfmadd231pd`（对应 x[k-2…k+2]）累加；尾部用 2 路和标量循环收尾。
