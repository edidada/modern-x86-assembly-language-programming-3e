# Ch10_04 — AVX2 彩色图像转灰度

## exe 功能
加载 `Data/TestImageA.png`（RGB32），分别用 C++ 和 AVX2 按系数 `R=0.2126、G=0.7152、B=0.0722` 转成 8 位灰度图，保存为两个 PNG 文件，并比较两版像素缓冲区是否一致；随后运行基准测试。

## 汇编代码功能
`Ch10_04_fasm.asm` / `Ch10_04_fasm.s` 实现 `void ConvertRgbToGs_avx2(uint8_t* pb_gs, const RGB32* pb_rgb, size_t num_pixels, const float coef[4])`：
- 校验像素数非 0 且为 8 的倍数、两个缓冲区 32 字节对齐，并检查 4 个系数非负。
- 用宏建立栈帧、保存非易失 XMM12～XMM15；每批处理 8 个 RGB32 像素，分离 R/G/B 通道后用 packed float 乘加、加 0.5 四舍五入、打包饱和转回 8 位灰度值。
- 主循环后恢复寄存器，结果写入灰度缓冲区；C++ 版结果由 `CompareGsPixelBuffers()` 对比。
