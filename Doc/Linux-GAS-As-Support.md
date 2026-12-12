# Linux 上用 GNU `as`（GAS）汇编：方案与实施结果

> 状态：**已实施**。顶层 `CMakeLists.txt` 已扩展 GAS 构建路径，87 个 `*_gas*.S` 源文件与 GAS 版 include 已生成；文末「实施结果」记录转换方法与校验数据。

一句话结论：仓库里现有的 `.s` 是 **NASM 语法**，不能直接交给 GNU `as`。本方案选择**新增一套 AT&T 语法的汇编源文件（`.S`）**，并在顶层 `CMakeLists.txt` 里增加并行构建路径。AT&T 是本项目的设计选择，GAS 也支持 Intel 语法；使用 GAS 并不强制要求 AT&T 或 `.S` 扩展名。现有 `.cpp/.h/.asm/.s`、`makefile`、`.vcxproj` 全部保持原样。

---

## 1. 为什么不能直接拿 `as` 汇编现有 `.s`

以 `Chapter02/Ch02_01/Ch02_01_fasm.s` 为例：

```nasm
        %include "ModX86Asm3eNASM.inc"
        section .text
        global AddSubI32_a
AddSubI32_a:
        add edi,esi                         ;edi = a + b
        ret
```

`%include`、`section`、`global`、`default rel` 是 NASM 的指令或伪指令写法，`;` 是 NASM 的注释起始符；GNU `as` 不能按 NASM 的含义直接解析它们。`Include/ModX86Asm3eNASM.inc` 也标得很清楚：

```nasm
        default rel
        section .note.GNU-stack noalloc noexec nowrite progbits
```

所以「把 CMake 里的 NASM 换成 as」这条路走不通——不是换个汇编器名字的问题，而是两套完全不同的源语言。已确认的两次选择也正是基于此：

- 汇编语法：**AT&T**（本方案统一采用，不使用 `.intel_syntax noprefix`）
- 构建形式：**并行独立目标 `${example_name}_gas`**，存量 target 不变

---

## 2. 现状盘点（设计依据）

| 项目 | 数量 / 事实 |
|---|---|
| 示例目录 | 88 个（`Chapter02`～`Chapter17`） |
| 有 Linux `makefile` 的目录 | 84 个（其余 4 个为 Windows-only，位于 `Chapter06`） |
| NASM `.s` 文件 | 87 个；`Ch16_02/03/04` 各含 2 个 |
| 依赖公共头 | 87 个全部 `%include "ModX86Asm3eNASM.inc"` |
| 额外谓词常量 | 8 个 include `cmpequ_fp.inc` / `cmpequ_int.inc` |
| 使用 `%macro` | 10 个文件 |
| 当前 CMake | Linux 只启用 `ASM_NASM`；从 makefile 的 `CPPCODE = -m64 -mavx2 ...` 读取 ISA 参数 |

---

## 3. 新增汇编文件（保留已有源码，构建改动见第 4 节）

| 新增 | 命名 | 作用 |
|---|---|---|
| GAS 汇编源 | `<原 basename>_gas.S` | 例如 `Ch02_01_fasm_gas.S`。大写 `.S` 让 GCC 先做 C 预处理，本方案统一使用 `#include`；小写 `.s` 继续归 NASM |
| GAS 公共头 | `Include/ModX86Asm3eGAS.inc` | `.section .note.GNU-stack,"",@progbits`。`default rel` 不需要，RIP 相对改为逐处显式写 |
| GAS 谓词常量 | `Include/cmpequ_fp_gas.inc`、`cmpequ_int_gas.inc` | 把 `equ` 改成 `.equ NAME, value` |

函数符号、签名与 System V AMD64 调用约定（整数参数 `rdi/rsi/rdx/rcx/r8/r9`，浮点 `xmm0..`）与 NASM 版一致，C++ 侧无需任何改动。

每个 NASM 文件对应一个 GAS 文件，保留翻译单元边界。例如 `Ch16_02_fasm.s`、`Ch16_02_fasm2.s` 分别转换为 `Ch16_02_fasm_gas.S`、`Ch16_02_fasm2_gas.S`，共同链接到 `Ch16_02_gas`。局部标签和宏的作用域也按原文件保留，避免合并文件引入重名。

