# Ch14_05 — AVX-512 F32 通用矩阵乘法

## exe 功能
随机初始化 11×13 矩阵 A、13×19 矩阵 B 和两个 11×19 结果矩阵，分别用 C++ 和 AVX-512 计算 `C = A × B`，比较两版结果（误差阈值 1e-9）并打印是否通过，把矩阵和结果保存到文件，最后运行基准测试。

## 汇编代码功能
`Ch14_05_fasm.asm` / `Ch14_05_fasm.s` 实现：

```c
void MatrixMulF32_avx512(float* c, const float* a, const float* b,
    const size_t* sizes);
```

`sizes` 数组依次保存 `c_nrows`、`c_ncols`、`a_ncols`。Windows x64 下三个指针/数组参数在 `rcx/rdx/r8`，`sizes` 在栈上；System V 下通过 `rdi/rsi/rdx/rcx` 传入后重新安排。

- `NSE = 16`（zmm 一次容纳 16 个 float）、`SF = 4`（float 字节大小）、`NSE_MOD = 0x0f`。
- 计算 `num_residual_cols = c_ncols % 16`，用 `shl` + `sub` 生成 `2^n - 1` 的掩码并 `kmovw k1,eax`，用于余下列的掩码加载与存储。
- 三重循环遍历 `i`（行）、`j`（列块）、`k`（累加维度）。核心指令是 `vfmadd231ps zmm2,zmm0,[rsi]`：`zmm0` 为广播的 `a[i][k]`，`[rsi]` 指向 `b[k][j:j+15]`，`zmm2` 累加乘积和。
- 列数不足 16 的尾部使用 `vfmadd231ps zmm2,zmm0,zmm1` 配合掩码寄存器 `k1`，只更新有效通道。
- 使用 `CreateFrame_M` 保存 `rbx/rsi/rdi/r12-r15`；`rax=i, rbx=&a[i][0], rsi=&b[k][j], r10=k, r12=余下列数, r13=c_nrows, r14=c_ncols, r15=a_ncols`。
