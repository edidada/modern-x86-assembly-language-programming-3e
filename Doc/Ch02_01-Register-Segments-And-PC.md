# 为什么看不到 `cs` / `ds` / `pc`

CLion 的寄存器面板只列 `rax..r15`、`rip`、`rsp`、`rbp`、`eflags`、`xmm`，找不到 `cs`、`ds`，也找不到 `pc`。这两件事原因是完全不同的：`pc` 是别名问题，`cs/ds` 是 64 位模式下段寄存器已经退化的问题。

实测环境：WSL2 Ubuntu + gdb 15.1，`cmake-build-debug-wsl/bin/Ch02_01`（System V 版），断点停在 `Ch02_01_fasm.s:17`。

---

## 1. `pc` 不是寄存器，是 `rip` 的别名

不同架构对"下一条指令地址"的称呼不同：x86 叫 `rip`（早先是 `ip` / `eip`），ARM 叫 `pc`，AArch64 也叫 `pc`。GDB 统一用一个伪寄存器 `$pc` 指代它，所以面板里只显示硬件真实存在的 `rip`，不会单独出现 `pc` 这一行。

实测三者完全等价：

```text
(gdb) p $pc
$1 = (void (*)()) 0x555555555490 <AddSubI32_a>
(gdb) p/x $rip
$2 = 0x555555555490
(gdb) info registers pc
pc             0x555555555490      0x555555555490 <AddSubI32_a>
```

`$pc` / `$rip` / `pc` 是一个东西的三种写法。`pc` 复查 `rip` 的含义见 `Ch02_01-Register-RIP.md`。

---

## 2. 段寄存器为什么在 64 位下"看不见"

x86-64 长模式把分段彻底拉平：所有段的基址为 0、上限为整个地址空间，线性地址 = 偏移量。段寄存器不参与地址计算，调试器于是把它们归到"系统寄存器 / 其他寄存器集"，默认不塞进通用寄存器列表。

关键点是：**段寄存器只有 16 位选择子（selector），没有基址**。真正的基址存在 MSR 里（`IA32_FS_BASE` / `IA32_GS_BASE`），gdb 单独显示成 `fs_base` / `gs_base`。这解释了为什么 `fs` 选择子是 0、却仍能正常寻址 TLS：

```text
cs             0x33                51
ss             0x2b                43
ds             0x0                 0
es             0x0                 0
fs             0x0                 0
gs             0x0                 0
fs_base        0x7ffff7e90740      140737352632128
gs_base        0x0                 0
k0             0x2010000           33619968
k2             0x1f                31
```

选择子解码：`0x33 = 0b0011_0011 → 索引 6, TI=0, RPL=3`，即 Linux 的 `__USER_CS`（用户态 64 位代码段）；`0x2b → 索引 5, RPL=3`，即 `__USER_DS`。这两个值在所有 64 位 Linux 进程里都一样，不含任何"你这程序在干什么"的信息，这也是它没资格占面板位置的原因。

| 名称 | 实测值 | 64 位 Linux 下的用途 |
| --- | --- | --- |
| `cs` | `0x33` | 只承载 DPL（特权级）与 L 位（长模式标志），不参与寻址 |
| `ss` | `0x2b` | 同上，栈也不再靠它定位 |
| `ds` / `es` | `0` | 完全不参与寻址，硬件直接忽略 |
| `fs` + `fs_base` | 选择子 `0`，基址 `0x7ffff7e90740` | 线程本地存储（TLS）。GCC 的栈保护金丝雀 `mov %fs:0x28, %rax` 就走这里 |
| `gs` + `gs_base` | 选择子 `0`，基址 `0` | Linux 下通常不用；Windows x64 用 `gs` 指向 TEB |
| `k0`–`k7` | `k0=0x2010000`、`k2=0x1f` | AVX-512 掩码寄存器，gdb 15 也会列，同样不是"通用寄存器" |

要记住的实用结论：**想看段基址别看 `ds`，看 `fs_base` / `gs_base`**。段表本身（GDT/LDT）普通用户态断点下读不到，需要内核调试或 `monitor` 通道。

---

## 3. 在 CLion 里怎么看

| 方式 | 操作 | 结果 |
| --- | --- | --- |
| GDB 控制台全量 | `info registers` | `cs/ss/ds/es/fs/gs`、`k0-k7`、`fs_base/gs_base` 全出现 |
| GDB 控制台指定 | `info registers cs ds` / `p/x $cs` | `$5 = 0x33` |
| 变量面板 | `Registers` 区域右键 → 选择寄存器集，勾上系统寄存器组 | 常驻显示段寄存器与掩码寄存器 |

CLion 的 Debug 工具窗（`Debug-WSL | \usr\bin\gdb` 这套 profile）底部有 GDB 页签，命令直接敲；GDB 与 LLDB 暴露的寄存器集不同，LLDB 侧对应 `register read --all`，段寄存器一般也在里面，但 CLion 的面板对两套调试器的分组不一致，看不到时优先用控制台命令。

---

## 4. 为什么 `orig_rax` 也在里面

同一份面板里还有 `orig_rax`，那是 Linux 系统调用约定里的原始 `rax`（进入内核时保存的系统调用号），只在系统调用栈帧上才有意义。普通断点下它就是 `-1` 之类的残值，跟 `cs/ds` 一样属于"调试器把架构里所有寄存器都列出来"的产物，不必解读。

---

## 5. 一句话总结

`pc` 在 x86-64 上叫 `rip`，面板只显示真名；`cs/ds/es/ss` 在长模式下已退化成几乎无意义的 16 位选择子，被归入系统寄存器集；真正还有用的段基址是 `fs_base`（Linux TLS）与 `gs_base`（Windows TEB），gdb 单独列出。
