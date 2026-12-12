# Ch12_01 — AVX2 求 4×4 单精度矩阵逆矩阵

## exe 功能
对两个非奇异矩阵和一个奇异矩阵，分别用 C++ 和 AVX2 求逆；若成功则用原矩阵乘以逆矩阵得到验证矩阵（应接近单位阵），打印源矩阵、逆矩阵、验证矩阵；奇异时打印 `Matrix is singular`。随后运行基准测试。

## 汇编代码功能
`Ch12_01_fasm.asm` / `Ch12_01_fasm.s`：
- `Mat4x4MulF32_avx2(float* c, const float* a, const float* b)`：用宏 `Mat4x4MulCalcRowF32_M` 和 FMA 计算 4×4 矩阵乘法，用于验证逆矩阵。
- `bool Mat4x4InvF32_avx2(float* m_inv, const float* m, float epsilon)`：基于 Cayley-Hamilton 定理，先算 m²、m³、m⁴ 及各自的迹 t1～t4；用递推式求 c1～c4，以 `|c4| < epsilon` 判断奇异；最后按 `m_inv = -1/c4 * (m³ + c1·m² + c2·m + c3·I)` 计算逆矩阵。临时矩阵放在栈上，常量（单位阵、符号/绝对值掩码、系数）放在只读段。
