# Ch10_05 — 用 LUT + gather 把 U8 像素转成 F32

## exe 功能
先用 `BuildLUT_U8ToF32()` 构造 256 项查找表，再把 1M+19 个随机 `uint8_t` 像素分别用 C++ 和 AVX2 转成 `float`，比较两者差异数（num_diff）并给出通过/失败结论；随后运行基准测试。

## 汇编代码功能
`Ch10_05_fasm.asm` / `Ch10_05_fasm.s` 实现 `void ConvertU8ToF32_avx2(float* pb_des, const uint8_t* pb_src, size_t num_pixels)`：
- 校验像素数非 0、源/目标缓冲区 32 字节对齐；获取 C++ 全局查找表 `g_LUT_U8ToF32` 地址。
- 主循环 `NSE=32`：每次用 `vpmovzxbd` 把 8 个字节索引零扩展为 32 位下标，配合全 1 掩码用 `vgatherdps ymm,[r9+ymm0*4],ymm1` 从 LUT 中收集 8 个 float，写入目标缓冲区；分四批覆盖 32 个像素，剩余像素用标量循环处理。
