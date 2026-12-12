# Ch04_08 — 结构体字段对齐与偏移访问

## exe 功能
定义包含 `int8_t / int64_t / int16_t / int32_t` 四个字段（顺序为 Val8、Val64、Val16、Val32）的 `TestStruct`，用 `offsetof` 打印各字段实际偏移，并对比 C++ 求和与汇编求和的结果。

## 汇编代码功能
`Ch04_08_fasm.asm` / `Ch04_08_fasm.s` 在汇编中按 C++ 结构体的对齐规则重建 `TestStruct`（Val8 后填充 7 字节，Val16 后填充 2 字节），实现 `int64_t SumStructVals_a(const TestStruct* ts)`：
- 用 `movsx` 分别符号扩展 Val8、Val16 到 32 位并相加，`movsxd` 扩展到 64 位；
- 再符号扩展 Val32 并加上 Val64，返回 64 位和。演示通过结构字段名/偏移访问含填充的 C++ 结构体。
