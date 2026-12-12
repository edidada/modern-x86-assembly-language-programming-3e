# Ch15_02 — AVX-512 通用奇数核一维卷积（F64）

## exe 功能
与 Ch15_01 对应的双精度版本：67 点 double 信号与 5 点对称核，C++ 与 AVX-512 各算一遍一维卷积，打印两版返回码并把信号及结果保存到文件，随后运行基准测试。

## 汇编代码功能
`Ch15_02_fasm.asm` / `Ch15_02_fasm.s` 实现：

```c
bool Convolve1D_F64_avx512(double* y, const double* x, const double* kernel,
    int64_t num_pts, int64_t kernel_size);
```

参数传递与寄存器分工和 Ch15_01 相同（`kernel_size` 在 Windows x64 下来自栈，在 System V 下经 `r8` 传入后重排到 `r10`）。

- 校验规则一致：核长 ≥ 3 且为奇数，`num_pts >= kernel_size`，失败返回 false。
- `ks2 = kernel_size/2`，`y[i] = Σ(k=-ks2..ks2) kernel[k+ks2] × x[i+k]`，两端各 `ks2` 个点不参与卷积。
- 分段粒度按 double 减半：`NSE=8`（zmm）、`NSE2=4`（ymm）、`NSE3=2`（xmm）、最后 1 点标量；`SF=8`。
- 核心为 `vbroadcastsd` 广播核系数 + `vfmadd231pd` 乘加累加，标量尾部用 `vfmadd231sd`，以 `vmovupd` 写回结果。
- 使用 `CreateFrame_M` 保存 `rbx/rsi/rdi/r12/r13`。
