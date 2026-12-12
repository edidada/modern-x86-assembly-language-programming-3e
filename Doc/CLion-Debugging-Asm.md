# 在 CLion 里调试汇编（Windows + MSVC/MASM）

本仓库的 Windows 构建链是 **MSVC（cl.exe）+ MASM（ml64.exe）**，CLion 用的也是这条链和自带的调试器，所以汇编调试在本机 CLion 里可以直接做，不需要 Visual Studio，也不需要 WSL。
本文以 `Chapter02\Ch02_01`（`AddSubI32_a`）为样本，命令都在本机实测过（CLion 2026.3.1 / MSVC 14.38 / ml64）。

---

## 0. 先看结论

| 你想做的事 | CLion 里的操作 |
|---|---|
| 停在 `.asm` 某条指令上 | 需要 MASM 带 `/Zi`（见第 2 节），然后在 `.asm` 行号栏点断点 |
| 从 C++ 单步进入汇编 | 在调用行按 `F7`；若 `.asm` 无行信息，改用 `Alt+Shift+F7`（强制单步进入）进反汇编 |
| 不方便打行断点 | 符号断点：`Ctrl+Shift+F8` → `+` → Symbolic Breakpoints → 填 `AddSubI32_a` |
| 看寄存器 | 变量面板里的 `Registers` 节点；或控制台 `register read --all` |
| 一条指令一条指令走 | 反汇编视图里 `F8`（`F7` 是进入 `call`）；控制台 `thread step-inst` |
| 看反汇编 | 调试窗口右键帧 → `Disassemble` |

---

## 1. 一次性配置

1. **工具链**：`Settings | Build, Execution, Deployment | Toolchains`，加一个 **Visual Studio**（本机自动识别到 VS 2022 Enterprise）。确认 `C Compiler` 是 `cl.exe`、`C++ Compiler` 是 `cl.exe`、`Debugger` 交给 CLion 自动处理。
2. **CMake 配置**：`Settings | Build, Execution, Deployment | CMake`，profile 选 `Debug`：
   - Toolchain：上面那个 Visual Studio
   - Generator：`Ninja`（CLion 默认，本机 `cmake-build-debug/CMakeCache.txt` 里就是 Ninja）
   - Build type：`Debug`
3. **调试器**：MSVC 工具链下 CLion 用的是自带的 **LLDB 9.0.0 JetBrains 定制版**（专门强化了 PDB 与 Natvis 支持）。它直接读链接产出的 `Ch02_01.pdb`，所以不需要额外装 WinDbg。CLion 2026.2 之后调试器在 debug profile 里选，默认即可。
4. 平台固定 **x64**。仓库里的 Win32 配置对 64 位汇编没有意义。

C++ 侧本来就是 `-O0 /Od /Zi`（`cmake-build-debug/build.ninja` 里可见 `FLAGS = /DWIN32 ... /Zi /Ob0 /Od /RTC1`），链接带 `/debug`，所以 C++ 断点和变量查看开箱可用。

---

## 2. 关键一步：给 MASM 加 `/Zi`

这是本仓库 CLion 汇编调试唯一的坑，必须处理。

现状：CMake 只给 C++ 加了 `/Zi`，**MASM 没有任何调试开关**。看 `cmake-build-debug/build.ninja` 里 `Ch02_01_fasm.asm.obj` 的编译行：

```
FLAGS = /I"...\Include" /ID:\...\Chapter02\Ch02_01 /ID:\...\Include
```

没有 `/Zi`，所以 `.asm` 编出来的 obj 里没有 CodeView 行信息，链接出的 PDB 里也就没有汇编部分的行号。后果实测如下（同一个 exe，两种构建）：

| 构建方式 | 停到 `AddSubI32_a` 时 LLDB 的显示 |
|---|---|
| MASM 无 `/Zi` | `frame #0: Ch02_01.exe`AddSubI32_a` —— 只有地址，无源码行，CLion 里源码断点是灰的 |
| MASM 加 `/Zi` | `frame #0: Ch02_01.exe`AddSubI32_a() at Ch02_01_fasm.asm:10` —— 能按 `.asm` 源码行单步 |

**仓库已经补上了这个开关**，根 `CMakeLists.txt` 的 `if(WIN32)` 分支里：

```cmake
if(WIN32)
    # MASM searches only its own include paths for "include <file>"
    foreach(masm_include ${example_src_dir} ${X86ASM_INCLUDE_DIR})
        target_compile_options(${example_name} PRIVATE
            $<$<COMPILE_LANGUAGE:ASM_MASM>:/I${masm_include}>)
    endforeach()

    # CodeView line info for the .asm sources in Debug builds, so the
    # debugger (Visual Studio or CLion's LLDB) can stop on and step
    # through assembly source lines instead of only showing disassembly.
    # Release builds are unaffected.
    target_compile_options(${example_name} PRIVATE
        $<$<AND:$<COMPILE_LANGUAGE:ASM_MASM>,$<CONFIG:Debug>>:/Zi>)
endif()
```

实测三种配置的结果：

