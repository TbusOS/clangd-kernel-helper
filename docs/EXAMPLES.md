# Examples

[English](#english) | [中文](#中文)

---

## English

This document provides real-world examples of using clangd-kernel-helper.

### Example 1: Simple Driver Project

**Scenario**: You're developing a simple character device driver.

**Directory Structure**:
```
my_driver/
├── my_driver.c
├── my_driver.h
└── Makefile
```

**Steps**:
```bash
# 1. Copy clangd-kernel-helper to your driver directory
cp /path/to/clangd-kernel-helper my_driver/

# 2. Modify default kernel path in the script if needed (or use --kernel-dir)
# Edit the script: DEFAULT_KERNELDIR = "/path/to/your/kernel"

# 3. Generate compile_commands.json (driver only)
cd my_driver
./clangd-kernel-helper

# 4. Open in VSCode/Cursor and enjoy code intelligence!
code .
```

### Example 2: Complex Driver with Multiple Directories

**Scenario**: Large driver project with multiple subdirectories.

**Directory Structure**:
```
complex_driver/
├── core/
│   ├── init.c
│   └── device.c
├── net/
│   ├── rx.c
│   └── tx.c
├── include/
│   ├── driver.h
│   └── types.h
└── Makefile
```

**Steps**:
```bash
cd complex_driver
./clangd-kernel-helper --with-kernel

# Result: All .c files will be indexed, and you can jump to kernel functions!
```

### Example 3: Multiple Kernel Versions

**Scenario**: You need to work with different kernel versions.

```bash
# For kernel 5.10
./clangd-kernel-helper \
  --kernel-dir ~/kernels/linux-5.10 \
  --with-kernel

# For kernel 5.15 (switch quickly)
./clangd-kernel-helper \
  --kernel-dir ~/kernels/linux-5.15 \
  --with-kernel

# For kernel 6.0
./clangd-kernel-helper \
  --kernel-dir ~/kernels/linux-6.0 \
  --with-kernel
```

### Example 4: Cross-Platform Development

**Scenario**: Developing for multiple architectures.

#### For ARM32
```bash
./clangd-kernel-helper \
  --arch arm \
  --cross-compile arm-linux-gnueabihf- \
  --kernel-dir ~/linux-5.15-arm \
  --with-kernel
```

#### For ARM64
```bash
./clangd-kernel-helper \
  --arch arm64 \
  --cross-compile aarch64-linux-gnu- \
  --kernel-dir ~/linux-5.15-arm64 \
  --with-kernel
```

#### For RISC-V
```bash
./clangd-kernel-helper \
  --arch riscv \
  --cross-compile riscv64-linux-gnu- \
  --kernel-dir ~/linux-6.0-riscv \
  --with-kernel
```

### Example 5: CI/CD Integration

**Scenario**: Automatically generate compile_commands.json in CI pipeline.

**.gitlab-ci.yml**:
```yaml
generate-compile-commands:
  stage: build
  script:
    - cd driver
    - python3 clangd-kernel-helper --with-kernel
  artifacts:
    paths:
      - driver/compile_commands.json
```

**GitHub Actions** (`.github/workflows/build.yml`):
```yaml
name: Generate Compilation Database

on: [push, pull_request]

jobs:
  build:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      
      - name: Install dependencies
        run: |
          sudo apt-get update
          sudo apt-get install -y gcc-arm-linux-gnueabihf
      
      - name: Clone kernel
        run: git clone --depth 1 --branch v5.15 https://github.com/torvalds/linux.git
      
      - name: Build kernel
        run: |
          cd linux
          make ARCH=arm CROSS_COMPILE=arm-linux-gnueabihf- defconfig
          make ARCH=arm CROSS_COMPILE=arm-linux-gnueabihf- -j$(nproc)
      
      - name: Generate compile_commands.json
        run: |
          cd driver
          python3 clangd-kernel-helper \
            --kernel-dir ../linux \
            --arch arm \
            --cross-compile arm-linux-gnueabihf- \
            --with-kernel
      
      - name: Upload artifact
        uses: actions/upload-artifact@v3
        with:
          name: compile-commands
          path: driver/compile_commands.json
```

### Example 6: Using with Docker

**Scenario**: Develop in a containerized environment.

**Dockerfile**:
```dockerfile
FROM ubuntu:22.04

# Install build tools
RUN apt-get update && apt-get install -y \
    build-essential \
    gcc-arm-linux-gnueabihf \
    clangd-15 \
    python3 \
    git

# Clone kernel
WORKDIR /workspace
RUN git clone --depth 1 --branch v5.15 https://github.com/torvalds/linux.git

# Build kernel
WORKDIR /workspace/linux
RUN make ARCH=arm CROSS_COMPILE=arm-linux-gnueabihf- defconfig && \
    make ARCH=arm CROSS_COMPILE=arm-linux-gnueabihf- -j$(nproc)

# Copy your driver code
WORKDIR /workspace/driver
COPY . .

# Generate compile_commands.json
RUN python3 clangd-kernel-helper \
    --kernel-dir /workspace/linux \
    --arch arm \
    --cross-compile arm-linux-gnueabihf- \
    --with-kernel

CMD ["/bin/bash"]
```

**Usage**:
```bash
docker build -t my-driver-dev .
docker run -it -v $(pwd):/workspace/driver my-driver-dev
```

### Example 7: Makefile Integration

**Scenario**: Automatically regenerate when kernel changes.

**Makefile**:
```makefile
KERNEL_DIR := /path/to/kernel
ARCH := arm
CROSS_COMPILE := arm-linux-gnueabihf-

# Your usual build targets
obj-m += my_driver.o

all: compile_commands.json
	make -C $(KERNEL_DIR) M=$(PWD) ARCH=$(ARCH) CROSS_COMPILE=$(CROSS_COMPILE) modules

# Generate compile_commands.json
compile_commands.json: clangd-kernel-helper $(wildcard *.c *.h)
	python3 clangd-kernel-helper \
		--kernel-dir $(KERNEL_DIR) \
		--arch $(ARCH) \
		--cross-compile $(CROSS_COMPILE) \
		--with-kernel

clean:
	make -C $(KERNEL_DIR) M=$(PWD) clean
	rm -f compile_commands.json

.PHONY: all clean
```

### Example 8: VSCode Workspace Configuration

**Scenario**: Share configuration with your team.

**.vscode/settings.json**:
```json
{
  "clangd.path": "/usr/bin/clangd-15",
  "clangd.arguments": [
    "--background-index",
    "--clang-tidy",
    "--completion-style=detailed",
    "-j=4"
  ],
  "files.associations": {
    "*.h": "c"
  },
  "C_Cpp.intelliSenseEngine": "disabled"
}
```

**.vscode/tasks.json**:
```json
{
  "version": "2.0.0",
  "tasks": [
    {
      "label": "Generate compile_commands.json",
      "type": "shell",
      "command": "python3",
      "args": [
        "clangd-kernel-helper",
        "--with-kernel"
      ],
      "problemMatcher": [],
      "group": {
        "kind": "build",
        "isDefault": false
      }
    }
  ]
}
```

---

## 中文

本文档提供 clangd-kernel-helper 的实际使用示例。

### 示例 1：简单驱动项目

**场景**：你正在开发一个简单的字符设备驱动。

**目录结构**：
```
my_driver/
├── my_driver.c
├── my_driver.h
└── Makefile
```

**步骤**：
```bash
# 1. 复制 clangd-kernel-helper 到你的驱动目录
cp /path/to/clangd-kernel-helper my_driver/

# 2. 如需要，修改脚本中的默认内核路径（或使用 --kernel-dir）
# 编辑脚本：DEFAULT_KERNELDIR = "/path/to/your/kernel"

# 3. 生成 compile_commands.json（仅驱动）
cd my_driver
./clangd-kernel-helper

# 4. 在 VSCode/Cursor 中打开并享受代码智能！
code .
```

### 示例 2：多目录复杂驱动

**场景**：包含多个子目录的大型驱动项目。

**目录结构**：
```
complex_driver/
├── core/
│   ├── init.c
│   └── device.c
├── net/
│   ├── rx.c
│   └── tx.c
├── include/
│   ├── driver.h
│   └── types.h
└── Makefile
```

**步骤**：
```bash
cd complex_driver
./clangd-kernel-helper --with-kernel

# 结果：所有 .c 文件都会被索引，你可以跳转到内核函数！
```

### 示例 3：多个内核版本

**场景**：需要在不同内核版本之间工作。

```bash
# 针对内核 5.10
./clangd-kernel-helper \
  --kernel-dir ~/kernels/linux-5.10 \
  --with-kernel

# 针对内核 5.15（快速切换）
./clangd-kernel-helper \
  --kernel-dir ~/kernels/linux-5.15 \
  --with-kernel

# 针对内核 6.0
./clangd-kernel-helper \
  --kernel-dir ~/kernels/linux-6.0 \
  --with-kernel
```

### 示例 4：跨平台开发

**场景**：为多个架构开发。

#### ARM32
```bash
./clangd-kernel-helper \
  --arch arm \
  --cross-compile arm-linux-gnueabihf- \
  --kernel-dir ~/linux-5.15-arm \
  --with-kernel
```

#### ARM64
```bash
./clangd-kernel-helper \
  --arch arm64 \
  --cross-compile aarch64-linux-gnu- \
  --kernel-dir ~/linux-5.15-arm64 \
  --with-kernel
```

#### RISC-V
```bash
./clangd-kernel-helper \
  --arch riscv \
  --cross-compile riscv64-linux-gnu- \
  --kernel-dir ~/linux-6.0-riscv \
  --with-kernel
```

### 示例 5：CI/CD 集成

**场景**：在 CI 流水线中自动生成 compile_commands.json。

**.gitlab-ci.yml**：
```yaml
generate-compile-commands:
  stage: build
  script:
    - cd driver
    - python3 clangd-kernel-helper --with-kernel
  artifacts:
    paths:
      - driver/compile_commands.json
```

**GitHub Actions**（`.github/workflows/build.yml`）：
```yaml
name: Generate Compilation Database

on: [push, pull_request]

jobs:
  build:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      
      - name: Install dependencies
        run: |
          sudo apt-get update
          sudo apt-get install -y gcc-arm-linux-gnueabihf
      
      - name: Clone kernel
        run: git clone --depth 1 --branch v5.15 https://github.com/torvalds/linux.git
      
      - name: Build kernel
        run: |
          cd linux
          make ARCH=arm CROSS_COMPILE=arm-linux-gnueabihf- defconfig
          make ARCH=arm CROSS_COMPILE=arm-linux-gnueabihf- -j$(nproc)
      
      - name: Generate compile_commands.json
        run: |
          cd driver
          python3 clangd-kernel-helper \
            --kernel-dir ../linux \
            --arch arm \
            --cross-compile arm-linux-gnueabihf- \
            --with-kernel
      
      - name: Upload artifact
        uses: actions/upload-artifact@v3
        with:
          name: compile-commands
          path: driver/compile_commands.json
```

### 示例 6：使用 Docker

**场景**：在容器化环境中开发。

**Dockerfile**：
```dockerfile
FROM ubuntu:22.04

# 安装构建工具
RUN apt-get update && apt-get install -y \
    build-essential \
    gcc-arm-linux-gnueabihf \
    clangd-15 \
    python3 \
    git

# 克隆内核
WORKDIR /workspace
RUN git clone --depth 1 --branch v5.15 https://github.com/torvalds/linux.git

# 编译内核
WORKDIR /workspace/linux
RUN make ARCH=arm CROSS_COMPILE=arm-linux-gnueabihf- defconfig && \
    make ARCH=arm CROSS_COMPILE=arm-linux-gnueabihf- -j$(nproc)

# 复制驱动代码
WORKDIR /workspace/driver
COPY . .

# 生成 compile_commands.json
RUN python3 clangd-kernel-helper \
    --kernel-dir /workspace/linux \
    --arch arm \
    --cross-compile arm-linux-gnueabihf- \
    --with-kernel

CMD ["/bin/bash"]
```

**使用方式**：
```bash
docker build -t my-driver-dev .
docker run -it -v $(pwd):/workspace/driver my-driver-dev
```

### 示例 7：Makefile 集成

**场景**：当内核更改时自动重新生成。

**Makefile**：
```makefile
KERNEL_DIR := /path/to/kernel
ARCH := arm
CROSS_COMPILE := arm-linux-gnueabihf-

# 你的常规构建目标
obj-m += my_driver.o

all: compile_commands.json
	make -C $(KERNEL_DIR) M=$(PWD) ARCH=$(ARCH) CROSS_COMPILE=$(CROSS_COMPILE) modules

# 生成 compile_commands.json
compile_commands.json: clangd-kernel-helper $(wildcard *.c *.h)
	python3 clangd-kernel-helper \
		--kernel-dir $(KERNEL_DIR) \
		--arch $(ARCH) \
		--cross-compile $(CROSS_COMPILE) \
		--with-kernel

clean:
	make -C $(KERNEL_DIR) M=$(PWD) clean
	rm -f compile_commands.json

.PHONY: all clean
```

### 示例 8：VSCode 工作区配置

**场景**：与团队共享配置。

**.vscode/settings.json**：
```json
{
  "clangd.path": "/usr/bin/clangd-15",
  "clangd.arguments": [
    "--background-index",
    "--clang-tidy",
    "--completion-style=detailed",
    "-j=4"
  ],
  "files.associations": {
    "*.h": "c"
  },
  "C_Cpp.intelliSenseEngine": "disabled"
}
```

**.vscode/tasks.json**：
```json
{
  "version": "2.0.0",
  "tasks": [
    {
      "label": "Generate compile_commands.json",
      "type": "shell",
      "command": "python3",
      "args": [
        "clangd-kernel-helper",
        "--with-kernel"
      ],
      "problemMatcher": [],
      "group": {
        "kind": "build",
        "isDefault": false
      }
    }
  ]
}
```

