# Ch12_03 — AVX2 单精度一维卷积（任意奇数核长）

## exe 功能
生成 67 点随机信号，使用 5 点平滑核 `{0.0625,0.25,0.375,0.25,0.0625}`，分别用 C++ 与 AVX2 做一维卷积；返回成功时把 x、y1、y2 保存到结果文件，否则打印返回码；随后运行基准测试。

## 汇编代码功能
`Ch12_03_fasm.asm` / `Ch12_03_fasm.s` 实现 `bool Convolve1D_F32_avx2(float* y, const float* x, const float* kernel, int64_t num_pts, int64_t kernel_size)`：
- 校验 `kernel_size >= 3` 且为奇数、`num_pts >= kernel_size`，否则返回 false；`ks2 = kernel_size/2` 为中心偏移。
- `NSE=8`，主循环一次计算 8 个输出：对每个核系数用 `vbroadcastss` 广播，配合 `vmulps/vfmadd231ps` 按偏移 `k=-ks2…ks2` 累加 `y[i:i+7] += kernel[k+ks2] * x[i+k:i+k+7]`；不足 8 点用 4 路、最后用标量循环处理。
