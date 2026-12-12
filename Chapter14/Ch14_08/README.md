# Ch14_08 — AVX-512 4×4 F64 矩阵 × 多向量

## exe 功能
与 Ch14_07 对应的双精度版本：用 4×4 double 矩阵与 11 个 `Vec4x1_F64` 向量，分别由 C++ 和 AVX-512 计算 `b = m × a`，打印并比较 W/X/Y/Z 结果（阈值 1e-12），最后运行基准测试。

## 汇编代码功能
`Ch14_08_fasm.asm` / `Ch14_08_fasm.s` 实现：

```c
void MatVecMulF64_avx512(Vec4x1_F64* vec_b, const double* m,
    const Vec4x1_F64* vec_a, size_t num_vec);
```

- 同样先检查 `num_vec != 0` 和三个缓冲区 64 字节对齐，不满足则直接返回。
- `NVPI = 2`：zmm 可容纳 8 个 double，因此每轮处理 2 个向量；`SIZEVEC = 32`（`Vec4x1_F64` 为 4 个 double）。
- 常量区定义两组 8 项 qword 索引：`MatIndCol0..3` 把矩阵每列复制成 2 组，`VecIndW/X/Y/Z` 把 2 个向量的同名分量排布到 8 个 lane。
- 用 `vmovdqa64 zmm20..` 载入索引，通过 `vpermq` 等置换指令整理矩阵列与向量分量，再用 SIMD 乘加一次算出 2 个矩阵-向量积；每 4 个连续 lane 构成一个结果向量。
- 结果写回 `vec_b`；若向量数为奇数，最后一个向量用标量代码处理。
- Windows x64 参数在 `rcx/rdx/r8/r9`，System V 在 `rdi/rsi/rdx/rcx`。
