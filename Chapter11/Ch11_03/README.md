# Ch11_03 — AVX2 双精度矩阵乘法（含尾部列掩码）

## exe 功能
与 Ch11_02 相同的 11×13 × 13×19 矩阵乘法，但使用 `double` 元素（MatrixF64）；C++ 与 AVX2 结果按 epsilon=1e-9 比较，保存矩阵并运行基准测试。`Ch11_03_test.cpp` 是 intrinsic 对照版。

## 汇编代码功能
`Ch11_03_fasm.asm` / `Ch11_03_fasm.s` 实现 `void MatrixMulF64_avx2(double* c, const double* a, const double* b, const size_t* sizes)`：
- `NSE=4`，一次处理 c 一行的 4 列；用 `vbroadcastsd` 广播 a[i][k]，再用 `vfmadd231pd/vmulpd+vaddpd` 累加到 4 个 double 通道。
- `MaskMovLUT`（4 种 qword 掩码）配合 `vmaskmovpd` 处理尾部列数 `c_ncols % 4`；尺寸与寄存器用法与 F32 版对应，只是元素宽度和通道数不同。
