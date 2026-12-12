# Ch16_03 — AVX2 计算两幅灰度图像的绝对差

## exe 功能
加载 `Data/TestImageD0.png` 与 `Data/TestImageD1.png`（均为 Gray8，像素数必须相同），分别用 C++、AVX2 普通存储和 AVX2 非临时（NT）存储计算差值绝对值图像 `des[i] = abs(src0[i] - src1[i])`，保存三幅 PNG 并比较它们是否完全一致，最后运行基准测试。

## 汇编代码功能
`Ch16_03_fasm.asm` / `.s` 实现 `AbsImage_avx2()`，`Ch16_03_fasm2.asm` / `.s` 实现 `AbsImageNT_avx2()`：

```c
bool AbsImage_avx2(uint8_t* pb_des, const uint8_t* pb_src0,
    const uint8_t* pb_src1, size_t num_pixels);
bool AbsImageNT_avx2(uint8_t* pb_des, const uint8_t* pb_src0,
    const uint8_t* pb_src1, size_t num_pixels);
```

Windows x64 参数在 `rcx/rdx/r8/r9`，System V 在 `rdi/rsi/rdx/rcx`。

- 把参数保存到非易失寄存器 `r12-r15`，调用 C++ 的 `CheckArgs()` 校验三个缓冲区对齐及像素数；失败返回 false。
- `NSE=32`：每轮处理 32 个字节像素。用 `vmovdqa ymm0/ymm1` 载入两幅源图，再用 `vpunpcklbw`/`vpunpckhbw` 与零寄存器配合把 U8 零扩展到 16 位字，避免相减时溢出。
- 用 `vpsubw` 求差、`vpabsw` 求绝对值，再用 `vpackuswb` 把 16 位结果饱和压缩回字节。
- 普通版用 `vmovdqa ymmword ptr [r12+rax],ymm2` 写回；NT 版改用 `vmovntdq`（绕过缓存，适合写完不再读的大图像），两者其余逻辑相同。
- 使用 `CreateFrame_M TI_` 建立栈帧、`SaveXmmRegs_M xmm15` 保存非易失 XMM 寄存器。
