# Ch02_01：C++ 如何调用汇编函数 `AddSubI32_a`

本文以 `Chapter02\Ch02_01` 为例，说明 C++ 调用的完整链路：声明 → 调用 → 参数传递 → 汇编实现 → 构建链接。这个例子只有 4 个源文件，是理解整条链路最省事的入口，后面所有章节（包括 AVX/AVX-512 示例）都是同一套机制，只是参数类型和寄存器换成了向量寄存器。

## 1. 四个文件的分工

| 文件 | 角色 |
|---|---|
| `Ch02_01.h` | 唯一的跨语言接口声明：`extern "C" int AddSubI32_a(int a, int b, int c, int d);` |
| `Ch02_01.cpp` | `main`，调用 `AddSubI32_a(10, 40, 9, 6)` |
| `Ch02_01_misc.cpp` | `DisplayResults`，纯 C++ 打印，不参与跨语言调用 |
| `Ch02_01_fasm.asm` | Windows 版实现，MASM（`ml64.exe`）汇编 |
| `Ch02_01_fasm.s` | Linux 版实现，NASM 汇编，逻辑完全相同，参数寄存器不同 |

Windows 和 Linux 各留一份汇编源码，是因为两个平台的 64 位调用约定（ABI）规定的参数寄存器不一样。C++ 侧则完全共用同一个头文件和同一份调用代码。

## 2. 关键只有一行声明

`Ch02_01.h` 里的这一行就是 C++ 能调用汇编函数的全部秘密：

```cpp
// Ch02_01_fasm.asm, Ch02_01_fasm.s
extern "C" int AddSubI32_a(int a, int b, int c, int d);
```

编译器看到这行后，把 `AddSubI32_a` 当作一个"外部定义的普通 C 函数"：调用点生成标准 `call` 指令，符号名按 C 规则处理，函数体在哪里、用什么语言写的，编译器完全不关心——那是链接器要解决的。

`extern "C"` 不能省：

| 写法 | 目标文件里的符号名 | 结果 |
|---|---|---|
| `extern "C" int AddSubI32_a(int,int,int,int);` | `AddSubI32_a` | 与汇编里的标号一致，链接成功 |
| `int AddSubI32_a(int,int,int,int);`（无 `extern "C"`） | MSVC：`?AddSubI32_a@@YAHHHHH@Z`<br>GCC：`_Z11AddSubI32_aiiii` | 链接失败：`LNK2019` / `undefined reference` |

因为 C++ 有重载，默认会对函数名做名字修饰（name mangling）；汇编侧手工写死的就是 `AddSubI32_a` 这个裸名字，两边对不上。C 语言没有重载，不修饰，所以用 `extern "C"` 声明即可。汇编侧不需要写任何"我是给 C++ 用的"标记。

## 3. 调用点就是普通函数调用

`Ch02_01.cpp`：

```cpp
#include "Ch02_01.h"

int main()
{
    int a = 10, b = 40, c = 9, d = 6;

    int r1 = (a + b) - (c + d) + 7;     // C++ 自己算，供对照
    int r2 = AddSubI32_a(a, b, c, d);   // 调用汇编实现，值由 EAX 返回

    DisplayResults(a, b, c, d, r1, r2);
    return 0;
}
```

没有任何特殊语法：传参、取返回值都和调用同目录下的 C++ 函数一样。`int` 返回值走 `EAX`——64 位下整数返回值统一放在 `RAX` 这个槽位里，返回 32 位 `int` 时只有低半部有意义，所以汇编里写 `eax`（若声明成 `int64_t`，就必须写 `rax`）。

## 4. 参数落到哪些寄存器

这是唯一需要"跨语言知识"的部分：C++ 编译器按 ABI 把 4 个参数放进 4 个整数寄存器，汇编实现必须从同样的寄存器取值。

