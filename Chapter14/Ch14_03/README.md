# Ch14_03 — AVX-512 计算点间距离并按阈值取反

## exe 功能
对 24 组二维点对 `(x1,y1)`、`(x2,y2)`，分别用 C++ 和 AVX-512 计算欧氏距离；若距离大于等于阈值 25.0，则把结果取负数。程序打印两组点坐标与两种实现的距离，检查它们是否一致，参数非法时输出错误信息。

## 汇编代码功能
`Ch14_03_fasm.asm` / `Ch14_03_fasm.s` 实现：

```c
bool CalcDistances_avx512(double* d, const double* x1, const double* y1,
    const double* x2, const double* y2, size_t n, double thresh);
```

- Windows x64 下前 4 个参数在 `rcx/rdx/r8/r9`，`y2`、`n`、`thresh` 通过栈传递；System V 下前 6 个参数在 `rdi/rsi/rdx/rcx/r8/r9`，`thresh` 在栈上（另有版本经 `xmm0` 传入后保存）。
- 用 `CreateFrame_M`/`EndProlog_M`（或 NASM 版逐个 push）保存 `rbx/r12-r15` 等非易失寄存器，把参数重新安排到固定寄存器：`rbx=d, r12=x1, r13=y1, r14=x2, r15=y2, r10=n, rax=数组偏移`。
- 先调用 C++ 的 `CheckArgs()` 校验参数；失败时返回 false。
- 用 `vbroadcastsd` 把 `thresh` 和常量 `-1.0` 广播到 `zmm16`、`zmm17`；`NSE = 8` 表示每个 zmm 处理 8 个 double。
- 主循环用 SIMD 计算：`vsubpd` 求坐标差 → `vmulpd` 求平方 → `vaddpd` 求和 → `vsqrtpd` 开方得到距离；接着 `vcmppd k1,zmm0,zmm16,CMP_GE_OQ` 生成“距离 ≥ 阈值”的掩码，配合 `vmulpd` 把命中项乘以 -1.0，实现 `d = (dist >= thresh) ? -dist : dist`。
- 不足 8 个元素的尾部用标量指令处理；函数成功返回 true。
