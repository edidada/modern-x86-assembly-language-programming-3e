# Ch11_04 — 4×4 单精度矩阵乘法：FMA 与乘加分离

## exe 功能
随机初始化两个 4×4 单精度矩阵，分别用 C++、`MatrixMul4x4F32a_avx2()`、`MatrixMul4x4F32b_avx2()` 计算乘积 c1/c2/c3，打印 a、b、c1、c2、c3 并做两轮比较，随后运行基准测试。

## 汇编代码功能
`Ch11_04_fasm.asm` / `Ch11_04_fasm.s` 提供两个函数，均把矩阵 b 的 4 行载入 xmm0～xmm3，再用 `vbroadcastss` 广播 a 的每行元素：
- `MatrixMul4x4F32a_avx2`：用 `vmulps` + `vfmadd231ps` 融合乘加计算每一行结果；
- `MatrixMul4x4F32b_avx2`：用分离的 `vmulps` 与 `vaddps` 完成相同计算。
每行用宏 `Mat4x4MulCalcRowF32a/b_M` 生成，结果写回 c 的对应行，对比 FMA 与传统乘加的精度/性能差异。
