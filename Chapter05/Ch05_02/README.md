# Ch05_02 — 圆锥体积与表面积（AVX 标量浮点）

## exe 功能
对 5 组半径 `r` 和高 `h`，分别用 C++ 和 AVX 汇编计算圆锥体积 `πr²h/3` 与表面积 `πr(r+√(r²+h²))`，打印 vol1/vol2、sa1/sa2 供对比。

## 汇编代码功能
`Ch05_02_fasm.asm` / `Ch05_02_fasm.s` 实现 `void CalcConeVolSA_avx(float* vol, float* sa, float r, float h)`：
- 用 `vmulss`、`vdivss`、`vaddss` 计算体积并写到 vol 指针。
- 用 `vmulsd` 之外的单精度版本配合 `vsqrtss` 计算母线长度 `√(r²+h²)`，再求表面积并写到 sa 指针。
- 常量 3.0 放在只读段，π 通过 C++ 定义的外部全局 `g_F32_PI` 引用；演示汇编访问 C++ 全局浮点符号及通过指针返回多个浮点结果。
