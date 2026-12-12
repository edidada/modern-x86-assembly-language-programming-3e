# Ch16_05 — AVX2 批量替换字符串中的指定字符

## exe 功能
用随机字符串生成器产生 500 个长度 0～67、字符范围 `A`～`K` 的字符串（两份相同副本），分别用 C++ 和 AVX2 把字符 `D` 替换为 `-`，打印前 11 个用例的替换前后字符串与替换次数，并校验两版结果一致；最后以 5 万字符串运行基准测试。

## 汇编代码功能
`Ch16_05_fasm.asm` / `Ch16_05_fasm.s` 实现：

```c
size_t ReplaceChar_avx2(char* s, char char_old, char char_new);
```

Windows x64 下 `rcx=s, rdx=char_old, r8=char_new`；System V 下为 `rdi/rsi/rdx`。返回值是替换次数。

- **第一阶段（对齐）**：用通用寄存器逐字符扫描，直到指针 16 字节对齐（`test rcx,0fh`）；遇 NUL 结束，匹配 `char_old` 就写入 `char_new` 并递增计数。
- **第二阶段（SIMD 主循环）**：`vpxor xmm0,xmm0,xmm0` 生成全零（NUL 掩码），`vpbroadcastb` 把 `char_old`/`char_new` 广播为 16 字节。每次 `vmovdqa` 读 16 字符，`vpcmpeqb xmm4,xmm3,xmm0` + `vpmovmskb` 检测 NUL，一旦发现就跳到尾部处理。
- 若无 NUL，则 `vpcmpeqb xmm4,xmm3,xmm1` 找出所有等于 `char_old` 的字节，`vpmovmskb` 生成位掩码后用 `popcnt` 统计匹配数（`add r9,r10`）。
- 用位运算完成条件替换：`vpandn xmm5,xmm4,xmm3` 保留不匹配字符，`vpand xmm3,xmm4,xmm2` 取出新字符，`vpor` 合并后 `vmovdqa` 写回。
- **第三阶段（尾部）**：遇到 NUL 或剩余不足 16 字节时退回标量循环，逐个处理直到字符串结束；最后 `mov rax,r9` 返回替换总数。
