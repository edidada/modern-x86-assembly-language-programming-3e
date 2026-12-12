# Ch15_01 — AVX-512 通用奇数核一维卷积（F32）

## exe 功能
用固定种子生成 67 点单精度信号，以 5 点对称核 `{0.0625, 0.25, 0.375, 0.25, 0.0625}` 分别通过 C++ 和 AVX-512 做一维卷积；两版都成功时把原信号与两版输出保存成 CSV 风格结果文件并打印文件名，否则打印返回码，最后运行基准测试。

## 汇编代码功能
`Ch15_01_fasm.asm` / `Ch15_01_fasm.s` 实现：

```c
bool Convolve1D_F32_avx512(float* y, const float* x, const float* kernel,
    int64_t num_pts, int64_t kernel_size);
```

Windows x64 下 `kernel_size` 通过栈传入（前 4 个参数在 `rcx/rdx/r8/r9`）；System V 下参数重排为 `rcx=y, rdx=x, r8=kernel, r9=num_pts, r10=kernel_size`。

- **参数校验**：要求核长 ≥ 3、核长为奇数、`num_pts >= kernel_size`，否则 `xor eax,eax` 返回 false。
- 记 `ks2 = kernel_size/2`（对称核半径），结果定义为 `y[i] = Σ(k=-ks2..ks2) kernel[k+ks2] × x[i+k]`；序列两端（`i < ks2` 或 `i >= num_pts-ks2`）保持原值不做卷积。
- **四级尾部分段**：先按 `NSE=16`（zmm）一次算 16 个输出，剩余用 `NSE2=8`（ymm）、`NSE3=4`（xmm），最后 1 个点用标量。
- 每个输出段内用 FMA 累加：`vbroadcastss zmm2,real4 ptr [r8+r13*SF]` 把核系数广播，`vfmadd231ps zmm0,zmm2,[rdx+r12*SF]` 完成 `sum += kernel × x`；标量尾部用 `vfmadd231ss`。
- 结果用 `vmovups` 写回 `y`；`SF=4`，保存非易失寄存器 `rbx/rsi/rdi/r12/r13`。