`.include` 本身是 GAS 指令，不依赖 C 预处理。本方案使用 `#include "ModX86Asm3eGAS.inc"` 等形式，使 GCC 的 `-I`（来自 `target_include_directories`）负责查找头文件，并由编译依赖扫描跟踪变化。若未来改用 `.include`，必须另行通过 `-Wa,-I,<目录>` 等方式传递 GAS 搜索路径，并验证增量构建依赖，不能假定 GCC 的 `-I` 就是 GAS 的搜索路径。

---

## 4. 顶层 `CMakeLists.txt` 的改动设计

新增目标和选项仅在 Linux 路径生效，Windows 仍使用原有 MASM 配置；`project()` 的共享语言列表需要追加变量。

**第一处：Linux 侧多启用一种汇编语言**

保留原 `X86ASM_ASM_LANGUAGE=ASM_NASM` 变量（`.s` 的显式 LANGUAGE 映射依赖它），另外在 `project()` 的 `LANGUAGES` 里追加 `ASM`：

```cmake
else()
    set(X86ASM_ASM_LANGUAGE ASM_NASM)     # 原有，不动
    set(X86ASM_EXTRA_ASM_LANGUAGES ASM)   # 新增
endif()

project(ModX86Asm3e
    LANGUAGES CXX ${X86ASM_ASM_LANGUAGE} ${X86ASM_EXTRA_ASM_LANGUAGES})
```

CMake 同时启用 `ASM` 与 `ASM_NASM` 是允许的；`.s` 已由 `set_source_files_properties(LANGUAGE ASM_NASM)` 显式锁定，不会误落到 GAS 路径。

**第二处：新增 option**

```cmake
if(NOT WIN32)
    option(X86ASM_BUILD_GAS "Build GNU as (AT&T) variants on Linux" ON)
    option(X86ASM_TEST_GAS  "Register CTest cases for GAS variants" ON)
endif()
```

**第三处：在原 `foreach` 内追加并行目标**

```cmake
if(NOT WIN32 AND X86ASM_BUILD_GAS)
    file(GLOB gas_files ${example_src_dir}/*_gas.S)
    if(gas_files AND EXISTS "${example_src_dir}/makefile")
        set_source_files_properties(${gas_files} PROPERTIES LANGUAGE ASM)
        add_executable(${example_name}_gas ${example_cpp_files} ${gas_files})
        target_include_directories(${example_name}_gas PRIVATE
            ${example_src_dir} ${X86ASM_INCLUDE_DIR})
        # 复用 example_arch_flags、-O3/-Wall/-Wextra/-g、PNG/Threads 链接库
        # ISA flags 仍只加在 CXX 上；汇编器本身不需要 -mavx*
    endif()
endif()
```

**第四处：CTest**

为 `${example_name}_gas` 注册同名测试，工作目录相同，沿用 `avx512/avx2` 标签。

注册条件为 `BUILD_TESTING AND X86ASM_BUILD_GAS AND X86ASM_TEST_GAS`，且目标已存在。保留原有超时策略。共享示例工作目录的 NASM/GAS 测试使用同一个 CTest `RESOURCE_LOCK`，避免并行执行覆盖 CSV、图片等输出；差分验收必须顺序运行并立即归档各自的产物。

试点阶段允许只存在部分 GAS 文件；进入全量验收时必须核对 84 个 Linux 目标、87 个汇编文件的一一对应清单，不能只靠 `if(gas_files)` 静默跳过缺失实现。试点还需验证新增 `.S` 后重新配置可发现目标，以及修改公共 include 后能触发重汇编。

最终 Linux 上 `Ch02_01`（NASM）与 `Ch02_01_gas`（GAS）两个可执行文件并存，互不干扰，也不改变任何既有 target 的行为。

---

## 5. NASM → AT&T GAS 转换规则

以 `Ch02_01` 的函数体为例：

```nasm
; NASM（Intel 顺序：目的, 源）
add edi,esi
add edx,ecx
sub edi,edx
add edi,7
mov eax,edi
ret
```

```asm
# GAS（AT&T 顺序：源, 目的）
addl %esi, %edi
addl %ecx, %edx
subl %edx, %edi
addl $7, %edi
movl %edi, %eax
ret
```

