# Ch17_01 — AVX 数组运算与分支布局优化

## exe 功能
构造长度为 1000、按 32 字节对齐的 double 数组 `x[i] = i`，分别用 C++ 和 AVX 实现计算 `y[i] = sqrt(x[i] / 2.0)`；比较两版返回码与结果（误差阈值 1e-12），打印 “Compare test passed/failed”。

## 汇编代码功能
`Ch17_01_fasm.asm` / `Ch17_01_fasm.s` 实现：

```c
bool CalcResult_avx(double* y, const double* x, size_t n);
```

Windows x64 下 `rcx=y, rdx=x, r8=n`；System V 下先重排为同样的寄存器分工。

- **参数校验与分支布局**：检查 `n != 0`、`n % 8 == 0`、x 与 y 均按 32 字节对齐，任一不满足就跳到 `Error` 返回 false。源码注释强调：这些前向条件跳转采用“ fall-through（顺序执行）为高概率路径”的布局；循环末尾的后向跳转则按“退出循环概率较低”安排；极少执行的错误处理代码放在函数末尾，避免干扰热点路径的指令缓存。
- `vbroadcastsd ymm5,[F64_2p0]` 把常量 2.0 广播到 ymm 的 4 个通道；`NSE=8`，每轮循环用两组 ymm 处理 8 个 double（即循环展开 2 次）。
- 核心计算为 `vmovapd` 载入 → `vdivpd ymm1,ymm0,ymm5` → `vsqrtpd ymm2,ymm1` → `vmovapd` 写回，第二组使用 `[rax+32]` 偏移。
- 每轮 `sub r8,NSE` / `jnz Loop1`，循环体前有 `align 16` 以改善取指对齐；成功时 `mov eax,1` 并返回，同时执行 `vzeroupper` 清理 AVX 状态。
