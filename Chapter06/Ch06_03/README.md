# Ch06_03 — 用非易失 XMM 寄存器批量计算圆锥面积与体积

## exe 功能
对 7 组半径/高数据，分别用 C++ 和 AVX 汇编计算圆锥表面积 `πr(r+√(r²+h²))` 与体积 `πr²h/3`，逐项打印两组 sa/vol 结果。

## 汇编代码功能
`Ch06_03_fasm.asm` 实现 `bool CalcConeAreaVol_avx(const double* r, const double* h, int n, double* sa_cone, double* vol_cone)`：
- 演示 windows x64 下非易失寄存器的保存：7 个通用寄存器入栈，并保存非易失 XMM12～XMM15（局部栈区 `STK_LOCAL2` 至少留出 4×16 字节）。
- 用宏/帧指令建立栈帧，把参数写入 home area；循环中按公式用双精度标量指令计算 sa 与 vol 并写入两个输出数组；结束前恢复 XMM 与 GP 寄存器，返回 bool 状态。
π 通过 C++ 全局 `g_F64_PI` 引用，常量 3.0 位于只读段。
