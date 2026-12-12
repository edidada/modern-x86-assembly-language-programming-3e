# Ch06_05 — 使用 red zone 暂存扩展后的整数参数

## exe 功能
用 8 个混合宽度有符号整数（与 Ch06_06 数据相同）计算连乘积，C++ 得 prod1、汇编得 prod2；打印输入和两个结果。

## 汇编代码功能
- `Ch06_05_fasm.asm` 实现 `int64_t MulIntegers_a(int8_t a, int16_t b, int32_t c, int64_t d, int8_t e, int16_t f, int32_t g, int64_t h)`：不建立新栈帧，直接使用 rsp 下方的 red zone 暂存符号扩展后的 a、b、c、d（偏移 RZ_A～RZ_D），栈上参数从 `[rsp+ARG_E]` 起读取。
- 把 e、f、g、h 也符号扩展后，用 `imul` 分别与 red zone 中保存的 a、b、c、d 相乘，最后把四个部分积相乘得到最终结果。
- `Ch06_05_fasm.s` 是 NASM/SysV 版本，用负偏移的 red zone 槽位完成同样计算。
