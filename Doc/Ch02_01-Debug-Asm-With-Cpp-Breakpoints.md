# 断点打在 C++ 上，怎么调进 `Ch02_01_fasm.asm`

场景很常见：`Ch02_01.cpp` 里 `main` 是入口，断点自然先打在 C++ 上，但真正要看的是 `AddSubI32_a` 里 `rcx/rdx/r8/r9` 怎么变。这份文档就是这条路径的完整走法，环境为 CLion + MSVC/MASM，命令与显示均在本机实测。

`Doc\CLion-Debugging-Asm.md` 讲的是环境配置和调试器命令总览，这里只讲"从 C++ 断点起步"这一条主线。

---

## 0. 先确认前提：汇编带调试信息

`.asm` 能不能按源码单步，只取决于两个东西：

1. MASM 有没有 `/Zi`。仓库根 `CMakeLists.txt` 已经加了 Debug 专用开关，你的 `cmake-build-debug` 也已重新生成过，`FLAGS` 末尾就是 `/Zi`。自查：
   ```powershell
   Select-String -Path cmake-build-debug\build.ninja -Pattern "Ch02_01_fasm.asm.obj" -Context 0,3
   ```
   输出里应看到 `FLAGS = /I... /Zi`。
2. CMake 有没有重新加载。改了 `CMakeLists.txt` 后没 Reload 的话，走的还是旧参数，`.asm` 断点会是灰的。

---

## 1. 主线：只用 C++ 断点，`F7` 走进汇编

1. 在 `Ch02_01.cpp` 第 15 行 `int r2 = AddSubI32_a(a, b, c, d);` 的行号栏点一个断点。
2. `Shift+F9` 启动 `Ch02_01`，程序停在 C++ 这一行。此时变量面板能看到 `a=10 / b=40 / c=9 / d=6`。
3. 按 **`F7`（Step Into）**。因为 `AddSubI32_a` 有可用的源码行信息，CLion 不会停在反汇编，而是直接跳到 `Ch02_01_fasm.asm`，当前行高亮在 `AddSubI32_a proc`。
4. 左侧 Frames 面板变成两帧：
   ```
   AddSubI32_a() at Ch02_01_fasm.asm:10
   main() at Ch02_01.cpp:15
   ```
   停在 `:10` 而不是第 13 行的 `add ecx,edx` 是正常的：函数第一条指令的行号归属给了 `proc` 那一行。
5. 之后就是纯汇编调试（下一节）。
6. 看完按 **`Shift+F8`（Step Out）**，直接回到 `Ch02_01.cpp:15`，变量面板里 `r2` 已有值（42）。

这条主线的要点只有一个：**C++ 断点负责"停在调用前"，`F7` 负责"进函数"**。汇编本身不需要预先有断点。

---

## 2. 进到汇编之后怎么走、怎么看

| 操作 | 快捷键 | 说明 |
|---|---|---|
| 单步一条指令 | `F8` | 汇编里一行就是一条指令，`:10 → :14 → :15 ...` 逐条推进 |
| 进入 `call` 的目标 | `F7` | `AddSubI32_a` 里没有 `call`，用不上；向量示例里才有 |
| 跳出当前函数 | `Shift+F8` | 等价于 LLDB 的 `finish` |
| 回 C++ 帧看变量 | 点 Frames 里的 `main()` | 汇编帧里没有 C++ 作用域，变量面板是空的 |

寄存器核对（`Variables` 面板里的 `Registers` 节点）：

```
rcx = 0xa  (a=10)     rdx = 0x28 (b=40)
r8  = 0x9  (c=9)      r9  = 0x6  (d=6)
```

走完第 13 行 `add ecx,edx` 后 `rcx = 0x32`（50）；走完第 16 行 `add ecx,7` 后 `rcx = 0x2a`（42），随后 `mov eax,ecx` 把它搬进返回值槽 `rax` 的低 32 位。选中寄存器按 `F2` 能直接改值，用来验证数据流很直观。

### 寄存器列表一长串，哪些才有意义

面板默认把调试器给的整套寄存器倒出来：16 个通用寄存器（`rax/rbx/rcx/rdx/rsi/rdi/rbp/rsp/r8–r15`）、`rip`、`eflags`、16 个 `xmm`。这段代码只用得上 `rcx/rdx/r8/r9`（参数）、`rip`、`eflags`、`rsp`，其余都是噪声。

停在 `Ch02_01_fasm.asm:14`（刚执行完 `add ecx,edx`）时的实测值与来历：

