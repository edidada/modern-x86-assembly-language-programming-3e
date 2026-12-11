# 本机调试指南（Windows + Visual Studio）

本仓库的示例在 Windows 上用 **MSVC + MASM** 构建，所以本机调试直接用 Visual Studio 即可，
不需要 MinGW、也不需要 WSL。下面按“书自带工程”和“CMake 生成工程”两条路径说明。

---

## 1. 环境准备

| 项 | 要求 |
|---|---|
| 操作系统 | Windows 10/11 x64 |
| Visual Studio | 2022 或 2026，安装“使用 C++ 的桌面开发”工作负载 |
| 必备组件 | MSVC x64 编译器（cl.exe）、MASM（ml64.exe）、Windows 10/11 SDK |
| 平台 | 只能选 **x64**，示例代码是 64 位汇编，Win32 配置不适用 |
| CMake | ≥ 3.22（仅第二条路径需要） |

确认 MASM 是否可用：VS 安装器 → 修改 → 单个组件，勾选“适用于 x64 的 MSVC v143/v144 生成工具”，
其中包含 `ml64.exe`。

> CPU 提示：Chapter13–15 使用 AVX-512。若本机 CPU 不支持，程序会以 `0xC000001D`
> （非法指令）崩溃，这不是代码问题。可用 PowerShell 检查：
>
> ```powershell
> [System.Runtime.Intrinsics.X86.Avx512F]::IsSupported
> ```

---

## 2. 方式一（推荐）：直接用书自带的 VS 工程

每个章节目录都有解决方案，例如 `Chapter08\Chapter08.sln`，工程已经是 Debug/Release + x64 配置齐全。

1. 双击打开 `ChapterNN\ChapterNN.sln`（如 `Chapter08\Chapter08.sln`）。
2. 工具栏把配置切到 **Debug**、平台切到 **x64**。
3. 在“解决方案资源管理器”里右键要调试的项目（如 `Ch08_01`）→ **设为启动项目**。
4. `F9` 在代码行上打断点，`F5` 启动调试。

**工作目录**：VS 对 C++ 工程默认用 `$(ProjectDir)` 作为调试工作目录，正好是示例所在目录，
因此图像示例里的 `..\..\Data\TestImageA.png` 能正常找到，一般不用改。
若曾改过，检查：项目属性 → 调试 → 工作目录，应为 `$(ProjectDir)`。

**调试汇编**：可以直接在 `*_fasm.asm` 的 `proc` 内某条指令上按 `F9` 下断点。
VS 的 MASM 默认开启 `GenerateDebugInformation`（即 `/Zi`），所以能按源码单步；
若断点是空心圆，检查：项目属性 → Microsoft Macro Assembler → General →
Generate Debug Information = `Yes`，并确认当前是 Debug 配置。

从 C++ 进入汇编：在调用 `xxx_avx(...)` 的那一行按 `F11`（逐语句），会进入 `.asm` 源码。

---

## 3. 方式二：用 CMake 生成 Debug 工程

仓库根目录的 `CMakeLists.txt` 会自动发现全部示例并生成工程。

```powershell
# 生成 VS 工程（按本机 VS 版本二选一）
cmake -S . -B build-debug -G "Visual Studio 18 2026" -A x64
# cmake -S . -B build-debug -G "Visual Studio 17 2022" -A x64

# 只构建要调试的示例的 Debug 版
cmake --build build-debug --config Debug --target Ch08_01
```

然后打开 `build-debug\ModX86Asm3e.sln`，设为启动项目，`F5` 调试。
CMake 已把每个目标的调试工作目录设为对应示例源码目录，相对路径可直接使用。

