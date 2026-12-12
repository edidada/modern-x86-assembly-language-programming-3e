# Ch10_06 — AVX2 构建 256 桶灰度直方图

## exe 功能
加载 `Data/TestImageB.png`（Gray8），分别用 C++ 和 AVX2 构建 256 桶像素直方图，打印两版的返回码、比较是否相同并将直方图保存到文件；随后运行基准测试。

## 汇编代码功能
`Ch10_06_fasm.asm` / `Ch10_06_fasm.s` 实现 `bool BuildHistogram_avx2(uint32_t* histo, const uint8_t* pixel_buff, size_t num_pixels)`：
- 校验两个缓冲区 32 字节对齐、像素数非 0 且为 32 的倍数；在栈上对齐分配 8 份局部直方图（每份 256×4 字节）并清零。
- 每轮处理 32 个像素：按 `HistoOffsets` 表用 gather 从 8 份局部直方图取出对应 bin 的计数值，递增后再 scatter/保存回去，从而避免多线程/多通道写冲突；最后把 8 份局部直方图逐桶相加成最终直方图，参数非法返回 false。
