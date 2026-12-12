# Ch10_01 — AVX2 打包 16/32 位整数运算

## exe 功能
分两组展示 256 位 AVX2 寄存器的整数运算能力：
- `MathI16_avx2()`：对 16 个 16 位整数计算环绕加、饱和加、环绕减、饱和减、min、max，数据中特意放入会溢出的值；
- `MathI32_avx2()`：对 8 个 32 位整数计算加、减、低 32 位乘、左移、算术右移、绝对值。
程序以表格打印 a、b 和全部结果。

## 汇编代码功能
`Ch10_01_fasm.asm` / `Ch10_01_fasm.s`：
- `MathI16_avx2(YmmVal* c, const YmmVal* a, const YmmVal* b)`：`vpaddw/vpaddsw/vpsubw/vpsubsw/vpminsw/vpmaxsw`，分别写 c[0]～c[5]，可对比环绕与饱和在溢出时的差异。
- `MathI32_avx2(...)`：`vpaddd/vpsubd/vpmulld/vpslld/vpsrad/vpabsd` 等 8 路 32 位操作。
输入用 `vmovdqa` 对齐载入 ymm，输出写回 c 数组，结束前 `vzeroupper`。
