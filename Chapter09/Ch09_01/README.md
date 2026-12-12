# Ch09_01 — 打包单/双精度浮点数学运算

## exe 功能
对两组 `YmmVal` 输入数据执行 8 种打包浮点运算（加、减、乘、除、min、max、sqrt(a)、abs(b)），分别演示 8 路单精度和 4 路双精度版本，并逐行打印输入与 8 组结果。

## 汇编代码功能
`Ch09_01_fasm.asm` / `Ch09_01_fasm.s`：
- `PackedMathF32_avx(YmmVal* c, const YmmVal* a, const YmmVal* b)`：用 `vaddps/vsubps/vmulps/vdivps/vminps/vmaxps/vsqrtps` 处理 8 个 float 通道；`abs(b)` 通过广播符号清零掩码 `0x7fffffff` 后用 `vandps` 实现。
- `PackedMathF64_avx(...)`：用对应的 `vaddpd/vsubpd/vmulpd/vdivpd/vminpd/vmaxpd/vsqrtsd` 等双精度打包指令处理 4 个 double 通道；`abs(b)` 掩码为 `0x7fffffffffffffff`。
结果依次写入 c[0]～c[7]，结束前用 `vzeroupper` 清除 YMM 高位以避免 AVX-SSE 转换惩罚。
