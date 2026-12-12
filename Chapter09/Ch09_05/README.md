# Ch09_05 — SIMD 计算两点距离并按阈值取反

## exe 功能
初始化 20 对二维点 `(x1,y1)`、`(x2,y2)`，分别用 C++ 和 AVX 计算欧氏距离；若距离 `>= thresh(25.0)`，结果取负值。程序以表格打印两组点及 d1、d2 结果，不一致时提示 `compare check failed`。

## 汇编代码功能
`Ch09_05_fasm.asm` / `Ch09_05_fasm.s` 实现 `bool CalcDistances_avx(double* d, const double* x1, const double* y1, const double* x2, const double* y2, size_t n, double thresh)`：
- 建立栈帧并保存非易失 GPR/XMM 寄存器，把参数移到寄存器/栈上，调用 C++ 的 `CheckArgs()` 验证参数，失败返回 false。
- `NSE=4` 每次处理 4 个点：用 `vsubpd/vmulpd/vaddpd/vsqrtpd` 计算 `√((x1-x2)²+(y1-y2)²)`；用 `vcmppd` 与广播阈值比较，再用 `vandpd/vmulpd/vandnpd/vorpd` 无分支地实现「超阈值则乘 -1」，结果写入 d 数组。
