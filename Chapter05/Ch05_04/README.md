# Ch05_04 — 用 UCOMISS 与标志位比较单精度浮点数

## exe 功能
对 6 组 `float a、b` 执行 7 种关系比较（包含无序判断），打印每种比较的布尔结果；最后一组 b 为 NaN，用于观察 unordered 情形。

## 汇编代码功能
`Ch05_04_fasm.asm` / `Ch05_04_fasm.s` 实现 `void CompareF32_avx(uint8_t* cmp_results, float a, float b)`：
- 用 `vucomiss` 比较 a 与 b，设置状态标志。
- 第 0 个字节用 `setp` 记录 PF（无序，NaN 情形）；如果无序，其余 6 个字节全部置 0。
- 有序时依次用 `setb/setbe/sete/setne/seta/setae` 输出 `<、<=、==、!=、>、>=` 的结果，写入 cmp_results 数组。演示浮点比较的无序语义和 setcc 指令。
