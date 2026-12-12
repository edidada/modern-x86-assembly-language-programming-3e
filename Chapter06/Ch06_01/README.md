# Ch06_01 — 建立标准栈帧并求和 8 个混合宽度整数

## exe 功能
用 8 个不同宽度（int8/16/32/64）的有符号整数作为输入，C++ 直接计算总和 sum1，汇编函数 `SumIntegers_a()` 计算 sum2；打印全部输入与结果，并给出 `sum1/sum2 compare check passed/failed`。

## 汇编代码功能
`Ch06_01_fasm.asm` 实现 `int64_t SumIntegers_a(int8_t a, int16_t b, int32_t c, int64_t d, int8_t e, int16_t f, int32_t g, int64_t h)`：
- 演示规范栈帧：`push rbp`、`sub rsp,16` 分配局部空间、`.pushreg/.allocstack/.setframe/.endprolog` 等 unwind 指令；前 4 个寄存器参数保存到 home area，栈上参数通过 `[rbp+RBP_RA+offset]` 访问。
- 用 `movsx/movsxd` 把窄参数符号扩展到 64 位，分两组求和，把中间和存到栈上局部变量，最后合并由 rax 返回，并恢复正常栈帧。
