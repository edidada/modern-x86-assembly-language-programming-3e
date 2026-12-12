# Ch14_02 — AVX-512 打包浮点比较

## exe 功能
对 16 对 float 和 8 对 double 分别执行 8 种浮点关系比较（EQ、NE、LT、LE、GT、GE、ORD、UNORD），以掩码位图形式打印每个比较谓词的结果。测试数据包含 NaN，用于演示有序（ORD）与无序（UNORD）谓词对 NaN 的处理差异。

## 汇编代码功能
`Ch14_02_fasm.asm` / `Ch14_02_fasm.s` 实现：

- `void PackedCompareF32_avx512(uint16_t* c, const ZmmVal* a, const ZmmVal* b)`：16 个通道的比较结果写入 8 个 `uint16_t`（共 16 字节）。
- `void PackedCompareF64_avx512(uint8_t* c, const ZmmVal* a, const ZmmVal* b)`：8 个通道的比较结果写入 8 个 `uint8_t`。

Windows x64 参数顺序为 `rcx=c, rdx=a, r8=b`；System V 为 `rdi=c, rsi=a, rdx=b`。

- 用 `vmovaps zmm0/zmm1` 载入 a、b 后，对每种谓词执行一次 `vcmpps k1,zmm0,zmm1,imm8`（F64 版为 `vcmppd`），结果写入 opmask 寄存器 `k1`。
- 用 `kmovw` 把 k1 保存到 `c` 的对应 16 位槽位；F64 版用 `kmovb` 保存 8 位掩码。
- 谓词常量（如 `CMP_EQ_OQ`、`CMP_NEQ_OQ`、`CMP_LT_OQ`、`CMP_ORD_Q`、`CMP_UNORD_Q`）来自 `cmpequ_fp.asmh` / `cmpequ_fp.inc`；`OQ` 表示有序且对 QNaN 静默，`Q` 表示安静比较。
- 函数末尾执行 `vzeroupper` 并返回。
