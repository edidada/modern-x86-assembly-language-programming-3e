# Ch16_02 — 用 CPUID/XGETBV 检测 AVX 与 AVX-512 特性

## exe 功能
先显示 CPU 厂商与品牌字符串，再通过汇编函数读取 12 个特性标志（POPCNT、AVX、AVX2、FMA、AVX512F、AVX512VL、AVX512DQ、AVX512BW、AVX512_VBMI、AVX512_VBMI2、AVX512_FP16、AVX512_BF16）并以表格形式打印每项是否支持。

## 汇编代码功能
该目录包含两组汇编文件：

- `Ch16_02_fasm.asm` / `.s`：`GetCpuidFlags_a(uint8_t* flags, size_t flags_len)`
- `Ch16_02_fasm2.asm` / `.s`：`GetProcessorVendorInfo_a(...)`，与 Ch16_01 相同，用于先取得厂商/品牌字符串。

`GetCpuidFlags_a()` 的实现要点：

- 检查 `flags_len >= 12`（`FL_NUM_FLAGS`），把数组全部清零。C++ 命名空间 `CpuidFlags` 中的枚举值必须与汇编中的 `FL_*` 常量一一对应且从 0 连续编号。
- 用 `cpuid` EAX=0 确认支持 leaf 7；用 `cpuid` EAX=1 检查 `OSXSAVE`（ECX bit 27）、AVX（bit 28）、FMA（bit 12）、POPCNT（bit 23）。
- 用 `xgetbv`（ECX=0）读取 XCR0，确认操作系统已保存 XMM/YMM（bit 1、2）以及 AVX-512 的 opmask/ZMM 状态（bit 5、6、7），因为 CPU 支持但 OS 未启用时不能使用这些指令。
- 用 `cpuid` EAX=7, ECX=0 检查 EBX 中的 AVX2（bit 5）、AVX512F（16）、AVX512DQ（17）、AVX512BW（30）、AVX512VL（31），以及 ECX 中的 VBMI（bit 1）、VBMI2（bit 6）和 EDX 中的 FP16（bit 23）、BF16（bit 22）。
- 只有 CPU 位和 OS 状态位都满足时才把对应 `flags[i]` 置 1；函数返回 bool。
