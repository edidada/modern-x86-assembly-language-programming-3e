# Ch11_07 — AVX2 4×4 矩阵 × 4×1 向量（双精度）

## exe 功能
与 Ch11_06 相同，但使用 `double`（4×4 矩阵 + 10 个 `Vec4x1_F64`）；C++ 与 AVX2 结果逐向量打印并比较，随后运行基准测试。

## 汇编代码功能
`Ch11_07_fasm.asm` / `Ch11_07_fasm.s` 实现 `void MatVecMulF64_avx2(Vec4x1_F64* vec_b, const double* m, const Vec4x1_F64* vec_a, size_t num_vec)`：
- 检查参数合法性（数量非 0、三个缓冲区 32 字节对齐），并用宏保存非易失 XMM6/XMM7。
- `Mat4x4TransposeF64_M` 用 `vunpcklpd/vunpckhpd/vperm2f128` 完成 4×4 双精度矩阵转置；转置后每个 ymm 保存一列，便于用广播 + 打包乘加对每个输入向量一次算出 4 个输出分量。
