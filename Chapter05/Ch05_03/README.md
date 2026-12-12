# Ch05_03 — 球体体积与表面积（AVX 双精度）

## exe 功能
对 8 个半径值（0、1、2、…、20）分别用 C++ 与 AVX 汇编计算球体表面积 `4πr²` 和体积 `4πr³/3`，打印 vol1/vol2、sa1/sa2 进行对比。

## 汇编代码功能
`Ch05_03_fasm.asm` / `Ch05_03_fasm.s` 实现 `void CalcSphereVolSA_avx(double* vol, double* sa, double r)`：
- 用双精度标量指令 `vmulsd` 求 `r²`、`4πr²`，写入 sa；再用已算出的表面积乘 r、`vdivsd` 除以 3 得到体积，写入 vol。
- 常量 3.0、4.0 位于只读段，π 引用 C++ 全局 `g_F64_PI`；演示双精度浮点参数经 xmm 寄存器传递、结果经指针写回。
