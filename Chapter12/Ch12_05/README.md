# Ch12_05 — AVX2 单精度一维卷积（核长固定为 5）

## exe 功能
与 Ch12_03 使用相同信号和 5 点核，但函数接口不再传入核长（固定 KS=5）；C++ 和 AVX2 卷积结果保存到结果文件，随后运行基准测试。

## 汇编代码功能
`Ch12_05_fasm.asm` / `Ch12_05_fasm.s` 实现 `bool Convolve1D_Ks5_F32_avx2(float* y, const float* x, const float* kernel, int64_t num_pts)`：
- 只需检查 `num_pts >= 5`；把 5 个核系数用 `vbroadcastss` 一次性广播到 ymm0～ymm4。
- 主循环每次算 `NSE=8` 个输出，通过 `k = i + KS2` 和不同偏移的 `x[k-2 … k+2]` 做 5 次 `vmulps/vfmadd231ps`；尾部用 4 路和标量循环处理。相比通用版省去循环内核长相关判断。
