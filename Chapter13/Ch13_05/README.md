# Ch13_05 — AVX-512 构建 256 桶灰度直方图

## exe 功能
加载 `Data/TestImageB.png`，分别用 C++ 和 AVX-512 构建 256 桶灰度直方图，打印返回码、比较两版直方图是否相同并保存到文件；随后运行基准测试。

## 汇编代码功能
`Ch13_05_fasm.asm` / `Ch13_05_fasm.s` 实现 `bool BuildHistogram_avx512(uint32_t* histo, const uint8_t* pixel_buff, size_t num_pixels)`：
- 校验两个缓冲区 64 字节对齐、像素数非 0 且为 64 的倍数；在栈上分配并清零 16 份局部直方图（每份 256×4 字节），`HistoOffsets` 给出各份的偏移。
- 每轮处理 64 个像素：用 gather 从 16 份局部直方图取出各自 bin 的计数值、递增后写回，避免同一向量内重复 bin 的写冲突；最后把 16 份局部直方图逐桶相加得到最终直方图。参数非法返回 false。