| 参数 | Windows x64（MSVC，对应 `_fasm.asm`） | Linux x86-64（System V，对应 `_fasm.s`） |
|---|---|---|
| `a`（第 1 个） | `ECX` | `EDI` |
| `b`（第 2 个） | `EDX` | `ESI` |
| `c`（第 3 个） | `R8D` | `EDX` |
| `d`（第 4 个） | `R9D` | `ECX` |
| 返回值 | `EAX` | `EAX` |
| 第 5、6 个及更多 | 栈（`RSP+0x20` 起） | `R8D`、`R9D`，之后才是栈 |
| 调用者预留空间 | 32 字节 shadow space | 无 |

配套规则（本例都没用到，但写别的函数会遇到）：

- **易失寄存器**（可随意改写）：`RAX/RCX/RDX/R8–R11`。本例的 4 个参数刚好全在易失寄存器里，所以函数体可以"就地"运算。
- **非易失寄存器**（用了必须恢复）：`RBX/RBP/RDI/RSI/R12–R15`，以及 `XMM6–XMM15`（Windows）。Linux 的 `XMM` 全部易失。
- 栈在 `call` 处必须 16 字节对齐（Windows 还是调用者负责 32 字节 shadow space 的分配）。
- `AddSubI32_a` 是叶子函数：不调用别的函数、不用栈、不改非易失寄存器，因此**没有 prologue/epilogue，也没有 `sub rsp,28h`**。这是刻意的最小实现，别被后面章节里带栈帧的函数误导。

## 5. 汇编实现逐行对照

Windows（`Ch02_01_fasm.asm`）：

```asm
        .code
AddSubI32_a proc

        add ecx,edx            ;ecx = a + b
        add r8d,r9d            ;r8d = c + d
        sub ecx,r8d            ;ecx = (a + b) - (c + d)
        add ecx,7              ;ecx = (a + b) - (c + d) + 7

        mov eax,ecx            ;eax = 返回值

        ret
AddSubI32_a endp
        end
```

Linux（`Ch02_01_fasm.s`，NASM 语法，仅寄存器不同）：

```asm
        %include "ModX86Asm3eNASM.inc"
        section .text

        global AddSubI32_a
AddSubI32_a:
        add edi,esi
        add edx,ecx
        sub edi,edx
        add edi,7
        mov eax,edi
        ret
```

两个符号可见性细节：

- MASM：`proc` 默认是 public，所以 C++ 能链接到 `AddSubI32_a`；想显式一点可以加一行 `public AddSubI32_a`。
- NASM：必须写 `global AddSubI32_a`，否则符号是局部符号，链接时同样报 undefined reference。这就是 `.s` 比 `.asm` 多一行 `global` 的原因。

## 6. 把 `.asm` 接进构建

C++ 能编译通过、却链接不到汇编函数，九成是这一步没做对。

**Visual Studio 工程**（`Ch02_01.vcxproj`）需要三件事同时成立：

1. 汇编文件以 MASM 项类型加入项目：

```xml
<ItemGroup>
  <MASM Include="Ch02_01_fasm.asm" />
</ItemGroup>
```

手工新增汇编文件时，右键项目 → 添加 → 现有项后，务必把"项类型"改为 **Microsoft Macro Assembler**，否则它不会被汇编，只被当成无关文件。

2. 导入 MASM 的构建规则：

```xml
<Import Project="$(VCTargetsPath)\BuildCustomizations\masm.props" />
...
<Import Project="$(VCTargetsPath)\BuildCustomizations\masm.targets" />
```

3. 平台必须是 **x64**。工程里虽然保留了 Win32 配置，但源码是 64 位汇编（`rcx/r8/r9`），Win32 下寄存器名都不合法，不能用。

**Linux makefile**：`.cpp` 用 `g++ -c`，`.s` 用 `nasm -f elf64`，最后 `g++` 统一链接：

```makefile
ASMOPT = -f elf64
$(OBJDIR)/%.o: %.s
	nasm -I$(INCDIR1) -I$(INCDIR2) $(ASMOPT) -g -o $@ $<
```