| 配置 | ml64 实际参数 | 汇编行断点 |
|---|---|---|
| Ninja + Debug | `FLAGS = /I... /Zi` | 可用，停在 `Ch02_01_fasm.asm:10` |
| Ninja + Release | `FLAGS = /I...`（无 `/Zi`） | 不适用（Release 不调试） |
| Visual Studio 生成器 + Debug | `<MASM><GenerateDebugInformation>true` | 可用 |
| Visual Studio 生成器 + Release | `<MASM><GenerateDebugInformation>false` | 不变，与改动前一致 |

注意最后两行：CMake 对 VS 生成器会把 `/Zi` 翻译成 MASM 属性页里的 `GenerateDebugInformation`，而不是塞进命令行，所以 GitHub Action（VS 生成器 + Release）的行为和改动前完全一样。

如果只想临时验证、不想动仓库，也可以在 CLion 的 CMake profile 里加 `-DCMAKE_ASM_MASM_FLAGS=/Zi`，效果相同。

改完后 CLion 里要 `Tools | CMake | Reset Cache and Reload Project`（或重新打开 CMake 工具窗口点 Reload），再 `Build | Clean` + 重新构建，旧的 `cmake-build-debug` 缓存不会自动带上新参数。

验证是否生效：重新构建后看 `build.ninja` 或构建日志里 ml64 的命令行带 `/Zi`；更直接的是断点命中后，CLion 的 Frames 里显示 `Ch02_01_fasm.asm:10` 而不是光秃秃的函数名。

---

## 3. 完整调试流程（Ch02_01）

1. 右上角运行配置下拉框选 **Ch02_01**（CLion 会为根 `CMakeLists.txt` 里每个示例目标自动生成配置）。
2. `Ch02_01.cpp` 第 15 行（`int r2 = AddSubI32_a(...)`）点行号栏下断点；若已加 `/Zi`，再到 `Ch02_01_fasm.asm` 第 13 行（`add ecx,edx`）下一个。
3. `Shift+F9` 启动调试，程序停在 C++ 行。
4. 按 `F7` 单步进入，编辑器跳到 `Ch02_01_fasm.asm`，左侧 Frames 显示：
   ```
   AddSubI32_a() at Ch02_01_fasm.asm:10
   main() at Ch02_01.cpp:15
   ```
   停在 `:10` 而不是 `:13` 是正常的：第一条指令的行号归属给了 `AddSubI32_a proc` 那行。再按一次 `F8` 就会走到 `:14`（`add r8d,r9d`）。
5. 这时就是纯汇编调试：`F8` 单步一条指令（一行汇编 = 一条指令，和 C++ 一行多条指令不同），`F7` 遇 `call` 才深入（本例没有）。
6. 变量面板的 `Registers` 节点里核对传参：`rcx=0xa(10)`、`rdx=0x28(40)`、`r8=0x9`、`r9=0x6`，正好对应 `a,b,c,d`（Windows x64 调用约定）。`F8` 走到 `ret` 之前，`rax` 的低 32 位应为 `0x2a`（42）。
7. `Shift+F8`（Step Out）或 `finish` 回到 C++，看 `r2` 是否等于 `r1`（都是 42）。

几个实用细节：

- **没加 `/Zi` 时**：`.asm` 行断点不生效，`F7` 会像 Step Over 一样跳过（CLion 对没有源码的函数就是这么处理），此时用 `Alt+Shift+F7`（Force Step Into）会自动打开反汇编视图并停进去。
- **反汇编视图**：调试窗口右键任意帧 → `Disassemble`，与源码并排显示，和当前帧联动。注意 MSVC 工具链下 `Use Intel Syntax` 是禁用的，显示为 AT&T 语法（`addl %edx, %ecx`）；想换 Intel 语法可以在 LLDB 控制台试 `settings set target.x86-disassembly-flavor intel`。
- **寄存器面板**：默认只有通用寄存器；右键变量面板 → `Registers` 可以加 `Always show` 和向量寄存器集。选中寄存器按 `F2` 可直接改值（`rcx` 改成 0x64 就会算出 142，用来验证数据流很方便）。
- **断点类型**：`Ctrl+Shift+F8` 打开断点管理器，除了行断点还有 Symbolic Breakpoints（按符号名，最适合 `.asm` 无行信息时）和异常断点；在反汇编视图里点的断点是地址断点，会话结束自动清除。
- **工作目录**：CLion 给 CMake 目标生成的运行配置默认工作目录是构建目录。第 8 章之后那些读 `..\..\Data\TestImageA.png` 的示例，要在运行配置里把 `Working directory` 改成示例源码目录，否则读文件失败。
- 别用 Release 调汇编：`/O2` 会把 C++ 调用点内联、重排，单步行为和源码对不上。

---

## 4. LLDB 控制台速查（实测）

调试窗口的 `LLDB` 标签页可以直接打命令。以下是本机 LLDB 9.0.0（JetBrains 定制版）实测可用的：

