# Chapter16 — CPU 特性检测与高级 SIMD 应用

## 章节概述
涵盖两方面内容：使用 CPUID / XGETBV 检测处理器厂商与品牌字符串、最大 leaf 以及 AVX/AVX-512 特性支持（同时检查 OS 的 XCR0 状态位）；以及 AVX2 的实际应用——两幅灰度图像求绝对差（含非临时存储）、SOA 结构向量叉积（含非临时存储）和字符串字符批量替换。

## 涵盖的技术主题
- CPUID 查询厂商字符串、品牌字符串与最大 leaf
- CPUID + XGETBV 检测 AVX/AVX512 特性及操作系统支持
- 绝对差图像：U8→字零扩展、vpabsw、vpackuswb
- SOA（分离数组）结构与向量叉积、vmovntpd 非临时存储
- 字符串替换：对齐处理、vpcmpeqb / vpmovmskb / popcnt、三阶段处理

## 示例目录

| 目录 | 说明 |
|---|---|
| `Ch16_01` | 用 CPUID 查询处理器厂商与型号字符串 |
| `Ch16_02` | 用 CPUID/XGETBV 检测 AVX 与 AVX-512 特性 |
| `Ch16_03` | AVX2 计算两幅灰度图像的绝对差 |
| `Ch16_04` | AVX2 计算 SOA 结构的向量叉积 |
| `Ch16_05` | AVX2 批量替换字符串中的指定字符 |

每个示例目录均有独立的 `README.md`，说明可执行文件功能与汇编代码的具体实现。
示例同时提供 MASM（`.asm`）与 NASM（`.s`）两种汇编源码，并附 C++ 对照实现。
