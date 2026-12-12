# Ch04_07 — 就地反向复制数组（方向标志 DF）

## exe 功能
初始化 25 个 `int32_t` 元素后调用 `ReverseArrayI32_a(y, x, n)`，把源数组 x[] 逆序写入目标数组 y[]，并打印两数组及返回码。

## 汇编代码功能
`Ch04_07_fasm.asm` / `Ch04_07_fasm.s` 实现 `int ReverseArrayI32_a(int32_t* y, const int32_t* x, int32_t n)`：
- `n <= 0` 返回错误码 0；否则 rsi 指向源数组首元素、rdi 指向目标数组首元素，`n` 放入 rcx。
- 保存调用者的 RFLAGS.DF，设置 DF=1 使 `lodsd` 从后向前读取源数组（配合 `lea rsi,[rsi+rcx*4-4]` 之类的首尾定位），把元素正向写入 y[]，完成逆序复制后恢复 DF 并返回成功码 1。MASM 版还保存/恢复 rsi、rdi。
