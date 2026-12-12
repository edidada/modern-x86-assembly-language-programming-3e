# Ch07_01 — AVX 打包单精度向量加法与尾部处理

## exe 功能
初始化 19 个 `float` 元素（x[i]=10i+10，y[i]=1000i+1000），分别用 C++ 和 AVX 汇编计算 `z[i]=x[i]+y[i]`；以表格打印 i、x、y、z1、z2，任何 z1[i]≠z2[i] 时标记 `Compare error`。

## 汇编代码功能
`Ch07_01_fasm.asm` / `Ch07_01_fasm.s` 实现 `void CalcZ_avx(float* z, const float* x, const float* y, size_t n)`：
- `NSE = 8`（256 位 ymm 寄存器一次容纳 8 个 float）。`Loop1` 用 `vmovups` 非对齐载入 8 个 x、用 `vaddps` 与 8 个 y 相加、`vmovups` 存回 z，每次 n 减 8。
- 不足 8 个的剩余元素由 `Loop2` 用 `vmovss/vaddss` 逐标量处理。`n == 0` 直接返回。该例演示打包 SIMD 循环 + 标量尾部（remainder）处理的标准模式。
