# Ch04_04 — 用字符串指令统计字符出现次数

## exe 功能
对一段颜色名称文本，统计 10 个指定字符（`a,e,i,m,o,r,t,v,w,X`）的出现次数，分别用 C++ 和汇编实现并打印 n1/n2，不一致时显示 `compare check failed!`。

## 汇编代码功能
`Ch04_04_fasm.asm` / `Ch04_04_fasm.s` 实现 `size_t CountChars_a(const char* s, char c)`：
- 把字符串地址放入 rsi，计数器清零；用 `lodsb` 顺序载入每个字符，遇到 NUL（`test al,al` + `jz`）结束。
- 用 `cmp al,dl` 比较目标字符，`sete r8b` 把相等标志转成 0/1 后累加到计数中；MASM 版本先保存并恢复调用者的 rsi。展示字符串扫描与无分支计数技巧。