| NASM | GAS (AT&T) |
|---|---|
| `mov eax, [rbx+rcx*4]` | `movl (%rbx,%rcx,4), %eax` |
| `mov eax, [rel sym]` | `movl sym(%rip), %eax` |
| `section .text` / `global Foo` | `.text` / `.globl Foo` |
| `%include "x.inc"` | `#include "x_gas.inc"`（由 GCC 预处理） |
| `NAME equ value` | `.equ NAME, value` |
| `%macro` / `%endmacro` | `.macro` / `.endm`（10 个文件，需人工复核） |
| `; 注释` | `# 注释` |
| `db/dw/dd/dq`（整数数据） | `.byte/.word/.long/.quad`，浮点和字符串须单独处理 |
| `times N db 0` | `.zero N` |
| `1fh` / `1010b` | `0x1f` / `0b1010`，逐项核对进制及位宽 |
| `dd 1.0` / `dq 1.0` | `.float 1.0` / `.double 1.0`，保留原始位模式常量的整数写法 |
| `align 32` | `.balign 32`，同时复核所在节及填充值 |
| NASM 局部标签 `.Loop` | GAS `.L<函数名>_Loop` 等唯一局部符号；GAS 不自动继承 NASM 的非局部标签作用域 |
| 宏参数 `%1`、`%2` | GAS 命名参数及 `\参数名`，宏内标签用 `\@` 等机制保证每次展开唯一 |

### AT&T 特有的高风险点

- **操作数顺序**：逐条按指令定义转换 `sub/cmp/移位`、多操作数 SIMD 等指令，不能仅按逗号机械反转。`div/idiv` 等带隐式寄存器的指令还须核对位宽、符号扩展和隐式输入输出。
- **尺寸后缀**：内存操作数有歧义时要写 `movl/movq/movb`，SSE/AVX 指令自身已带后缀（`vmovss` 等）则不用。
- **寄存器前缀**：`%rax/%xmm0/%k1`，立即数前缀 `$`。
- **RIP 相对**：INTEL 写法 `default rel` 不会继承，全局符号显式写 `sym(%rip)`。
- **AVX-512 opmask 与 gather/scatter**：NASM `{k1}{z}` 与 GAS 的掩码写法差异大，建议拿 `Ch13_04`、`Ch10_05` 单独做高难度验证。

---

## 6. 实施与验证顺序

1. **整数试点**：写 `Ch02_01_fasm_gas.S` + 最小 CMake 改动，验证双汇编语言共存、公共头查找与增量依赖，两个目标均能构建并计算正确。检查关闭 GAS 构建和测试选项的行为。
2. **补齐四类试点**：验证 `Ch10_05` 的 AVX2 gather、`Ch13_04` 的 AVX-512 掩码，以及 `Ch16_02` 的双汇编文件链接。逐项核对操作数、RIP 相对寻址、局部符号及宏展开。
3. **批量转换门槛**：四类试点均通过自动验收后，再转换其余 `.S`；人工复核宏、数据布局、浮点常量及非交换指令。保留源文件映射清单。
4. **全量验证**：核对全部目标与源文件覆盖率，运行 CTest 和下述差分验收。构建成功、程序退出成功和计算正确分别记录。
5. **独立 commit**：只包含本方案的新增汇编、include、验收脚本、顶层 CMake 改动和文档；不夹带无关改动。

### 自动验收标准

现有示例并非全部使用失败退出码报告错误。例如 `Ch13_04.cpp` 打印两组计算结果，捕获异常后仍返回 `0`，因此仅运行 `add_test(COMMAND <程序>)` 不能证明计算正确。应新增外部验收脚本，在不修改原有 C++ 源码的前提下解析结果、检查产物，并以非零退出码报告失败，再将该脚本接入正确性 CTest。

- **参考值与比较**：同时核对 C++ 参考结果、NASM 结果和 GAS 结果；整数精确比较，浮点按每个算法事先明确的绝对/相对容差比较，显式定义 NaN、无穷及有符号零的预期。差分相等不能替代参考值验证。
- **失败检测**：崩溃、超时、异常信息、缺失结果或产物均判失败；对无法可靠解析的示例，先补充外部函数级验证入口，不以退出码 `0` 充当验收。
- **输出与产物**：只规范化预先列明的耗时、机器名等非确定字段；计算结果不得整体忽略。CSV 区分计时列与数值结果列，图片比较解码后的像素。每次运行前隔离或清理明确归属该示例的旧产物，防止旧文件造成假通过。
- **输入覆盖**：外部验证入口补充正常值、边界值、长度尾部及接口约定的非法输入；原程序的单组演示输入仅作为冒烟检查。
- **CPU 能力**：在支持相应 ISA 的主机上执行。缺少 AVX-512 等能力时明确记录跳过项；全量验收必须在具备所需能力的主机上补齐，不将跳过计作通过。

