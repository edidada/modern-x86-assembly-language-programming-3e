# Ch10_02 — AVX2 整数位宽扩展（零扩展与符号扩展）

## exe 功能
演示四种打包数据扩展，并以分组字符串打印结果：32 个 U8 零扩展为 U16、32 个 U8 零扩展为 U32、16 个 I16 符号扩展为 I32、16 个 I16 符号扩展为 I64。

## 汇编代码功能
`Ch10_02_fasm.asm` / `Ch10_02_fasm.s` 实现四个 `void Xxx(YmmVal* c, const YmmVal* a)`：
- `ZeroExtU8_U16_avx2`：`vextracti128` 分离 ymm 高低 128 位，再用 `vpmovzxbw` 把每半 16 字节零扩展为 16 个字。
- `ZeroExtU8_U32_avx2`：配合 `vpsrldq` 每次取 8 字节，用 `vpmovzxbd` 分四批零扩展为 32 位双字。
- `SignExtI16_I32_avx2`：`vpmovsxwd` 把 16 位符号扩展为 32 位。
- `SignExtI16_I64_avx2`：`vpmovsxdq` 把 16 位符号扩展为 64 位。
每批处理结果写入 c 指向的多个 YmmVal，最后 `vzeroupper`。