| 寄存器 | 值 | 为什么是这个值 |
|---|---|---|
| `rcx` | `0x32` (50) | `add ecx,edx` 刚算完 = a+b |
| `rdx` | `0x28` (40) | 参数 b，本函数不再改 |
| `r8` | `0x9` (9) | 参数 c，第 14 行还没执行 |
| `r9` | `0x6` (6) | 参数 d，同上 |
| `rax` | `0x2a` (42) | 不是本函数写的，是 `main` 里算 `r1` 留下的残值（`mov eax,ecx` 还没到） |
| `rsp` | 栈地址 | 当前栈顶，指向返回地址一带；`push`/`call` 会让它减 8 |
| `r11` | `rsp+8` | 易失寄存器残值，恰好是压入返回地址前的位置 |
| `r10` | `1` | 易失寄存器，CRT 启动代码的残留 |
| `rbp` | `0` | MSVC x64 不再用 RBP 当帧指针（改用 RSP + `.pdata` 展开信息） |
| `r12–r15` | `0` | 非易失寄存器，本函数没用；Windows 线程启动时被清零 |
| `rip` | `...faf925c2` | 当前指令地址，落在 `AddSubI32_a+2` |
| `eflags` | `0x212` | bit1 恒为 1；bit4 = AF 置位（`0x0A + 0x28` 在 bit3 有进位）；bit9 = IF（可屏蔽中断开启）；ZF/CF/OF/SF 均为 0 |
| `xmm0–xmm15` | `0` | 纯整数代码，没有任何向量指令写过它们 |

关于"0 是不是默认值"：**不是**。x86 不保证寄存器初值，这里出现 0 有两个来源——Windows 线程启动时加载器把大部分寄存器清零（ABI 约定），以及这条执行路径从来没写过它。所以 0 的含义是"没被用过"，不是硬件默认；`rax = 42`、`r10 = 1` 这些残值恰好证明寄存器是"谁最后写就是谁的值"。

减噪办法：右键 `Variables` 面板 → `Registers` → 选择寄存器集，只留通用寄存器；或直接在面板顶部输入 `rcx` 过滤；把关心的几个 `Add to Watches` 常驻。用 AVX-512 的章节（Chapter13–15）才会多出 `ymm`/`zmm` 集。

### 为什么显示的是 rax，而不是 ax / eax

`ax`、`eax` 和 `rax` 是**同一个寄存器的不同宽度切片**，不是三组寄存器。x86-64 的物理寄存器是 64 位，`eax` 是它的低 32 位，`ax` 是最低 16 位，`al`/`ah` 是低 8 / 次低 8 位；调试器按当前模式的架构寄存器名列出，所以只有 64 位名字。

| 宽度 | 名字 | 例子 | 在本例 `:14` 的值 |
|---|---|---|---|
| 64 位 | `rax` / `rcx` / `rdx` / `r8` … | `mov rax,rcx` | `rax = 0x2a` |
| 32 位 | `eax` / `ecx` / `edx` / `r8d` … | `add ecx,edx` | `ecx = 0x32` |
| 16 位 | `ax` / `cx` / `dx` / `r8w` … | `mov ax,cx` | `ax = 0x002a` |
| 8 位 | `al`/`ah` / `r8b` … | `mov al,cl` | `al = 0x2a` |

历史原因：8086 只有 16 位 `AX/BX/CX/DX/SI/DI/BP/SP`；80386 扩到 32 位时加 `E` 前缀（extended）；AMD64 扩到 64 位时改用 `R` 前缀，并把 `eip/eflags` 改成 `rip/rflags`，另加 `r8–r15`。

写 32 位寄存器会把高 32 位清零（Intel 规则），写 16/8 位则**保留**高位，所以 `rax` 显示的是干净的 `0x2a`；反过来 `mov ax,1` 会让 `rax` 高位留下旧值。

调试器里想看低 16 位，不能直接写 `ax`。这个 LLDB 的 x86-64 上下文只有 64 位寄存器名，`register read ax` / `eax` 会报 `Invalid register name`，要用切片：

```
expr -- (unsigned short)$rax      # 相当于 ax
expr -- (unsigned char)$rax       # 相当于 al
expr -- (unsigned int)$rcx        # 相当于 ecx
```

两个必须知道的限制：

- **汇编帧里看不到 C++ 局部变量**。在 `AddSubI32_a()` 帧执行 `frame variable` 返回空，要看 `a/b/c/d` 得切到 `main()` 帧（实测：切过去后 `a = 10`、`b = 40` 正常显示）。所以常规做法是"汇编帧看寄存器，C++ 帧看变量"。
- **反汇编视图是 AT&T 语法**。MSVC 工具链下 `Use Intel Syntax` 开关是禁用的，显示成 `addl %edx, %ecx`；想换 Intel 语法只能试控制台 `settings set target.x86-disassembly-flavor intel`。

