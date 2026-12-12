# Ch12_04 — AVX2 双精度一维卷积（任意奇数核长）

## exe 功能
与 Ch12_03 相同的一维卷积测试（67 点信号、5 点核），但所有数据为 `double`；C++ 与 AVX2 结果保存到结果文件，随后运行基准测试。

## 汇编代码功能
`Ch12_04_fasm.asm` / `Ch12_04_fasm.s` 实现 `bool Convolve1D_F64_avx2(double* y, const double* x, const double* kernel, int64_t num_pts, int64_t kernel_size)`：
- 参数校验同 F32 版（奇数核长且 >=3、点数不少于核长）。
- `NSE=4`，用 `vbroadcastsd` 广播核系数，`vmulpd/vfmadd231pd` 累加 4 个 double 通道；尾部依次用 `NSE2=2` 和标量循环处理，结果写入 y。
