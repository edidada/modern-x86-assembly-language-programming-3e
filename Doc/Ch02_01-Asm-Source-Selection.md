# Ch02_01：`.asm` 和 `.s` 是怎么自动二选一的

一句话结论：**exe 在运行期不做任何区分**。`Ch02_01_fasm.asm`（MASM / Windows）和 `Ch02_01_fasm.s`（NASM / Linux）是同一个函数 `AddSubI32_a` 的两份平台实现，构建系统在配置阶段按平台只挑一个进编译，另一个连编译规则都不会生成。

---

## 1. 三条构建路径分别怎么选

| 构建方式 | 选中的源文件 | 依据 |
|---|---|---|
| 书自带 VS 工程 `Ch02_01.vcxproj` | `Ch02_01_fasm.asm` | 工程里显式写了 `<MASM Include="Ch02_01_fasm.asm" />`；`.s` 不在工程里，MSBuild 不知道它存在 |
| Linux `makefile` | `Ch02_01_fasm.s` | `ASMFILES = $(wildcard *.s)`，只 glob `.s` 后缀 |
| 根 `CMakeLists.txt` | Windows 选 `.asm`，其他宿主选 `.s` | 见下面第 2 节 |

`.h` 里那行注释 `// Ch02_01_fasm.asm, Ch02_01_fasm.s` 只是给人看的说明，不参与任何构建决策。

---

## 2. CMake 的做法（核心三处）

**第一处：按宿主平台确定汇编器和扩展名**（`CMakeLists.txt` 第 36–41 行）

```cmake
if(CMAKE_HOST_WIN32)
    set(X86ASM_ASM_LANGUAGE ASM_MASM)     # 汇编器 = ml64
    set(X86ASM_ASM_EXTENSION asm)         # 只收 *.asm
else()
    set(X86ASM_ASM_LANGUAGE ASM_NASM)     # 汇编器 = nasm
    set(X86ASM_ASM_EXTENSION s)           # 只收 *.s
endif()
```

这个变量还决定 `project(... LANGUAGES CXX ${X86ASM_ASM_LANGUAGE})`，也就是整个工程只会启用一种汇编语言。

**第二处：每个示例只 glob 对应扩展名**（第 127 行）

```cmake
file(GLOB example_asm_files ${example_src_dir}/*.${X86ASM_ASM_EXTENSION})
```

**第三处：显式指定源文件语言**（第 131 行）

```cmake
set_source_files_properties(${example_asm_files} PROPERTIES LANGUAGE ${X86ASM_ASM_LANGUAGE})
```

第三处不能省。CMake 对 `.asm` / `.nasm` 这类源文件的默认关联指向 NASM 那一套，不显式声明语言的话，Windows 上的 `.asm` 可能被当作 NASM 源处理，或者在只启用 `ASM_MASM` 的工程里匹配不到工具。仓库里这段代码的注释原话就是 "CMake only maps .asm/.nasm to ASM_NASM automatically, so tell it explicitly that these sources use the platform assembler."

于是 Windows 的构建图里只有 `Ch02_01_fasm.asm.obj` 一个汇编目标文件，`.s` 连规则都不生成；Linux 上反过来。

---

## 3. 为什么不会"两个都链进去"

两个文件导出的是同一个符号：

- `.asm`：`AddSubI32_a proc` ... `AddSubI32_a endp`（MASM 的 `proc` 默认 public）
- `.s`：`global AddSubI32_a` + `AddSubI32_a:`

所以只要同时进链接，就是重复定义（MSVC `LNK2005`、GNU ld `multiple definition of 'AddSubI32_a'`）。现在这套设计靠"只 glob 一个扩展名"天然避免，C++ 侧看到的永远只有一份实现，头文件也只需要一个 `extern "C"` 声明。

---

## 4. 怎么验证

Windows（本仓库默认路径）：

```powershell
cmake --build cmake-build-debug --target Ch02_01     # 日志里只有 Assembling ...Ch02_01_fasm.asm
Select-String -Path cmake-build-debug\build.ninja -Pattern "Ch02_01_fasm"
dumpbin /symbols cmake-build-debug\CMakeFiles\Ch02_01.dir\Chapter02\Ch02_01\Ch02_01_fasm.asm.obj | Select-String AddSubI32_a
```

`build.ninja` 里只会出现 `Ch02_01_fasm.asm.obj`，搜不到任何 `.s` 的记录；`dumpbin` 只看到一个 `AddSubI32_a`。

Linux：

```bash
make                      # 日志里只有 nasm ... Ch02_01_fasm.s
nm Ch02_01_fasm.o | grep AddSubI32_a
```

---

## 5. 四个容易踩的边界

- **CLion 挂 WSL 工具链时选的是 `.s`**。判断依据是"跑 CMake 的那台机器的宿主系统"，不是 IDE 在哪。WSL 里 CMake 是 Linux 进程，`CMAKE_HOST_WIN32` 为假，于是自动切 NASM 和 `.s`，参数寄存器也跟着变成 System V 的 `edi/esi/edx/ecx`。调汇编时别把两套 ABI 搞混。
- **Windows 上不存在"用 MinGW 编 `.s`"这条捷径**。`if(WIN32)` 分支固定 `ASM_MASM`，Windows 宿主只会去驱动 `ml64.exe` 处理 `.asm`。
- **同目录不能出现两个同扩展名的实现**。`file(GLOB ...)` 会把它们全部收进来，符号重复直接链接失败。新增示例请沿用 `<名字>_fasm.asm` / `<名字>_fasm.s` 的命名。
- **CMake 的 glob 发生在配置阶段**。新加了一个 `.asm` 文件后，要让 CLion 重新 Reload CMake（或手动 `cmake -S . -B build`），否则构建图里没有它；这一步书自带的 `makefile` 不需要，因为 `$(wildcard)` 在每次 make 时求值。

---

相关文档：`Doc\Ch02_01-Cpp-Calls-Asm.md`（C++ 如何调用这个函数）、`Doc\CLion-Debugging-Asm.md`（CLion 调试汇编的环境与命令）、`Doc\Ch02_01-Debug-Asm-With-Cpp-Breakpoints.md`（断点打在 C++ 上时怎么调 `.asm`）。
