# Ch14_07 — AVX-512 4×4 F32 矩阵 × 多向量

## exe 功能
用 4×4 单精度矩阵与 11 个 `Vec4x1_F32` 向量，分别通过 C++ 和 AVX-512 计算矩阵-向量乘积 `b = m × a`；逐项打印两组结果（W/X/Y/Z），用 1e-12 阈值比较是否一致，并运行基准测试。

## 汇编代码功能
`Ch14_07_fasm.asm` / `Ch14_07_fasm.s` 实现：

```c
void MatVecMulF32_avx512(Vec4x1_F32* vec_b, const float* m,
    const Vec4x1_F32* vec_a, size_t num_vec);
```

- 先检查 `num_vec != 0`，并验证三个缓冲区均按 64 字节对齐（`test reg,3fh`），否则直接返回。
- `NVPI = 4`：每轮同时处理 4 个向量；`SIZEVEC = 16`（`Vec4x1_F32` 为 4 个 float）。
- 常量区定义两组 16 项 dword 置换索引：`MatIndCol0..3` 用于把 4×4 矩阵的每一列按 4 组复制到 zmm 的 16 个 lane；`VecIndW/X/Y/Z` 用于把 4 个向量的同名分量排列到 16 个 lane。
- 用 `vmovdqa32 zmm16..` 载入索引后，通过 `vpermd` 之类的置换指令生成列与分量的广播布局；随后用 SIMD 乘加一次算出 4 个矩阵-向量积（`zmm` 的每 4 个连续 lane 对应一个结果向量）。
- 结果写回 `vec_b`；剩余不足 4 个的向量用标量代码逐个处理。
- Windows x64 参数在 `rcx/rdx/r8/r9`，System V 在 `rdi/rsi/rdx/rcx`。
