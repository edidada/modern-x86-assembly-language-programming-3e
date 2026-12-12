# Ch09_04 — AVX 打包双精度求均值与样本标准差

## exe 功能
与 Ch05_07 使用相同的 91 个 `[1,100]` 随机双精度数据，分别用 C++ 和 AVX 求均值与样本标准差，打印 mean1/st_dev1（C++）和 mean2/st_dev2（汇编），全部返回码为 true 才输出结果。

## 汇编代码功能
`Ch09_04_fasm.asm` / `Ch09_04_fasm.s` 实现：
- `bool CalcMeanF64_avx(double* mean, const double* x, size_t n)`：要求 `n >= 2` 且数组 32 字节对齐；`NSE=4`，用 `vaddpd` 对 4 路 double 打包累加，再用 `vextractf128/vaddpd/vhaddpd` 归约为标量，剩余不足 4 个元素用标量循环补加，最后除以 n。
- `bool CalcStDevF64_avx(double* st_dev, const double* x, size_t n, double mean)`：打包计算 `Σ(x[i]-mean)²`，归约后除以 `n-1`，用 `vsqrtsd` 得到样本标准差。
