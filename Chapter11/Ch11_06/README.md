# Ch11_06 — AVX2 4×4 矩阵 × 4×1 向量（单精度）

## exe 功能
初始化一个 4×4 单精度矩阵和 10 个 `Vec4x1_F32` 向量，分别用 C++ 和 AVX2 计算 `b = m * a`，逐组打印两版输出向量 W/X/Y/Z 并比较，随后运行基准测试。

## 汇编代码功能
`Ch11_06_fasm.asm` / `Ch11_06_fasm.s` 实现 `void MatVecMulF32_avx2(Vec4x1_F32* vec_b, const float* m, const Vec4x1_F32* vec_a, size_t num_vec)`：
- 检查 `num_vec > 0` 和三个缓冲区 32 字节对齐，否则直接返回。
- 先用 `vunpcklps/vunpckhps/vmovlhps/vmovhlps` 宏 `Mat4x4TransposeF32_M` 转置 4×4 矩阵，使每个 ymm 寄存器保存一列；之后对每个输入向量广播各分量并用打包乘加一次得到输出向量的 4 个分量。
