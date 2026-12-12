# Ch04_02 — 用公共偏移量同时遍历三个数组

## exe 功能
初始化 20 个元素的 `int64_t` 数组 `a`、`b`，分别用 C++ 和汇编计算 `c[i] = (a[i] * 25) / (b[i] + 10)`，把两个版本的 c[] 与原始 a[]、b[] 一同打印，不一致时提示 `array element compare failed`。

## 汇编代码功能
`Ch04_02_fasm.asm` / `Ch04_02_fasm.s` 实现 `void CalcArrayVals_a(int64_t* c, const int64_t* a, const int64_t* b, size_t n)`：
- 检查 `n == 0` 后从 -8 开始递增公共偏移量，用同一个偏移同时寻址 a[i]、b[i]、c[i]，避免分别维护三个指针。
- 用 `imul` 计算 `a[i]*25`，`cqo` 把被除数符号扩展到 64 位，再用 `idiv` 除以 `b[i]+10`，商写回 c[i]。MASM 版本用 `push/pop r12` 保存非易失寄存器。
