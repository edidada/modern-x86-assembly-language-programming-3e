# Ch13_01 — AVX-512 打包 16/64 位整数运算

## exe 功能
用 512 位 `ZmmVal` 数据展示两组运算：32 个 16 位整数的环绕/饱和加减、min/max（含多处溢出数据），以及 8 个 64 位整数的加、减、乘、左移、算术右移、绝对值。程序以表格打印输入与所有结果。

## 汇编代码功能
`Ch13_01_fasm.asm` / `Ch13_01_fasm.s`：
- `MathI16_avx512(ZmmVal* c, const ZmmVal* a, const ZmmVal* b)`：`vmovdqa64` 对齐载入 64 字节，使用 `vpaddw/vpaddsw/vpsubw/vpsubsw/vpminsw/vpmaxsw` 处理 32 个字通道，6 组结果写回 c[0]～c[5]。
- `MathI64_avx512(...)`：`vpaddq/vpsubq/vpmullq/vpsllvq/vpsravq/vpabsq` 等处理 8 个四字通道（64 位版使用 zmm16 及以上的高位寄存器）。
函数结束用 `vzeroupper` 清理 YMM/ZMM 高位状态。
