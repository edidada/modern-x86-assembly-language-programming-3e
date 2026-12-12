# Ch11_05 — 4×4 双精度矩阵乘法：FMA 与乘加分离

## exe 功能
与 Ch11_04 相同，但矩阵元素为 `double`（4×4）；C++ 和两个 AVX2 版本共产生 c1/c2/c3，打印并比较，随后运行基准测试。

## 汇编代码功能
`Ch11_05_fasm.asm` / `Ch11_05_fasm.s` 提供两个函数，把 b 的 4 行载入 ymm0～ymm3：
- `MatrixMul4x4F64a_avx2`：用 `vbroadcastsd` + `vmulpd` + `vfmadd231pd` 的融合乘加版；
- `MatrixMul4x4F64b_avx2`：用 `vmulpd` + `vaddpd` 的分离乘加版。
宏 `Mat4x4MulCalcRowF64a/b_M` 按行生成代码，结果写入 c。MASM 版用宏保存非易失 XMM 寄存器。
