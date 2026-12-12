# Ch04_03 — 二维数组转置求平方

## exe 功能
对 3×6 的 `int32_t` 矩阵 `x[j][i]`，用 C++ 与汇编分别计算 `y[i][j] = x[j][i]²`（把 3×6 转置为 6×3 并逐元素平方），随后打印三矩阵对应元素并在不一致时提示错误。

## 汇编代码功能
`Ch04_03_fasm.asm` / `Ch04_03_fasm.s` 实现 `void CalcMat2dSquares_a(int32_t* y, const int32_t* x, size_t m, size_t n)`：
- 检查 `m`、`n` 均非 0；MASM 版本保存非易失寄存器 r12。
- 双层循环：外层 i、内层 j。源下标用 `j*m + i`，目标下标用 `i*n + j`，乘以 4（元素字节数）后分别用 `[rdx+rax*4]`、`[rcx+rax*4]` 读取/写入（NASM 用 rsi/rdi），体现行主序二维数组的线性寻址与转置。
