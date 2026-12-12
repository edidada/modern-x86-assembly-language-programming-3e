# Ch12_02 — AVX2 求 4×4 双精度矩阵逆矩阵

## exe 功能
与 Ch12_01 相同的两组非奇异矩阵 + 一组奇异矩阵测试，但元素为 `double`（epsilon=1e-9）；C++ 与 AVX2 各求逆并验证，打印逆矩阵/验证矩阵或奇异提示，随后运行基准测试。

## 汇编代码功能
`Ch12_02_fasm.asm` / `Ch12_02_fasm.s` 提供：
- `Mat4x4MulF64_avx2(double* c, const double* a, const double* b)`：用 `vbroadcastsd + vmulpd/vfmadd231pd` 的宏计算 4×4 双精度矩阵乘法。
- `bool Mat4x4InvF64_avx2(double* m_inv, const double* m, double epsilon)`：同样基于 Cayley-Hamilton：计算 m²/m³/m⁴ 的迹 t1～t4，递推 c1～c4，`|c4| < epsilon` 判奇异，最后按 `m_inv = -1/c4 * (m³ + c1·m² + c2·m + c3·I)` 求逆并写入 m_inv。
