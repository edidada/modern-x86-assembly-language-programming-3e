# Ch13_04 — AVX-512 统计灰度图像范围像素及均值/标准差

## exe 功能
加载 `Data/TestImageB.png`，对 `[40,230]` 灰度范围内的像素，分别用 C++ 和 AVX-512 统计有效像素数、像素和、平方和、均值与样本标准差，并排打印两版结果；随后运行基准测试。

## 汇编代码功能
`Ch13_04_fasm.asm` / `Ch13_04_fasm.s` 实现 `void CalcImageStats_avx512(ImageStats& im_stats)`：
- 汇编中重建与 C++ 一致的 `IS` 结构，调用 `CheckArgs()` 校验参数；每轮处理 64 个像素，用 `vpcmpub` 生成范围内掩码把越界像素置 0，并统计范围内像素数。
- `UpdateSumVars_M` 用 `vextracti64x2 + vpmovzxbd` 把字节扩展成 dword，用 `vpaddd/vpmulld` 更新像素和与平方和（16 个 dword 通道）。
- `UpdateQwords_M` 与 `SumQwords_M` 宏把 dword 通道逐级扩展/归约为 64 位总和，最后计算均值和标准差写回结构。
