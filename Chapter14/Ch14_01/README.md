# Ch14_01 — AVX-512 打包 F32/F64 数学运算

## exe 功能
分别演示 512 位打包单精度与双精度浮点运算。程序构造两组 `ZmmVal`（16 个 float 或 8 个 double），调用 AVX-512 函数一次性算出加法、向下舍入（RD-SA）加法、减法、乘法、除法、最小值、最大值、平方根和绝对值共 9 组结果，并逐组打印输入与输出。

## 汇编代码功能
`Ch14_01_fasm.asm` / `Ch14_01_fasm.s` 实现两个函数：

- `void PackedMathF32_avx512(ZmmVal* c, const ZmmVal* a, const ZmmVal* b)`
- `void PackedMathF64_avx512(ZmmVal* c, const ZmmVal* a, const ZmmVal* b)`

Windows x64 下参数依次为 `rcx=c, rdx=a, r8=b`；System V 下为 `rdi=c, rsi=a, rdx=b`。

- 用 `vmovaps zmm0/zmm1` 从 `a`、`b` 载入 512 位数据；`c` 是 9 个 `ZmmVal` 的连续数组，每组结果间隔 64 字节。
- F32 版依次使用 `vaddps`、`vaddps zmm2,zmm0,zmm1{rd-sae}`、`vsubps`、`vmulps`、`vdivps`、`vminps`、`vmaxps`、`vsqrtps`（只对 a 开方）和 `vandps`（与广播的 `0x7fffffff` 掩码相与求绝对值）。
- `{rd-sae}` 表示采用“向负无穷舍入”并抑制所有浮点异常（Suppress All Exceptions），是 AVX-512 新增的舍入控制覆盖能力。
- F64 版使用对应的 `vaddpd/vsubpd/vmulpd/vdivpd/vminpd/vmaxpd/vsqrtpd/vandpd`，绝对值掩码为 `0x7fffffffffffffff`。
- 每条结果用 `vmovaps zmmword ptr [rcx+偏移],zmm2` 写回，尾部执行 `vzeroupper`。
