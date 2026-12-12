# Ch13_02 — AVX-512 操作掩码（opmask）与 64 位运算

## exe 功能
演示三组掩码/条件运算并打印结果：
1. `MaskOpI64a_avx512()`：用 8 位掩码 0x7b 控制 8 个 64 位通道是否参与加、减、乘、可变左移、可变算术右移；
2. `MaskOpI64b_avx512()`：掩码 0xb6，按通道从 b1 或 b2 中选取第二操作数进行同样运算；
3. `MaskOpI64c_avx512()`：按条件 `c[i] = (a[i] >= x1) ? a[i] + x2 : a[i]`（x1=0、x2=42）做条件加法。

## 汇编代码功能
`Ch13_02_fasm.asm` / `Ch13_02_fasm.s`：
- 用 `kmovb k1, <maskbyte>` 把 C++ 传入的 8 位掩码装入 opmask 寄存器；
- 带掩码与零化（`{k1}{z}`）的 `vpaddq/vpsubq/vpmullq/vpsllvq/vpsravq` 只在掩码为 1 的通道计算，其余通道清零；掩码关闭的通道结果可直接体现。
- 第三组用 `cmpequ_int.asmh/.inc` 中的比较常量生成掩码，再以掩码加法实现无分支条件运算。