**仓库根 CMake**：`CMakeLists.txt` 会扫描每个 `Chapter*/Ch*/*.vcxproj`（Linux 扫 `makefile`），再 glob 同目录下所有 `*.cpp` 和 `*.asm`/`*.s` 组成一个可执行文件。所以给示例新增汇编文件不需要改 CMake，只要文件放进该示例目录即可。

## 7. 验证

按本仓库约定，编译只在 GitHub Action 上做（`.github/workflows/win-cmake.yml`：MSVC + MASM，x64，Release）：

```
Actions → Windows CMake build and test → Run workflow
```

提交后看日志里 `Build` 与 `ctest` 两步即可。本地想单独跑一次（需 VS 2022/2026 + "使用 C++ 的桌面开发"工作负载）：

```powershell
cmake -S . -B build -G "Visual Studio 17 2022" -A x64
cmake --build build --config Release --target Ch02_01
ctest --test-dir build -C Release -R Ch02_01 --output-on-failure
```

程序是控制台示例，直接运行 `build\bin\Release\Ch02_01.exe` 可以看到：

```
----- Results for Ch02_01 -----
a =  10
b =  40
c =  9
d =  6
r1 = 42
r2 = 42
```

`r1`（C++ 算）和 `r2`（汇编算）都是 `(10+40)-(9+6)+7 = 42`，相等即说明参数和返回值都通了。

三条更硬的核对手段：

- **看符号**：`dumpbin /symbols Ch02_01_fasm.obj` 里应出现未修饰的 `AddSubI32_a`；目标是 C++ 一侧的 `Ch02_01.obj` 里出现 `UNDEF AddSubI32_a`（未定义的外部符号），这正是链接器要去汇编 obj 里找的东西。
- **看调用点**：工程打开了 `AssemblerOutput=All`，`x64\Debug\Ch02_01.asm` 是 C++ 的汇编清单，搜 `call AddSubI32_a` 能看到传参（`mov ecx,...` / `mov edx,...` / `mov r8d,...` / `mov r9d,...`）和返回值从 `eax` 取出的过程。
- **看汇编清单**：`AssembledCodeListingFile` 会输出 `x64\Debug\Ch02_01_fasm.lst`，可对照每条指令的机器码。

调试时在 `int r2 = AddSubI32_a(...)` 那行按 `F11` 可单步进入 `.asm` 源码（详见 `Doc\Debugging.md`）。

## 8. 常见错误对照

| 现象 | 原因 |
|---|---|
| `LNK2019: 无法解析的外部符号 AddSubI32_a`（MSVC） | 头文件漏了 `extern "C"`；或 `.asm` 没以 MASM 项类型加入工程；或汇编符号拼写与声明不一致 |
| `undefined reference to 'AddSubI32_a'`（GCC） | 同上；或 NASM 源缺少 `global AddSubI32_a` |
| `LNK2019` 里符号带 `?AddSubI32_a@@YAH...` | 典型的 `extern "C"` 缺失，C++ 名字修饰生效 |
| 生成 Win32 平台时报大量语法错误 | 64 位汇编放进了 32 位配置，改用 x64 |
| 链接通过但 `r2` 是随机值 | 汇编里读了错的参数寄存器（如把 Linux 版的 `edi` 用在 Win 版），或者返回值没写进 `eax` |
| 程序启动即 `0xC000001D` 非法指令 | 与本例无关，是 AVX/AVX-512 示例在旧 CPU 上运行的表现；Ch02_01 不含向量指令 |

## 9. 照此再加一个汇编函数的最小步骤

1. 在 `Ch02_01.h` 加声明：`extern "C" int MyFunc(int a, int b);`
2. 在 `_fasm.asm` 里加 `MyFunc proc` … `ret` … `MyFunc endp`，参数从 `ecx`、`edx` 取，结果写 `eax`（Linux 版从 `edi`、`esi` 取，并加 `global MyFunc`）。
3. Windows 工程里把新的 `.asm`（若新建了文件）以 MASM 项类型加入；CMake 不需要动。
4. 在 `main` 里像普通函数一样调用。
5. 用 `r1`/`r2` 对照的写法验证结果。
