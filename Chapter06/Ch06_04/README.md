# Ch06_04 — 汇编调用 C 运行时 pow 计算体表面积

## exe 功能
对 6 组身高（cm）和体重（kg），分别用 C++ 和汇编计算三种体表面积公式及平均值：Du Bois、Gehan & George 和 Mosteller 公式，逐项对比打印 bsa1/bsa2/bsa3/bsa_mean（平方米）。

## 汇编代码功能
`Ch06_04_fasm.asm` 实现 `bool CalcBSA_avx(const double* ht, const double* wt, int n, double* bsa1, double* bsa2, double* bsa3, double* bsa_mean)`：
- 使用 `CreateFrame_M / SaveXmmRegs_M / EndProlog_M` 宏建立栈帧，保存 rbx/rsi/rdi/r12～r15 与 XMM6～XMM9，参数存入 home area；数组指针放在非易失寄存器中，避免调用 `pow` 后被破坏。
- 调用 C 运行时 `pow()` 计算两个经验公式中的幂次；用 `vsqrtsd` 计算 `√(ht*wt/3600)`；最后求三者平均。开始前检查 `n > 0`，结束时恢复寄存器并返回 bool。
