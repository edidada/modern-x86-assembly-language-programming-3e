# Ch03_04 — 有符号最小值/最大值的分支与条件传送实现

## exe 功能
对 4 组有符号整数 `(a,b,c)` 分别调用 4 个汇编函数求最小值和最大值，打印每组的输入与 `SignedMin1/2_a`、`SignedMax1/2_a` 的结果。

## 汇编代码功能
`Ch03_04_fasm.asm` / `Ch03_04_fasm.s` 实现四个 `int32_t` 参数函数：
- `SignedMin1_a` / `SignedMax1_a`：传统分支写法，用 `cmp` + `jle/jge` 比较 `a、b`，再与 `c` 比较，必要时用 `mov` 替换 eax 中的候选值。
- `SignedMin2_a` / `SignedMax2_a`：无分支写法，用 `cmp` + `cmovg/cmovl` 条件传送指令更新候选值，避免跳转。
两版结果相同，用于对比条件跳转与条件传送两种实现方式。
