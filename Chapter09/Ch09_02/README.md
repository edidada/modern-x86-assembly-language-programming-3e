# Ch09_02 — 打包浮点比较谓词（含 NaN）

## exe 功能
对含 NaN 的 8 路单精度数据和 4 路双精度数据执行 8 种比较：EQ、NE、LT、LE、GT、GE、ORDERED、UNORDERED，以十六进制掩码形式打印每个通道的比较结果。

## 汇编代码功能
`Ch09_02_fasm.asm` / `Ch09_02_fasm.s` 实现 `PackedCompareF32_avx` 和 `PackedCompareF64_avx`：
- 从 `cmpequ_fp.asmh/.inc` 引入 `CMP_EQ_OQ、CMP_NEQ_OQ、CMP_LT_OQ、CMP_LE_OQ、CMP_GT_OQ、CMP_GE_OQ、CMP_ORD_Q、CMP_UNORD_Q` 谓词常量（OQ/Q = quiet，不因 NaN 触发异常）。
- 单精度用 `vcmpps` 处理 8 个 float 通道，双精度用 `vcmppd` 处理 4 个 double 通道；每种比较的输出掩码（全 1/全 0）写入 c 数组对应位置，最后 `vzeroupper`。
