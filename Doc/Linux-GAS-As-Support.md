# Linux 上用 GNU `as`（GAS）汇编：设计方案

> 状态：**设计，尚未实施**。本轮只新增本文档，不改任何源码与构建脚本。

一句话结论：仓库里现有的 `.s` 是 **NASM 语法**，和 GNU `as` 没有任何关系；要让 Linux 上能用 `as`，必须**另起一套 AT&T 语法的新汇编源文件（`.S`）**，并在顶层 `CMakeLists.txt` 里增加一条并行的构建路径。现有 `.cpp/.h/.asm/.s`、`makefile`、`.vcxproj` 全部保持原样。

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

`%include`、`section`、`global`、`; 注释`、`default rel` 全是 NASM 伪操作，GNU `as` 一概不认识。`Include/ModX86Asm3eNASM.inc` 也标得很清楚：

```nasm
        default rel
        section .note.GNU-stack noalloc noexec nowrite progbits
```

所以「把 CMake 里的 NASM 换成 as」这条路走不通——不是换个汇编器名字的问题，而是两套完全不同的源语言。已确认的两次选择也正是基于此：

- 汇编语法：**AT&T**（GAS 原生，不是 `.intel_syntax noprefix` 的折中）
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

## 3. 新增文件（不修改任何已有文件）

| 新增 | 命名 | 作用 |
|---|---|---|
| GAS 汇编源 | `ChNN_MM_gas.S` | **大写 `S`**：CMake/GCC 先做 C 预处理再交给 `as`，`.include` 才能生效；小写 `.s` 继续归 NASM |
| GAS 公共头 | `Include/ModX86Asm3eGAS.inc` | `.section .note.GNU-stack,"",@progbits`。`default rel` 不需要，RIP 相对改为逐处显式写 |
| GAS 谓词常量 | `Include/cmpequ_fp_gas.inc`、`cmpequ_int_gas.inc` | 把 `equ` 改成 `.equ NAME, value` |

函数符号、签名与 System V AMD64 调用约定（整数参数 `rdi/rsi/rdx/rcx/r8/r9`，浮点 `xmm0..`）与 NASM 版一致，C++ 侧无需任何改动。

---

## 4. 顶层 `CMakeLists.txt` 的改动设计

所有新增逻辑都在 `if(NOT WIN32 …)` 内，Windows 分支零改动。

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
| `%include "x.inc"` | `.include "x_gas.inc"` |
| `equ NAME, value` | `.equ NAME, value` |
| `%macro` / `%endmacro` | `.macro` / `.endm`（10 个文件，需人工复核） |
| `; 注释` | `# 注释` |
| `db/dw/dd/dq` | `.byte/.word/.long/.quad` |
| `times N db 0` | `.zero N` |

### AT&T 特有的高风险点

- **操作数顺序反转**：`sub/cmp/除法/移位` 等非交换指令风险最高，必须逐条核对（上面 `sub` 的例子就是最典型的坑）。
- **尺寸后缀**：内存操作数有歧义时要写 `movl/movq/movb`，SSE/AVX 指令自身已带后缀（`vmovss` 等）则不用。
- **寄存器前缀**：`%rax/%xmm0/%k1`，立即数前缀 `$`。
- **RIP 相对**：INTEL 写法 `default rel` 不会继承，全局符号显式写 `sym(%rip)`。
- **AVX-512 opmask 与 gather/scatter**：NASM `{k1}{z}` 与 GAS 的掩码写法差异大，建议拿 `Ch13_04`、`Ch10_05` 单独做高难度验证。

---

## 6. 实施与验证顺序（确认后再动文件）

1. **试点**：写 `Ch02_01_gas.S` + 最小 CMake 改动，验证 `ASM` 与 `ASM_NASM` 双语言共存、两个 target 都能构建且输出一致。
2. **高风险样例**：再挑一个 AVX-512 / gather 示例验证 opmask、非交换指令与 RIP 相对写法。
3. **批量生成**：其余 `.S` 机械转换 + 人工复核宏与非交换指令。
4. **全量验证**：逐个对比 gas / nasm 可执行程序的输出；跑 CTest（`X86ASM_TEST_GAS=ON`）。
5. **独立 commit**：只包含新增 `.S`、GAS include、顶层 `CMakeLists.txt` 改动和本文档，不夹带存量文件。

---

## 7. 相关文档

- `Doc/Ch02_01-Asm-Source-Selection.md`：现有 `.asm` / `.s` 是怎么按平台二选一的
- `Doc/Ch02_01-Cpp-Calls-Asm.md`：C++ 如何调用汇编函数
- `Doc/CLion-Debugging-Asm.md`：CLion 调试汇编的环境与命令
- `Doc/Debugging.md`：通用调试说明
