# Ch15_04 — AVX-512 固定 5 点核一维卷积（F64）

## exe 功能
Ch15_03 的双精度版本：对 67 点 double 信号和 5 点对称核，分别用 C++ 和 AVX-512 计算一维卷积，保存原信号与两版结果并打印文件名，最后运行基准测试。

## 汇编代码功能
`Ch15_04_fasm.asm` / `Ch15_04_fasm.s` 实现：

```c
bool Convolve1D_Ks5_F64_avx512(double* y, const double* x,
    const double* kernel, int64_t num_pts);
```

- 固定 `KS=5`、`KS2=2`、`SF=8`；仅检查 `num_pts >= 5`，否则返回 false。
- 用 5 条 `vbroadcastsd`（偏移 0、8、16、24、32 字节）把 5 个核系数广播到 `zmm0..zmm4`。
- 分段粒度 `NSE=8 / NSE2=4 / NSE3=2 / 标量`：主循环用 `vmulpd zmm5,zmm0,[rdx+r11*SF]` 起步，随后 4 条 `vfmadd231pd` 累加 `kernel[1..4]` 与相对中心偏移 -1/-2/-3/-4 个元素的 x 值。
- 用 `vmovupd` 保存向量结果，标量尾部用 `vmovsd` + `vfmadd231sd`。
- Windows x64 参数在 `rcx/rdx/r8/r9`，System V 在 `rdi/rsi/rdx/rcx`；用 `CreateFrame_M` 建立栈帧。