---

## 3. 想在 `.asm` 上常驻断点（反复调试用）

每次都从 C++ 按 `F7` 进来比较累，可以直接在汇编上停。四种断点，按可用性排序：

**a) 行断点**（`.asm` 行号栏点击，`F8` 之后就一直有效）

前提是 `/Zi` 生效。实测把断点放在第 13 行 `add ecx,edx`，实际解析到函数首条指令（显示 `:10`），再 `F8` 就走到 `:14`。注释行、`proc`/`endp` 这类伪指令行上打的点会被解析到最近的可执行位置，不要指望它精确停在你点的那一行。

**b) 符号断点**（`Ctrl+Shift+F8` → `+` → Symbolic Breakpoints → 名字填 `AddSubI32_a`）

不依赖行信息，只要 PDB 里有这个公共符号就能命中，是最稳的一种。实测停在 `Ch02_01.exe`AddSubI32_a() at Ch02_01_fasm.asm:10`。`AddSubI32_a` 这个名字全仓库只有 `Ch02_01` 用（`.asm`、`.s`、`.cpp`、`.h` 四处），所以不用担心误停到别的示例；即使重名，每个示例也是独立 exe，符号不会串。

**c) 条件断点**（在行断点/符号断点上右键 → Condition）

条件由 LLDB 求值，寄存器要写成 `$r8` 这种形式并且强转类型才安全：

```
(unsigned int)$r8 == 9
```

实测可用：命中后 `r8 = 9` 才停。这在循环里调向量代码时特别省事，不用反复 `continue`。

**d) 地址断点**（反汇编视图行号栏）

会话结束自动删除，因为下次加载地址会变。适合"停到某条具体指令"但手里没有源码行的场合。

另外，`Shift` + 点击行号栏可以下**不中断的日志断点**，用来观察"进函数了没有"而不打乱执行流。

---

## 4. 进不去、停不住时的排查顺序

| 现象 | 原因与处理 |
|---|---|
| `.asm` 里的断点是灰色/空心 | `/Zi` 没生效：查 `build.ninja` 的 FLAGS，`Tools | CMake | Reset Cache and Reload Project` 后 Rebuild |
| `F7` 直接跳过汇编函数 | 同上（无源码信息时 `F7` 等同 `F8`）；应急用 `Alt+Shift+F7` 强制进入反汇编 |
| 停住了，但只有反汇编没有源码 | 行信息缺失，但符号在。改用符号断点，或先修 `/Zi` |
| 停在 `main` 帧，Frames 里没有 `AddSubI32_a` | 还没执行到调用行；或断点被放在调用之后的行 |
| 汇编帧里变量面板为空 | 正常现象，切 `main()` 帧看 C++ 变量 |
| 改了 `.asm` 后调试的还是老指令 | Ninja 增量没跟上：`Build | Rebuild Project`，并确认 CMake 已 Reload |
| 想停的行点了没反应 | 该行是注释或伪指令，换个可执行指令行 |

---

## 5. 完整走一遍（照抄即可）

1. `Ch02_01.cpp:15` 下断点 → `Shift+F9` → 停在 `main`，`a=10 b=40 c=9 d=6`。
2. `F7` → 跳到 `Ch02_01_fasm.asm:10`，Frames 两帧。
3. `Variables → Registers`：`rcx=0xa rdx=0x28 r8=0x9 r9=0x6`。
4. `F8` 四次，每次停下的位置和刚执行完的指令、关键寄存器对应如下（实测值）：

   | 停在 | 刚执行完 | 关键寄存器 |
   |---|---|---|
   | `:14` | `add ecx,edx` | `rcx = 50`（0x32）= a+b |
   | `:15` | `add r8d,r9d` | `r8 = 15`（0xf）= c+d |
   | `:16` | `sub ecx,r8d` | `rcx = 35`（0x23）= (a+b)-(c+d) |
   | `:18` | `add ecx,7` | `rcx = 42`（0x2a），下一条 `mov eax,ecx` |

5. `Shift+F8` 回到 `Ch02_01.cpp:15`，`r2 = 42`。
6. 想让程序跑完，`F9`（Resume），控制台输出 `r1 = 42 / r2 = 42`。

---

相关文档：`Doc\Ch02_01-Asm-Source-Selection.md`（`.asm` 与 `.s` 的平台选择）、`Doc\Ch02_01-Cpp-Calls-Asm.md`（调用约定与链接细节）、`Doc\CLion-Debugging-Asm.md`（工具链配置、LLDB 命令表、WSL/NASM 路线）。
