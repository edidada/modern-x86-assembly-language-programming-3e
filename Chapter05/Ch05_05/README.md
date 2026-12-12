# Ch05_05 — 用 VCMISS 谓词比较单精度浮点数

## exe 功能
与 Ch05_04 使用相同的 6 组测试数据（含 NaN），但输出 8 种比较结果：`==、!=、<、<=、>、>=、ordered、unordered`，打印每项的布尔值。

## 汇编代码功能
`Ch05_05_fasm.asm` / `Ch05_05_fasm.s` 实现 `void CompareF32_avx(uint8_t* cmp_results, float a, float b)`：
- 通过 `cmpequ_fp.asmh` / `cmpequ_fp.inc` 引入 `CMP_EQ_OQ`、`CMP_NEQ_OQ`、`CMP_LT_OQ`、`CMP_LE_OQ`、`CMP_GT_OQ`、`CMP_GE_OQ` 等谓词常量（OQ = ordered, quiet）。
- 对每种谓词执行一次 `vcmpss`，用 `vmovd` 取出掩码，再 `and al,1` 取最低位写入 cmp_results 的对应字节；最后两项为 ordered/unordered 判断。
与 Ch05_04 对比可体会「基于标志位」与「基于向量比较谓词」两种浮点比较方式。
