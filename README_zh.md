# clangd-kernel-helper

[![License: GPL v2](https://img.shields.io/badge/License-GPL%20v2-blue.svg)](https://www.gnu.org/licenses/old-licenses/gpl-2.0.en.html)
[![Python 3.6+](https://img.shields.io/badge/python-3.6+-blue.svg)](https://www.python.org/downloads/)
[![PRs Welcome](https://img.shields.io/badge/PRs-welcome-brightgreen.svg)](docs/CONTRIBUTING.md)

[English](README.md) | [中文](README_zh.md)

一个为 Linux 内核驱动开发自动生成 `compile_commands.json` 的工具，让 clangd 提供完整的代码智能支持。

## ✨ 功能特性

- 🔍 **自动提取 CONFIG_* 宏定义**：从 `autoconf.h` 提取所有内核配置宏（947+ 个）
- 📁 **智能扫描源文件**：自动扫描内核已编译的所有 `.c` 文件
- 🔄 **自动生成编译命令**：如果内核没有 `compile_commands.json`，从 `.cmd` 文件自动生成
- 🛠️ **修复路径问题**：确保 clangd 能正确解析相对/绝对路径
- 🔗 **合并驱动和内核**：支持同时为驱动代码和内核源码生成编译数据库

## 🎯 代码智能功能

使用本工具生成 `compile_commands.json` 后，clangd 可以为你提供：

- ✅ **代码补全**：自动提示函数、结构体成员等
- 🚀 **跳转到定义**（F12）：快速跳转到函数/变量定义
- 🔎 **查找引用**：查看符号在哪些地方被使用
- 📖 **悬停显示文档**：鼠标悬停显示函数原型和注释
- ⚠️ **语法检查**：实时诊断代码错误

## 📦 安装步骤

### 1. 安装 clangd 扩展

在 VSCode 或 Cursor 中：

1. 按 `Ctrl+Shift+X` 打开扩展市场
2. 搜索 "clangd"
3. 安装由 LLVM 提供的 "clangd" 扩展
4. 重启编辑器

**注意**：如果已安装 Microsoft C/C++ 扩展，建议禁用它以避免冲突。

### 2. 安装 clangd 服务端

#### Ubuntu/Debian
```bash
sudo apt update
sudo apt install clangd
# 或安装特定版本（推荐 clangd-15 或更高）
sudo apt install clangd-15
sudo update-alternatives --install /usr/bin/clangd clangd /usr/bin/clangd-15 100
```

#### Fedora/RHEL
```bash
sudo dnf install clang-tools-extra
```

#### Arch Linux
```bash
sudo pacman -S clang
```

#### macOS (Homebrew)
```bash
brew install llvm
# 添加到 PATH
export PATH="/usr/local/opt/llvm/bin:$PATH"
```

验证安装：
```bash
clangd --version
```

### 3. 配置 clangd

在项目根目录创建 `.clangd` 文件：

```yaml
CompileFlags:
  Add:
    # 忽略一些 GCC 特有的警告和编译选项（clang 不支持）
    - "-Wno-unknown-warning-option"
    - "-Wno-unused-command-line-argument"
  Remove:
    # 移除 clang 不支持的 GCC 特有选项
    - "-mno-thumb-interwork"
    - "-fno-allow-store-data-races"
    - "-fconserve-stack"
    - "-mno-sched-prolog"
    - "-mapcs"
    - "-mabi=*"

Diagnostics:
  # 抑制一些不重要的警告
  Suppress:
    - "pp_including_mainfile_in_preamble"
    - "-Wunused-variable"

InlayHints:
  # 启用内联提示（显示参数名、类型等）
  Enabled: true
  ParameterNames: true
  DeducedTypes: true

Hover:
  ShowAKA: true  # 显示 typedef 的实际类型
```

### 4. VSCode/Cursor 配置（可选）

按 `Ctrl+Shift+P`，输入 "Preferences: Open Settings (JSON)"，添加：

```json
{
  // clangd 配置
  "clangd.path": "/usr/bin/clangd",
  "clangd.arguments": [
    "--background-index",
    "--clang-tidy",
    "--completion-style=detailed",
    "--header-insertion=iwyu",
    "-j=4",
    "--pch-storage=memory"
  ],
  "clangd.fallbackFlags": [
    "-std=gnu11"
  ],

  // 禁用 Microsoft C/C++ 扩展的 IntelliSense（避免冲突）
  "C_Cpp.intelliSenseEngine": "disabled",

  // 文件关联
  "files.associations": {
    "*.h": "c",
    "Kconfig*": "kconfig",
    "Makefile*": "makefile"
  }
}
```

## 🚀 使用方法

### 前提条件

⚠️ **内核必须先编译过**才能生成 `compile_commands.json`（需要 `.cmd` 文件和 `autoconf.h`）

#### ARM 架构内核编译示例
```bash
cd /path/to/kernel

# 设置交叉编译环境
export ARCH=arm
export CROSS_COMPILE=arm-none-linux-gnueabi-

# 生成默认配置
make defconfig
# 或使用厂商提供的配置：make xxx_defconfig
# 或手动配置：make menuconfig

# 编译内核（会生成 .cmd 文件和 autoconf.h）
make -j$(nproc)
```

#### ARM64 架构
```bash
export ARCH=arm64
export CROSS_COMPILE=aarch64-linux-gnu-
make defconfig && make -j$(nproc)
```

#### x86_64 本机
```bash
make defconfig && make -j$(nproc)
```

### 基本使用

```bash
# 仅为驱动源码生成（最快，推荐日常使用）
./clangd-kernel-helper

# 包含内核源码（支持 F12 跳转到内核函数定义）
./clangd-kernel-helper --with-kernel

# 强制重新生成内核的 compile_commands.json
./clangd-kernel-helper --with-kernel --regenerate-kernel

# 使用其他内核目录
./clangd-kernel-helper --kernel-dir ~/linux-5.10 --with-kernel

# 指定交叉编译器和架构
./clangd-kernel-helper --arch arm64 --cross-compile aarch64-linux-gnu-

# 查看帮助
./clangd-kernel-helper --help
```

### 参数说明

| 参数 | 说明 |
|------|------|
| `--with-kernel` | 包含内核源码的编译命令（支持跳转到内核实现） |
| `--regenerate-kernel` | 强制重新生成内核的 `compile_commands.json` |
| `--kernel-dir` | 指定内核源码目录（默认：`/home/sky/linux-4.14.139`） |
| `--cross-compile` | 交叉编译器前缀（默认：`arm-none-linux-gnueabi-`） |
| `--arch` | 目标架构（默认：`arm`） |

## 📝 使用示例

### 示例 1：使用自定义内核
```bash
# 拉取新内核后，只需指定路径即可
./clangd-kernel-helper --kernel-dir ~/linux-5.15 --with-kernel
```

### 示例 2：ARM64 开发
```bash
./clangd-kernel-helper \
  --arch arm64 \
  --cross-compile aarch64-linux-gnu- \
  --with-kernel
```

### 示例 3：内核重新编译后更新
```bash
# 内核配置更改后强制重新生成
./clangd-kernel-helper --with-kernel --regenerate-kernel
```

## ❓ 常见问题

### Q: clangd 无法找到头文件？
- 确保 `compile_commands.json` 已生成
- 检查 `compile_commands.json` 中的路径是否正确
- 重启 clangd：`Ctrl+Shift+P` → "clangd: Restart language server"

### Q: 出现很多语法错误？
- 创建 `.clangd` 文件，移除 clang 不支持的 GCC 选项
- 检查内核是否已编译（需要 `autoconf.h`）

### Q: F12 跳转不到内核函数定义？
- 使用 `--with-kernel` 选项重新生成
- 确保内核已编译

### Q: 索引很慢？
- clangd 首次打开项目会建立索引，耐心等待
- 可以在 VSCode 状态栏查看索引进度
- 索引完成后会缓存，下次打开会很快

### Q: 补全不准确？
- 确保 `CONFIG_*` 宏已正确提取（查看脚本输出）
- 可能需要运行 `--regenerate-kernel` 重新生成

## 🔧 工作原理

1. **提取配置宏**：从 `autoconf.h` 提取所有 `CONFIG_*` 宏定义
2. **扫描源文件**：遍历驱动和内核目录，找到所有 `.c` 文件
3. **生成编译命令**：为每个源文件生成包含正确头文件路径和宏定义的编译命令
4. **修复路径**：将相对路径转换为绝对路径，确保 clangd 能正确解析
5. **合并输出**：将驱动和内核的编译命令合并到一个 `compile_commands.json` 文件

## 🤝 参与贡献

欢迎贡献！请查看 [CONTRIBUTING.md](docs/CONTRIBUTING.md) 了解详情。

### 贡献方式

- 🐛 报告 bug 和问题
- 💡 提出新功能建议
- 📖 改进文档
- 🔧 提交 Pull Request
- 🌍 添加其他语言的翻译
- ⭐ 给项目加星，帮助更多人发现它

## 📄 许可证

GPL-2.0 - 详见 [LICENSE](LICENSE) 文件。

本项目遵循与 Linux 内核相同的许可证，以确保兼容性。

## 🔗 相关链接

- [clangd 官网](https://clangd.llvm.org/)
- [compile_commands.json 格式说明](https://clang.llvm.org/docs/JSONCompilationDatabase.html)
- [Linux 内核编译指南](https://www.kernel.org/doc/html/latest/kbuild/index.html)

## 🌟 Star History

如果这个项目对你有帮助，请考虑给它一个 star ⭐ 帮助更多开发者发现它！

---

用 ❤️ 为全球内核开发者打造

