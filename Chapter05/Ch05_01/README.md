# Ch05_01 — 用 AVX 标量指令做华氏/摄氏转换

## exe 功能
对一组华氏温度调用 `ConvertFtoC_avx()` 转为摄氏，再对一组摄氏温度调用 `ConvertCtoF_avx()` 转回华氏；以 4 位小数打印每组的索引、输入和输出（包含绝对零度附近的边界值）。

## 汇编代码功能
`Ch05_01_fasm.asm` / `Ch05_01_fasm.s` 实现两个标量浮点函数：
- `float ConvertFtoC_avx(float deg_f)`：`vsubss` 计算 `f - 32`，再 `vmulss` 乘以常量 5/9，结果留在 xmm0 返回。
- `float ConvertCtoF_avx(float deg_c)`：`vmulss` 乘以 9/5，再 `vaddss` 加 32。
常量 5/9、9/5、32.0 存放在只读数据段中，演示 AVX 的标量单精度指令（`vmovss/vsubss/vmulss/vaddss`）与 C++ 浮点参数/返回值的传递。
