# Ch16_04 — AVX2 计算 SOA 结构的向量叉积

## exe 功能
为 16 组双精度三维向量（`VecSOA` 结构： Separate Array of X/Y/Z 分量）分别用 C++ 和两种 AVX2 实现计算叉积 `c = a × b`，逐条打印 a、b 及三种结果 c1/c2/c3 并做比较；随后以 200 万向量运行基准测试。

## 汇编代码功能
`Ch16_04_fasm.asm` / `.s` 实现 `VecCrossProducts_avx2()`，`Ch16_04_fasm2.asm` / `.s` 实现 `VecCrossProductsNT_avx2()`：

```c
bool VecCrossProducts_avx2(VecSOA* c, const VecSOA* a, const VecSOA* b);
bool VecCrossProductsNT_avx2(VecSOA* c, const VecSOA* a, const VecSOA* b);
```

- 汇编中定义了与 C++ `VecSOA` 完全一致的 `struct`（`NumVec:qword`、`X/Y/Z:qword` 指针）；`NumVec` 必须是 4 的倍数。
- 用 `CreateFrame_M` 保存 `r12-r15` 和 `xmm6-xmm8`，调用 `CheckArgs()` 校验结构指针与对齐；失败返回 false。
- `NSE=4`：ymm 一次容纳 4 个 double，每轮计算 4 个叉积。按 SOA 布局分别载入 a 和 b 的 X/Y/Z 分量（`vmovapd ymm0..ymm5`）。
- 三个分量按叉积公式展开为 `vmulpd` + `vsubpd`：
  - `c.X = a.Y*b.Z - a.Z*b.Y`
  - `c.Y = a.Z*b.X - a.X*b.Z`
  - `c.Z = a.X*b.Y - a.Y*b.X`
- 普通版用 `vmovapd` 写回 c 的三个分量数组；NT 版改用 `vmovntpd` 非临时存储。
- 主循环按 4 个向量递进，处理完所有 `NumVec` 组后返回 true。
