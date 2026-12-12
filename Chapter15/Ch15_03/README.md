# Ch15_03 — AVX-512 固定 5 点核一维卷积（F32）

## exe 功能
针对 5 点对称核 `{0.0625, 0.25, 0.375, 0.25, 0.0625}` 的专用卷积示例。程序对 67 点单精度信号分别调用 C++ 版与 AVX-512 版 `Convolve1D_Ks5_F32`，保存原信号和两版结果到文件，并运行基准测试。

## 汇编代码功能
`Ch15_03_fasm.asm` / `Ch15_03_fasm.s` 实现：

```c
bool Convolve1D_Ks5_F32_avx512(float* y, const float* x,
    const float* kernel, int64_t num_pts);
```

相比 Ch15_01，核长固定为 5，不再传入 `kernel_size`，因此循环开销更低。

- 仅校验 `num_pts >= KS(=5)`；`KS2=2` 为核半径，`y[i] = Σ(k=-2..2) kernel[k+2]×x[i+k]`，首尾各 2 点不卷积。
- 初始化时用 5 条 `vbroadcastss` 把 `kernel[0..4]` 分别广播进 `zmm0..zmm4`，全程复用，避免在内层循环重复广播。
- 主循环按 `NSE=16 / NSE2=8 / NSE3=4 / 标量` 分段；每个输出段先用 `vmulps zmm5,zmm0,[rdx+r11*SF]` 计算 `kernel[0]*x[i+2:i+2+NSE-1]`，再用 4 条 `vfmadd231ps` 分别累加偏移 `-4/-8/-12/-16` 字节的 `kernel[1..4]*x[...]`。
- 结果以 `vmovups` 写回；标量尾部用 `vmovss` + `vfmadd231ss`。`SF=4`，用 `CreateFrame_M CV5_` 保存 `rsi`。
