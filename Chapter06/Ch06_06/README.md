# Ch06_06 — POC 风格栈帧计算整数和

## exe 功能
与 Ch06_05 使用相同的 8 个混合宽度整数，计算总和：C++ 得 sum1，汇编得 sum2；打印输入与两结果。

## 汇编代码功能
`Ch06_06_fasm.asm` / `Ch06_06_fasm.s` 实现 `int64_t AddIntegers_a(int8_t a, int16_t b, int32_t c, int64_t d, int8_t e, int16_t f, int32_t g, int64_t h)`：
- 采用 POC（plain old code）风格手写 prologue/epilogue：`push rbp`（以及演示性的 r14/r15），`mov rbp,rsp` 后 `sub rsp,32` 分配局部空间；源码注明该 prologue 不含 MASM 栈帧指令。
- 用 `movsx/movsxd` 把前 4 个寄存器参数符号扩展后存入 `[rbp+TEMP_*]` 局部变量，栈上传入的 e～h 按 `[rbp+ARG_*]` 读取；求和后恢复栈与寄存器并返回。