产物位置：`build-debug\bin\Debug\Ch08_01.exe`（书自带工程则是 `Chapter08\x64\Debug\`）。

也可以先用命令行启动程序，再在 VS 里“调试 → 附加到进程”附加到该 exe。

> Debug 配置是 `/Od`、带运行时检查，适合单步；**性能数字一定要看 Release**，
> 基准函数（`*_bm`）在调试器下计时没有意义。

---

## 4. 常用调试手段

| 操作 | 用法 |
|---|---|
| 普通断点 | 行号左侧点击，或光标行 `F9` |
| 条件断点 | 右键断点 → 条件，填 `i == 100`、`n > 0` |
| 数据断点 | 调试 → 新建数据断点，填数组首地址（如 `x.data()`），最多 4 个 |
| 逐过程 / 逐语句 / 跳出 | `F10` / `F11` / `Shift+F11` |
| 重启调试 | `Ctrl+Shift+F5` |
| 寄存器 | 调试 → 窗口 → 寄存器 |
| 反汇编 | 调试 → 窗口 → 反汇编 |
| 内存 | 调试 → 窗口 → 内存 |
| 监视 | 调试 → 窗口 → 监视 → 监视 1 |

代码里需要强制中断时，可直接写 `__debugbreak();`（MSVC 内置，等价于断点）。
需要输出诊断信息可用 `OutputDebugStringA("...\n")`，在 VS 的“输出”窗口查看。

**看 SIMD 数据**：示例里的 `XmmVal` / `YmmVal` / `ZmmVal` 是普通结构体，在监视窗口展开即可，
例如 `a.m_F32[0]`、`b.m_I16[3]`；也可调用 `a.ToStringF32(0)` 看格式化结果。
ZMM 在 VS 寄存器窗口中支持有限，优先展开结构体观察。

**看图像/矩阵**：在 `ImageBuffer`、`MatrixF32` 等对象加载完成后下断点，展开其成员查看尺寸与首元素即可。

---

## 5. 常见问题

| 现象 | 原因与处理 |
|---|---|
| 启动时提示找不到 `xxx.exe` | 配置不一致（Debug 启动却只编了 Release），或没构建该启动项目 |
| 断点是空心圆、不命中 | 符号未加载：确认 Debug 配置；删除 `build-debug` / `x64` 重新生成；`.asm` 断点检查 MASM 调试信息开关 |
| 断点停在反汇编而不是源码 | `.asm` 未生成调试信息，或源码路径变化；按上表检查 MASM 设置 |
| 找不到 `..\..\Data\TestImageA.png` | 工作目录不对，改为示例目录（`$(ProjectDir)`） |
| 变量显示“已优化掉” | Release 优化所致，换 Debug，或看寄存器/反汇编 |
| 程序崩溃，异常码 `0xC000001D` | CPU 不支持 AVX-512，换 Chapter13–15 之外的示例，或在支持 AVX-512 的机器上调试 |
| 结果与书中不一致 | 先确认 Debug/Release、`/arch` 配置与工程一致；浮点舍入差异属正常范围 |
| 找不到 `Ch06_01`~`Ch06_04` 的 Linux 构建 | 这 4 个示例只有 Windows/MASM 工程，本来就不在 Linux 构建中 |

---

## 6. 调试完成后回归验证

```powershell
# 用 CTest 跑一遍，确认改动没有破坏其它示例
ctest --test-dir build-debug -C Debug --output-on-failure -R Ch08
```

单个示例名即 CTest 用例名（如 `Ch08_01`），`-R` 支持正则。
AVX-512 机器上可全量运行；不支持的机器加 `-LE avx512` 跳过第 13–15 章。

---

## 7. 可选：命令行调试与 Linux 版

- **命令行**：安装 Windows SDK 的 Debugging Tools 后可用 `cdb`：
  ```powershell
  cdb -o build-debug\bin\Debug\Ch08_01.exe
  # bp Ch08_01!main ; g ; r ; u ; p
  ```
  或在 VS 中“文件 → 打开 → 项目/解决方案”之外，用 WinDbg 附加。
- **Linux/NASM 版**（`.s` 源文件）：在 WSL2 里 `cmake -S . -B build -DCMAKE_BUILD_TYPE=Debug`，
  然后 `gdb ./bin/Ch08_01`，用 `break Ch08_01_fasm.asm:行号` 下断点。
  这部分不是“本机 MSVC”路径，仅在本机装了 WSL 时使用。

---

## 8. 一页速查

```text
打开：Chapter08\Chapter08.sln → Debug / x64 → 右键 Ch08_01 → 设为启动项目
断点：.cpp 或 *_fasm.asm 行号左侧 F9
运行：F5        逐过程：F10      逐语句：F11      跳出：Shift+F11
看寄存器：调试 → 窗口 → 寄存器        看反汇编：调试 → 窗口 → 反汇编
CMake：cmake -S . -B build-debug -G "Visual Studio 18 2026" -A x64
       cmake --build build-debug --config Debug --target Ch08_01
回归：ctest --test-dir build-debug -C Debug --output-on-failure -R Ch08
```