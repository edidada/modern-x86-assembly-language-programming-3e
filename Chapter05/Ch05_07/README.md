# Ch05_07 — 用 AVX 双精度指令计算均值与标准差

## exe 功能
用固定种子初始化 91 个 `[1,100]` 范围内的 `double` 元素，分别用 C++ 与 AVX 汇编求均值（mean1/mean2）和样本标准差（st_dev1/st_dev2），打印结果；任一返回码为 false 时提示 `Invalid return code`。

## 汇编代码功能
`Ch05_07_fasm.asm` / `Ch05_07_fasm.s` 实现两个函数：
- `bool CalcMeanF64_avx(double* mean, const double* x, size_t n)`：检查 `n > 1`，用 `vxorpd` 清零累加器，`vcvtsi2sd` 把 n 转为双精度，循环用 `vaddsd` 求和，最后 `vdivsd` 求均值并写入指针。
- `bool CalcStDevF64_avx(double* st_dev, const double* x, size_t n, double mean)`：计算 `Σ(x[i]-mean)²`，除以 `n-1` 后用 `vsqrtsd` 得到样本标准差。
两函数均用数组指针减 8 再在循环内递增的方式遍历，成功返回 true，参数无效返回 false。
