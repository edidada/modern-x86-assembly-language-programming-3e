# Ch13_03 — AVX-512 字节比较生成像素掩码

## exe 功能
对 4M 个随机 64 字节对齐的像素，依次按 6 种关系（EQ、NE、LT、LE、GT、GE）与指定值比较，分别用 C++ 和 AVX-512 生成 0/255 像素掩码；打印比较类型、非零像素数并判断两份掩码是否一致。

## 汇编代码功能
`Ch13_03_fasm.asm` / `Ch13_03_fasm.s` 实现 `void ComparePixels_avx512(uint8_t* des, const uint8_t* src, size_t num_pixels, CmpOp cmp_op, uint8_t cmp_val)`：
- 校验像素数非 0 且为 64 的倍数、src/des 均 64 字节对齐、`cmp_op` 在枚举范围内。
- `NSE=64`，用跳转表按 `CmpOp` 选择比较代码块（表顺序必须与 `enum CmpOp` 一致）；宏 `PixelCmp_M` 中每条循环用 `vmovdqa64` 载入 64 字节、用 `vpcmpub k1,zmm2,zmm1,<op>` 生成位掩码、用 `vmovdqu8 zmm3{k1}{z},zmm0`（zmm0 全 1）构造 0/255 字节掩码并写入 des。