| 目的 | 命令 |
|---|---|
| 看当前帧 | `frame info` / `bt` |
| 看全部寄存器 | `register read --all` |
| 看单个寄存器 | `register read rcx`（`r8`/`r9` 同样写法） |
| 看寄存器低 32 位 | `expr -- (unsigned int)$rcx` |
| 改寄存器 | `register write rcx 0x64` |
| 单步一条指令 | `thread step-inst` |
| 单步跳过一条指令 | `thread step-over` |
| 执行到函数返回 | `finish` |
| 反汇编某函数 | `disassemble -n AddSubI32_a` |
| 反汇编当前帧 | `disassemble --frame` |
| 按符号下断点 | `breakpoint set -n AddSubI32_a` |
| 按文件行下断点 | `breakpoint set --file Ch02_01_fasm.asm --line 13` |
| 列出/删除断点 | `breakpoint list` / `breakpoint delete 1` |
| 看栈内存 | `memory read -c 4 -fx $rsp` |

注意：x86-64 上下文里 **没有 `$eax`/`$ecx` 这类 32 位寄存器名**，`expr -- $ecx` 会报 `use of undeclared identifier`；要么读 64 位的 `$rcx` 再强转成 `unsigned int`，要么 `register read --all` 看整表。

---

## 5. 没有源码行信息时的兜底套路

如果暂时不打算加 `/Zi`，照样能把逻辑调清楚：

1. `Ctrl+Shift+F8` → `+` → **Symbolic Breakpoint**，符号名填 `AddSubI32_a`。这是按 PDB 里的公共符号下断点，不依赖行信息，实测能准确停在函数第一条指令。
2. 命中后单步只走 `F8`，配反汇编视图看指令流。
3. 想看中间值，就用第 4 节的 `expr -- (unsigned int)$rcx` 一类命令，或者把寄存器 `Add to Watches` 常驻面板。
4. 想停在某个具体地址，在反汇编视图行号栏点断点（地址断点），或在 `Go to` 框里输入 `(void *)($pc + 0x8)` 跳转。

局限也很明确：看不到"源码行 → 指令"的对应，也没有行断点可用，只能按指令思考。

---

## 6. 另一条路：WSL / 远程 Linux（NASM + GDB）

如果你更想要"DWARF 行信息 + GDB + 可切 Intel 语法"，可以走 Linux 路线：CLion 的 WSL / Remote Host 工具链，配 GCC + NASM。

- 根 `CMakeLists.txt` 在非 Windows 宿主上会自动切换成 `.s` + `ASM_NASM`，不需要改任何文件。
- NASM 要出 GDB 能读的行信息，编译参数要是 `-g -F dwarf`；如果断点不命中，在 CMake options 里补：

```
-DCMAKE_ASM_NASM_FLAGS=-g -F dwarf
```

- 用这套环境时是 `Ch02_01_fasm.s`（`edi/esi/edx/ecx` 那版），不是 `.asm` 那版，参数寄存器别搞混。
- GDB 下反汇编视图的 `Use Intel Syntax` 开关是可用的。

注意两点：一是这条路线和你"仓库编译只走 GitHub Action"的约定冲突——调试必须本地起 Debug 构建，交互式调试没法在 CI 里做；二是 WSL 上首次配置工具链、CMake、NASM 的成本比第 2 节加一行 `/Zi` 高得多，除非你本来就在 Linux 上开发，否则不建议为了一个 `Ch02_01` 折腾。

---

## 7. 常见坑

| 现象 | 原因与处理 |
|---|---|
| `.asm` 断点是灰色/空心，提示找不到可执行代码 | MASM 缺 `/Zi`，按第 2 节补上并 Clean 重建 |
| `F7` 直接跳过汇编函数 | 同上；或改用 `Alt+Shift+F7` |
| 停在 `AddSubI32_a` 但没有源码，只有反汇编 | 同上（这正是本文开头实测的第一种情况） |
| 断点能停，但寄存器值和预期差很多 | 拿的是 Linux 版参数约定（`edi/esi/edx/ecx`）去核对 Windows 版；Windows 是 `rcx/rdx/r8/r9` |
| 改了 `.asm` 但调试还是老代码 | Ninja 增量没跟上，`Build | Rebuild Project`；确认 CMake 已 Reload |
| 程序启动即 `0xC000001D` | 与本例无关，Chapter13–15 的 AVX-512 示例在不支持的 CPU 上会这样，不是断点问题 |
| 调试时 `..\..\Data\*.png` 打不开 | 运行配置的工作目录不对，改成示例源码目录 |
| 想在反汇编里切 Intel 语法但菜单是灰的 | MSVC 工具链不支持该开关；试 `settings set target.x86-disassembly-flavor intel`，或改用 GDB 路线 |

---

## 8. 和 `Doc\Debugging.md` 的关系

`Debugging.md` 讲的是 Visual Studio 那条路线（书自带 `.vcxproj`），本文是同一套调试信息机制的 CLion 版本：区别只在于调试器从 VS 的调试引擎换成了 CLion 的 LLDB（PDB 由它自己解析），以及 CLion 用 CMake 而不是 `.vcxproj`，所以 MASM 的 `/Zi` 需要自己补。
