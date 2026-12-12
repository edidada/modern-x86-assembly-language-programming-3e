# Ch03_02 — 不同宽度整数参数的符号/零扩展

## exe 功能
演示 8/16/32/64 位混合宽度参数传给汇编函数时的扩展规则。示例 1 计算 `(a*b*c*d) + (e*f*g*h)` 的有符号 64 位结果；示例 2 计算 `(a+b+c+d) / (e+f+g+h)` 的无符号商和余数。两例都把 C++ 计算结果与汇编结果并排打印。

## 汇编代码功能
`Ch03_02_fasm.asm` / `Ch03_02_fasm.s` 提供：
- `CalcResultI64_a(int8_t a, int16_t b, int32_t c, int64_t d, int8_t e, int16_t f, int32_t g, int64_t h)`：使用 `movsx` / `movsxd` 把窄的有符号参数符号扩展到 64 位，用 `imul` 分别求两组乘积再相加，结果由 rax 返回；第 5～8 个参数从栈上取。
- `CalcResultU64_a(...)`：使用 `movzx` 对窄的无符号参数零扩展，分别求两组和后用 `div` 求商与余数，通过指针参数写出。源码注明不检查除数为 0 的情况。

`Ch03_02_misc.cpp` 的 `DisplayResults` 打印输入与 prod1/prod2 或 quo/rem 对比。
