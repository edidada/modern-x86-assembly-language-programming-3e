# Ch05_06 — AVX 标量转换与 MXCSR 舍入控制

## exe 功能
使用 `Uval` 联合体和 `CvtOp` 枚举演示 10 种标量类型转换（int32↔float、int32↔double、int64↔float、int64↔double、float↔double）。对 7 个典型输入，分别以 Nearest、Down、Up、Zero 四种舍入模式转换，打印每种模式下的结果。

## 汇编代码功能
`Ch05_06_fasm.asm` / `Ch05_06_fasm.s` 实现 `bool ConvertScalar_avx(Uval* des, const Uval* src, CvtOp cvt_op, RC rc)`：
- 校验 `cvt_op`，用宏 `GetRC_M` 通过 `vstmxcsr` 读取原 MXCSR.RC 并保存，`SetRC_M` 通过 `vldmxcsr` 设置新的舍入模式；函数结束前恢复原舍入模式。
- 用跳转表按 `CvtOp` 分支到对应转换代码块（表顺序必须与头文件枚举一致），使用 `vcvtss2si/vcvtsd2si/vcvtsi2ss/vcvtsi2sd/vcvtss2sd/vcvtsd2ss` 等 AVX 标量转换指令。
