# Ch14_04 — AVX-512 计算协方差矩阵（F64）

## exe 功能
用 12 个变量、103 个观测值构造数据矩阵，分别用两种不同的 C++ 实现计算各变量均值与 12×12 协方差矩阵，打印变量均值与两个矩阵并比较结果是否一致，最后运行基准测试并把耗时写入文件。

## 汇编代码功能
`Ch14_04_fasm.asm` / `Ch14_04_fasm.s` 实现：

```c
void CalcCovMatF64_avx512(double* cov_mat, double* var_means,
    const double* x, size_t n_vars, size_t n_obvs);
```

Windows x64 下 `n_obvs` 通过栈传入（前 4 个参数在 `rcx/rdx/r8/r9`）；System V 下重新安排为 `rcx=cov_mat, rdx=var_means, r8=x, r9=n_vars, r10=n_obvs`。

计算分两阶段：

1. **变量均值**：对每一行 `i`（即变量 i 的 103 个观测），用 `vxorpd zmm0,zmm0,zmm0` 清零累加器，`vaddpd zmm0,zmm0,[r8+r11*8]` 按 8 个 double 一组累加；循环结束后水平归约成标量，再用标量循环处理剩余的观测值，最后除以 `n_obvs` 得到 `var_means[i]`。
2. **协方差矩阵**：对每个 `(i,j)`（`j >= i`），用 SIMD 累加 `(x[i][k]-mean_i)*(x[j][k]-mean_j)`，同样做向量归约与标量尾部处理，再除以 `n_obvs-1` 得到 `cov_mat[i][j]`；利用对称性令 `cov_mat[j][i] = cov_mat[i][j]`，不重复计算。

关键常量：`NSE = 8`（每次处理 8 个 F64）、`SF = 8`（元素字节大小）；`vcvtusi2sd` 把 `n_obvs` 和 `n_obvs-1` 转成 double 供除法使用。函数使用 `CreateFrame_M` 建立栈帧并保存非易失寄存器 `rbx/rsi/rdi/r12/r13`。
