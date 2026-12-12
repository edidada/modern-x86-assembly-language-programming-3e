# Ch16_01 — 用 CPUID 查询处理器厂商与型号字符串

## exe 功能
调用汇编函数获取 CPU 厂商字符串（如 `GenuineIntel`）、品牌字符串和 CPUID 支持的最大 leaf 值；打印这些信息，若参数或查询失败则输出错误提示。

## 汇编代码功能
`Ch16_01_fasm.asm` / `Ch16_01_fasm.s` 实现：

```c
int GetProcessorVendorInfo_a(char* vendor, size_t vendor_len,
    char* brand, size_t brand_len);
```

Windows x64 参数顺序为 `rcx=vendor, rdx=vendor_len, r8=brand, r9=brand_len`；System V 下为 `rdi/rsi/rdx/rcx`。

- 要求 `vendor_len >= 13`、`brand_len >= 49`，否则返回表示失败的错误码。
- 执行 `cpuid`（EAX=0）查询最大标准 leaf 值（保存在 EAX）和厂商字符串：把 EBX、EDX、ECX 依次写入 `vendor[0..11]`，并写入 NUL 结束符。
- 再执行 `cpuid`（EAX=80000000h）查询扩展 leaf 上限；若 `>= 80000004h`，则依次用 EAX=80000002h/80000003h/80000004h 三次 CPUID 把 48 字节品牌字符串写入 `brand` 并以 NUL 结尾。
- 每次 CPUID 会破坏 RAX/RBX/RCX/RDX，因此用 `push rbx` + `.pushreg rbx` / `.endprolog` 保存非易失寄存器并生成展开信息；成功返回最大 leaf 值。
