# Ch14_06 — AVX-512 F64 通用矩阵乘法

## exe 功能
与 Ch14_05 结构相同，但使用 double：计算 11×13 矩阵 A 与 13×19 矩阵 B 的乘积，将 AVX-512 结果与 C++ 结果按 1e-9 阈值比较，打印比较结果、保存矩阵到文件并运行基准测试。

## 汇编代码功能
`Ch14_06_fasm.asm` / `Ch14_06_fasm.s` 实现：

```c
void MatrixMulF64_avx512(double* c, const double* a, const double* b,
    const size_t* sizes);
```

参数传递与寄存器分工和 Ch14_05 一致（`sizes[0]=c_nrows, sizes[1]=c_ncols, sizes[2]=a_ncols`），差异在于：

- `NSE = 8`（zmm 一次 8 个 double）、`SF = 8`、`NSE_MOD = 0x07`。
- 余下列掩码通过 `kmovb k1,eax` 保存到 8 位 opmask 寄存器。
- 主循环用 `vfmadd231pd zmm2,zmm0,[rsi]` 完成广播标量 `a[i][k]` 与 `b[k][j:j+7]` 的乘加累加；尾部用带 `k1` 掩码的 FMA 指令只写有效列。
- 同样用 `CreateFrame_M` 建立栈帧并保存 `rbx/rsi/rdi/r12-r15`，按行、列块、累加维度三重循环遍历。
