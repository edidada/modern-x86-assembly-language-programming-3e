# `rip` 是干什么的

CLion 寄存器面板里 `rip` 永远在列表里，而且它是唯一一个"你改了程序就换条路走"的寄存器。这份文档说明它是什么、值从哪来、为什么长得那么怪。

实测环境：WSL2 Ubuntu + gcc 13 + nasm，`cmake-build-debug-wsl/bin/Ch02_01`（System V 调用约定版），断点停在 `Ch02_01_fasm.s:17`。

---

## 1. 定义：下一条要执行的指令地址

`rip`（instruction pointer，指令指针）里存的是 **CPU 将要执行的下一条指令的地址**，不是"当前正在执行的那条"。

取指流程是：CPU 按 `rip` 去内存取指令 → `rip` 增加这条指令的长度 → 执行刚取到的指令。所以断点停下时看到 `rip` 指向某行，就是"这一行还没执行"。

```text
Breakpoint 1, AddSubI32_a () at Ch02_01_fasm.s:17
17	        add edi,esi                         ;edi = a + b
(gdb) p/x $rip
$1 = 0x555555555490
(gdb) x/i $rip
=> 0x555555555490 <AddSubI32_a>:	add    edi,esi
```

`x/i $rip` 打印出来正是即将执行的那条 `add edi,esi`。注意 `:` 后面是这份源码里第一条真正的运算指令，`proc` 行本身不产生机器码。

---

## 2. 谁在改它

| 来源 | 行为 |
| --- | --- |
| 普通指令 | 顺序执行时 `rip += 指令长度`（x86 指令变长，1–15 字节） |
| `call` | 压入返回地址（`rip` 已指向下一条），`rip` 跳到目标 |
| `ret` | 弹出返回地址写回 `rip` |
| `jmp` / `jcc` / `loop` | 直接改 `rip`，条件跳转根据 `eflags` 决定改不改 |
| 中断 / 异常 / 信号 | 硬件或内核把 `rip` 换成处理函数入口 |
| 调试器 | `set $rip = addr`、`jump *addr`，或在 CLion 里拖黄箭头（Set Execution Point） |

这也解释了调试里最常见的一句话：**"汇编里没有函数调用这回事，只有 `call` 改了 `rip`"**。

---

## 3. 为什么是 `0x5555...` 这种大数

因为可执行文件是 PIE，装载时随机化基址（ASLR）：

```text
$ readelf -h Ch02_01 | grep Type
  Type:  DYN (Position-Independent Executable file)
```

文件里的链接地址（`objdump` 看到的值）是 0 起始的：

```text
0000000000001490 <AddSubI32_a>:      ← 文件内偏移
```

运行时被加载到 `0x555555554000`，两者相加正好是断点处看到的 `rip`：

```text
0x555555554000 + 0x1490 = 0x555555555490
```

每次运行基址都会变（ASLR），所以文档里记的 `0x5555...` 只是那一次的地址，别拿它下硬编码断点。对应到 Windows + MSVC 是另一个习惯的区间（`0x7FF7...` 起），本质相同：PIE/ASLR 之后的基址 + 链接地址。

想要固定地址方便对比，可以关掉随机化：

```bash
setarch -R ./Ch02_01        # Linux 下手动关 ASLR
```

---

## 4. `rip` 是"可写的"，但不是普通变量

`rip` 不是内存里的变量，没有地址可取，`&$rip` 是非法操作。改它的含义是**跳转**：

```text
(gdb) jump *AddSubI32_a     # 跳到函数开头（不压返回地址）
(gdb) set $rip = 0x5555555554a0
```

CLion 里等价的操作用鼠标完成：在反汇编/源码行上右键 → **Jump to Cursor**（或左侧边栏拖那条黄色箭头），程序下次继续跑就从新位置开始。这在"想看前面执行过的分支"时比反复重启快得多，但改了 `rsp` / `rbp` 之外的寄存器状态不会自动回滚，容易把栈搞坏，改完要留意调用栈是否还对得上。

---

## 5. 第二个身份：rip 相对寻址的基准

x86-64 取消了绝对寻址的常见写法，位置无关代码统一用 `[rip + disp32]` 访问全局数据。所以 `rip` 不只是"计数器"，还是寻址的锚点：

```text
$ objdump -d -M intel Ch02_01 | sed -n '/<_Z14DisplayResultsiiiiii>:/,+6p'
00000000000011c0 <_Z14DisplayResultsiiiiii>:
    11c0:	endbr64
    11c4:	push   r15
    11c6:	mov    r15d,edi
    11c9:	push   r14
    11cb:	mov    r14d,esi
    11ce:	lea    rsi,[rip+0xe33]        # 2008 <_IO_stdin_used+0x8>
```

`lea rsi,[rip+0xe33]` 取的是字符串 `"----- Results for Ch02_01 -----"` 的地址（`readelf -x .rodata` 在 `0x2008` 处正是这串字符）：`0x11d5`（下一条指令的地址）`+ 0xe33 = 0x2008`，`objdump` 把结果注释在 `#` 后面。所以反汇编里那些 `[rip+xxx]` 的数字本身没有意义，必须配合指令长度算。

---

## 6. 和 `eflags` 一起看控制流

寄存器面板里 `rip` 和 `eflags` 往往挨着，因为分支的决策靠这一对：`eflags` 存比较结果（`ZF`/`CF`/`SF`/`OF`），`jcc` 读它决定改不改 `rip`。调 `Ch02_01` 里 `sub ecx,edx` 之后的 `jcc` 时，先看 `eflags` 的 ZF，再看 `rip` 跳没跳，两条信息合起来才是完整的分支状态。

---

## 7. 各时代的名字

| 位宽 | 名字 | 说明 |
| --- | --- | --- |
| 16 位（8086） | `ip` | 16 位，配合 `cs:ip` 段寻址 |
| 32 位（386+） | `eip` | 扩展成 32 位，平坦地址空间 |
| 64 位（x86-64） | `rip` | 64 位，同时成为 rip 相对寻址的基准 |

GDB/LLDB 里统一用 `$pc` 这个别名指代它（ARM 架构下 `pc` 才是真名），细节见 `Ch02_01-Register-Segments-And-PC.md`。

---

## 8. 常用命令速查

| 目的 | GDB | LLDB |
| --- | --- | --- |
| 看值 | `p/x $rip` | `register read rip` |
| 看当前指令 | `x/i $rip` | `disassemble --frame`（配合 `frame info`） |
| 看前后几条 | `x/5i $rip-10` | `disassemble -n <函数>` |
| 跳到别处 | `jump *0x5555555554a0` | `register write rip 0x555555555490` |
| 看调用栈返回地址 | `bt`（每帧末尾即保存的 rip） | `bt` |

在 CLion 的 GDB/LLDB 控制台里这些命令都能直接敲，图形界面对应的就是 Frames 面板和 Jump to Cursor。
