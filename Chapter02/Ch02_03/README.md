# Ch02_03 — 32 位整数的逻辑左移与右移

## exe 功能
对 4 组数据调用汇编函数 `ShiftU32_a()`，分别计算 `a << count` 和 `a >> count`，并以十进制和二进制形式打印输入、移位位数、移位结果及返回码。测试数据包含 `count=31` 和非法值 `count=32`，用于观察边界处理。

## 汇编代码功能
- `Ch02_03_fasm.asm` / `Ch02_03_fasm.s` 实现 `int ShiftU32_a(unsigned int* a_shl, unsigned int* a_shr, unsigned int a, unsigned int count)`。
- 先检查 `count >= 32`：非法则走 `BadCnt` 分支，返回 0，不写结果；合法则把 `count` 放入 `cl`，用 `shl` 和 `shr` 计算左右移，分别写回两个输出指针，返回 1。
- 演示通过指针返回多个结果、用返回码表示参数错误，以及 x86 移位计数必须使用 `cl` 寄存器的规则。