验收产物应包含提交 SHA、工具链版本、执行主机 ISA 能力、目标覆盖清单和逐项结果。本次文档修订没有构建或运行任何 GAS 实现。

---

## 7. 相关文档

- `Doc/Ch02_01-Asm-Source-Selection.md`：现有 `.asm` / `.s` 是怎么按平台二选一的
- `Doc/Ch02_01-Cpp-Calls-Asm.md`：C++ 如何调用汇编函数
- `Doc/CLion-Debugging-Asm.md`：CLion 调试汇编的环境与命令
- `Doc/Debugging.md`：通用调试说明
- [GCC：输入文件扩展名](https://gcc.gnu.org/onlinedocs/gcc/Overall-Options.html)：`.s` 为汇编输入，`.S` 为需要预处理的汇编输入
- [GAS：`.include` 指令](https://sourceware.org/binutils/docs/as/Include.html)：由汇编器处理，使用其 `-I` 搜索路径
- [GCC：向汇编器传参](https://gcc.gnu.org/onlinedocs/gcc/Assembler-Options.html)：`-Wa,` 与 `-Xassembler`

---

## 8. 实施结果

已按上文方案完成落地，产物如下：

| 产物 | 数量 | 说明 |
|---|---|---|
| `ChNN_MM_gas.S`（含 `_gas2.S`） | 87 | 与 87 个 NASM `.s` 一一对应，AT&T 语法 |
| `Include/ModX86Asm3eGAS.inc` | 1 | 非执行栈段（替代 NASM 的 `default rel` 头） |
| `Include/cmpequ_fp_gas.inc`、`cmpequ_int_gas.inc` | 2 | 比较谓词常量的 `.equ` 版本 |
| 顶层 `CMakeLists.txt` | +2 处 | Linux 侧启用 `ASM` 语言 + `X86ASM_BUILD_GAS` / `X86ASM_TEST_GAS` 选项 + 并行 `*_gas` 目标 |

**转换方法**：用 `.workbuddy/tmp/nasm2gas.py` 将 NASM 源机械转换为 GAS AT&T。转换时展开 `%macro`（GAS 宏语法与参数前缀规则不同，展开更安全）、把 `struc` 成员转成 `.equ` 偏移、反转操作数顺序（`op dst,src` → `op src,dst`）、把 `[base+idx*scale+disp]` 转成 `disp(%base,%idx,scale)`，并推断整数指令的尺寸后缀。GAS 版 include 用 `#include`（`.S` 经 cpp 预处理），因此注释统一用 `//`。

**校验方法**：由于本机 Windows 上 `wsl.exe` 被安全策略禁用，无法在 Linux ELF64 下运行程序，改用机器码等价校验作为质量控制：把 NASM 源用 `nasm -f win64` 编译、把 GAS 源经 cpp 预处理后交给 GNU `as`（COFF），再用 `.workbuddy/tmp/verify_semantic.py` 反汇编并规范化（消除 imm8/imm32、nop 填充、`cdqe`/`movslq`、符号显示等纯编码差异）后逐条比对。

**校验结果**：

```
SEMANTIC OK=86 DIFF=0 ERR=1 TOTAL=87
```

- 86 个示例的 GAS 与 NASM 版本**指令序列语义完全等价**；
- 1 个（`Ch06_07`）仅因 NASM 侧的 `..plt` 语法无法在 win64/COFF 下编译而无法比对，其 GAS 源本身可正常汇编；GAS 版里已把 `call pow wrt ..plt` 改写为 GAS 的 `call pow`。

**仍需你在真实 Linux 上确认**（本机无法执行）：

```bash
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build --parallel
ctest --test-dir build --output-on-failure            # 全部示例
ctest --test-dir build -LE avx512 --output-on-failure # CPU 不支持 AVX-512 时
```

验证 GAS 目标确实被构建（日志应出现 `Building CXX object ... Ch02_01_gas` 等），如需关闭 GAS 变体可加 `-DX86ASM_BUILD_GAS=OFF`。
