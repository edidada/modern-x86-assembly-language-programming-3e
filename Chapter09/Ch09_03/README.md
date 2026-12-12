# Ch09_03 — 打包整数/浮点类型转换

## exe 功能
通过 `CvtOp` 枚举调用同一个 AVX 函数完成 6 种打包转换：I32→F32、F32→I32、I32→F64、F64→I32、F32→F64、F64→F32。程序对每种转换打印输入 a 和输出 b 的相应视图（整数、单精度或双精度）。

## 汇编代码功能
`Ch09_03_fasm.asm` / `Ch09_03_fasm.s` 实现 `bool PackedConvertFP_avx(const XmmVal& a, XmmVal& b, CvtOp cvt_op)`：
- 校验 `cvt_op`，以跳转表 `CvtOpTable`（顺序必须与头文件枚举一致）转到相应代码块，成功返回 true。
- 使用 `vcvtdq2ps/vcvtps2dq/vcvtdq2pd/vcvtps2pd/vcvtpd2ps` 等打包转换指令，把 128 位 XmmVal 中的整数与浮点通道互相转换；部分转换只处理低位元素，高位输出置零。
