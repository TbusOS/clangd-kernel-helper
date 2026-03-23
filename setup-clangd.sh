#!/bin/bash
# ==============================================================================
# clangd 一键部署脚本 — 为 U-Boot / Linux Kernel 生成代码跳转支持
#
# 用法:
#   ./setup-clangd.sh <源码目录>
#   ./setup-clangd.sh ~/af7/co/ar7/u-boot
#   ./setup-clangd.sh ~/af7/co/ar7/kernel
#
# 支持的项目类型（自动检测）:
#   - U-Boot:       通过 compiledb 干跑生成（不需要完整编译）
#   - Linux Kernel: 通过 .cmd 文件或 compiledb 生成
#
# 完成后在 VSCode 安装 clangd-insight 插件即可使用 F12 跳转
# ==============================================================================

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TEMPLATE_DIR="${SCRIPT_DIR}/templates"

# 颜色
BLUE='\033[0;34m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
CYAN='\033[0;36m'
BOLD='\033[1m'
NC='\033[0m'

info()    { echo -e "${BLUE}[INFO]${NC} $1"; }
success() { echo -e "${GREEN}[ OK ]${NC} $1"; }
warn()    { echo -e "${YELLOW}[WARN]${NC} $1"; }
error()   { echo -e "${RED}[FAIL]${NC} $1"; exit 1; }
step()    { echo -e "\n${CYAN}${BOLD}>>> $1${NC}"; }

# ==============================================================================
# 帮助信息
# ==============================================================================
usage() {
    cat <<'EOF'
用法: setup-clangd.sh <源码目录> [选项]

参数:
  <源码目录>          U-Boot 或 Linux Kernel 源码的根目录

选项:
  -f, --force         强制重新生成（删除已有的 compile_commands.json）
  -h, --help          显示帮助

示例:
  ./setup-clangd.sh ~/project/u-boot
  ./setup-clangd.sh ~/project/kernel
  ./setup-clangd.sh ~/project/u-boot --force

完成后:
  1. VSCode 安装 clangd-insight 插件（搜索 "clangd-insight"）
  2. 禁用 Microsoft C/C++ 插件（避免冲突）
  3. 用 VSCode 打开源码目录，等待索引完成
  4. F12 跳转定义 / Ctrl+Click 跳转 / Shift+F12 查找引用
EOF
    exit 0
}

# ==============================================================================
# 解析参数
# ==============================================================================
SOURCE_DIR=""
FORCE=0

while [[ $# -gt 0 ]]; do
    case "$1" in
        -f|--force) FORCE=1; shift ;;
        -h|--help)  usage ;;
        -*)         error "未知选项: $1" ;;
        *)          SOURCE_DIR="$1"; shift ;;
    esac
done

[[ -z "$SOURCE_DIR" ]] && usage
SOURCE_DIR="$(cd "$SOURCE_DIR" 2>/dev/null && pwd)" || error "目录不存在: $SOURCE_DIR"

echo "=============================================="
echo "  clangd 一键部署"
echo "=============================================="
echo

# ==============================================================================
# Step 1: 检测项目类型
# ==============================================================================
step "Step 1/6: 检测项目类型"

PROJECT_TYPE=""
DEFCONFIG=""
CROSS_COMPILE=""

if [[ -f "${SOURCE_DIR}/include/configs/rk3576_common.h" ]] || \
   [[ -f "${SOURCE_DIR}/Kconfig" && -d "${SOURCE_DIR}/arch/arm" && -f "${SOURCE_DIR}/make.sh" ]]; then
    PROJECT_TYPE="uboot"

    # 自动检测 defconfig
    if [[ -f "${SOURCE_DIR}/.config" ]]; then
        info "检测到已有 .config"
    else
        # 尝试从 make.sh 找默认 defconfig
        for dc in rk3576_defconfig rk3588_defconfig rk3568_defconfig; do
            if [[ -f "${SOURCE_DIR}/configs/${dc}" ]]; then
                DEFCONFIG="$dc"
                break
            fi
        done
    fi

    # 自动检测交叉编译器
    if [[ -f "${SOURCE_DIR}/make.sh" ]]; then
        CROSS_COMPILE=$(grep '^CROSS_COMPILE_ARM64=' "${SOURCE_DIR}/make.sh" | head -1 | cut -d= -f2-)
        # 处理相对路径
        if [[ -n "$CROSS_COMPILE" && ! "$CROSS_COMPILE" = /* ]]; then
            CROSS_COMPILE="${SOURCE_DIR}/${CROSS_COMPILE}"
        fi
    fi

    success "项目类型: U-Boot"

elif [[ -f "${SOURCE_DIR}/Kconfig" && -d "${SOURCE_DIR}/kernel" ]] || \
     [[ -f "${SOURCE_DIR}/Makefile" && -d "${SOURCE_DIR}/arch" && -d "${SOURCE_DIR}/drivers" && -f "${SOURCE_DIR}/init/main.c" ]]; then
    PROJECT_TYPE="kernel"
    success "项目类型: Linux Kernel"
else
    error "无法识别项目类型。请确认目录是 U-Boot 或 Linux Kernel 源码根目录。"
fi

info "源码目录: ${SOURCE_DIR}"
[[ -n "$CROSS_COMPILE" ]] && info "交叉编译器: ${CROSS_COMPILE}gcc"

# ==============================================================================
# Step 2: 检查并安装依赖
# ==============================================================================
step "Step 2/6: 检查依赖"

# clangd
if command -v clangd &>/dev/null; then
    CLANGD_VER=$(clangd --version 2>&1 | head -1)
    success "clangd: ${CLANGD_VER}"
else
    warn "clangd 未安装"
    info "正在安装 clangd..."
    if command -v apt &>/dev/null; then
        sudo apt update -qq && sudo apt install -y -qq clangd >/dev/null 2>&1 \
            && success "clangd 安装成功" \
            || error "clangd 安装失败，请手动安装: sudo apt install clangd"
    else
        error "请手动安装 clangd"
    fi
fi

# compiledb
if command -v compiledb &>/dev/null; then
    success "compiledb: $(compiledb --version 2>&1 || echo 'installed')"
else
    info "正在安装 compiledb..."
    pip3 install --user compiledb -q 2>/dev/null \
        && success "compiledb 安装成功" \
        || error "compiledb 安装失败，请手动安装: pip3 install compiledb"
    # 确保 PATH 包含 ~/.local/bin
    export PATH="$HOME/.local/bin:$PATH"
fi

# python3
command -v python3 &>/dev/null && success "python3: $(python3 --version)" \
    || error "python3 未安装"

# ==============================================================================
# Step 3: 生成 compile_commands.json
# ==============================================================================
step "Step 3/6: 生成 compile_commands.json"

COMPILE_DB="${SOURCE_DIR}/compile_commands.json"

if [[ -f "$COMPILE_DB" && "$FORCE" -eq 0 ]]; then
    ENTRIES=$(python3 -c "import json; print(len(json.load(open('${COMPILE_DB}'))))" 2>/dev/null || echo "0")
    warn "compile_commands.json 已存在 (${ENTRIES} 条目)"
    info "如需重新生成，使用 --force 选项"
else
    [[ -f "$COMPILE_DB" ]] && rm -f "$COMPILE_DB"

    if [[ "$PROJECT_TYPE" == "uboot" ]]; then
        info "U-Boot 模式: 使用 compiledb 干跑生成（不需要完整编译）"

        cd "$SOURCE_DIR"

        # 确保有 .config
        if [[ ! -f ".config" ]]; then
            if [[ -n "$DEFCONFIG" ]]; then
                info "生成 .config: make ${DEFCONFIG}"
                make "${DEFCONFIG}" >/dev/null 2>&1 \
                    || error "make ${DEFCONFIG} 失败"
            else
                error "没有 .config，请先运行: cd ${SOURCE_DIR} && make <board>_defconfig"
            fi
        fi

        # 检测交叉编译器是否可用
        if [[ -n "$CROSS_COMPILE" ]]; then
            CROSS_GCC="${CROSS_COMPILE}gcc"
            if [[ -x "$CROSS_GCC" ]]; then
                info "使用编译器: ${CROSS_GCC}"
            else
                warn "编译器不可用: ${CROSS_GCC}"
                CROSS_COMPILE=""
            fi
        fi

        # compiledb 干跑
        if [[ -n "$CROSS_COMPILE" ]]; then
            info "正在干跑 make（不会真正编译，约 1-2 分钟）..."
            compiledb -n make CROSS_COMPILE="${CROSS_COMPILE}" -j1 2>/dev/null
        else
            info "未找到交叉编译器，使用本地 gcc 干跑..."
            compiledb -n make -j1 2>/dev/null
        fi

        cd - >/dev/null

    elif [[ "$PROJECT_TYPE" == "kernel" ]]; then
        cd "$SOURCE_DIR"

        # 方式1: 内核已编译，有 .cmd 文件
        CMD_COUNT=$(find . -name "*.o.cmd" -path "*/.*.cmd" 2>/dev/null | head -5 | wc -l)

        if [[ "$CMD_COUNT" -gt 0 ]]; then
            info "检测到编译产物，从 .cmd 文件生成..."

            # 优先使用内核自带脚本
            if [[ -f "scripts/clang-tools/gen_compile_commands.py" ]]; then
                python3 scripts/clang-tools/gen_compile_commands.py 2>/dev/null \
                    && info "使用内核自带脚本生成"
            elif [[ -f "${SCRIPT_DIR}/clangd-kernel-helper" ]]; then
                python3 "${SCRIPT_DIR}/clangd-kernel-helper" --with-kernel --kernel-dir "$SOURCE_DIR" 2>/dev/null
            fi

        elif [[ -f ".config" ]]; then
            # 方式2: 有 .config 但未编译，用 compiledb 干跑
            info "内核未编译，使用 compiledb 干跑..."
            compiledb -n make ARCH=arm64 -j1 2>/dev/null
        else
            error "内核没有 .config，请先运行: make <board>_defconfig"
        fi

        cd - >/dev/null
    fi

    # 检查结果
    if [[ -f "$COMPILE_DB" ]]; then
        ENTRIES=$(python3 -c "import json; print(len(json.load(open('${COMPILE_DB}'))))" 2>/dev/null || echo "?")
        success "生成成功: ${ENTRIES} 条编译命令"
    else
        error "生成失败，请检查错误信息"
    fi
fi

# ==============================================================================
# Step 4: 创建 .clangd 配置
# ==============================================================================
step "Step 4/6: 创建 .clangd 配置"

CLANGD_CFG="${SOURCE_DIR}/.clangd"

if [[ -f "$CLANGD_CFG" && "$FORCE" -eq 0 ]]; then
    info ".clangd 已存在，跳过"
else
    cat > "$CLANGD_CFG" <<'CLANGD_EOF'
CompileFlags:
  Add:
    - "-Wno-unknown-warning-option"
    - "-Wno-unused-command-line-argument"
  Remove:
    - "-mno-thumb-interwork"
    - "-fno-allow-store-data-races"
    - "-fconserve-stack"
    - "-mno-sched-prolog"
    - "-mapcs"
    - "-mabi=*"
    - "-fno-delete-null-pointer-checks"
    - "-fstack-usage"
    - "-Wno-format-truncation"
    - "-Wno-format-overflow"
    - "-Wno-maybe-uninitialized"
    - "-fno-canonical-system-headers"
    - "-mgeneral-regs-only"
    - "-fno-asynchronous-unwind-tables"

Diagnostics:
  Suppress:
    - "pp_including_mainfile_in_preamble"
    - "drv_unknown_argument"
    - "-Wunused-variable"

InlayHints:
  Enabled: false
CLANGD_EOF
    success "已创建 .clangd"
fi

# ==============================================================================
# Step 5: 配置 VSCode settings.json
# ==============================================================================
step "Step 5/6: 配置 VSCode settings.json"

VSCODE_DIR="${SOURCE_DIR}/.vscode"
VSCODE_SETTINGS="${VSCODE_DIR}/settings.json"

# 检测 clangd 路径
CLANGD_PATH=$(which clangd 2>/dev/null || echo "/usr/bin/clangd")

# 检测交叉编译器 query-driver 通配符路径
QUERY_DRIVER=""
if [[ -n "$CROSS_COMPILE" ]]; then
    CROSS_DIR=$(dirname "$CROSS_COMPILE")
    CROSS_PREFIX=$(basename "$CROSS_COMPILE")
    # 转为绝对路径
    if [[ -d "$CROSS_DIR" ]]; then
        CROSS_DIR_ABS=$(cd "$CROSS_DIR" && pwd)
        QUERY_DRIVER="${CROSS_DIR_ABS}/${CROSS_PREFIX}*"
    fi
fi

mkdir -p "$VSCODE_DIR"

if [[ -f "$VSCODE_SETTINGS" && "$FORCE" -eq 0 ]]; then
    # settings.json 已存在，检查是否有 clangd 配置
    if grep -q "clangd" "$VSCODE_SETTINGS" 2>/dev/null; then
        info "settings.json 已有 clangd 配置，跳过"
    else
        warn "settings.json 已存在但没有 clangd 配置"
        info "请手动添加以下配置到 ${VSCODE_SETTINGS}"
        info "或使用 --force 重新生成"
    fi
else
    # 生成 settings.json
    # 如果已存在且 force，先备份
    [[ -f "$VSCODE_SETTINGS" ]] && cp "$VSCODE_SETTINGS" "${VSCODE_SETTINGS}.bak" && info "已备份旧配置到 settings.json.bak"

    # 构建 clangd.arguments JSON 数组
    CLANGD_ARGS_JSON="[
        \"--background-index\",
        \"--completion-style=detailed\",
        \"-j=4\",
        \"--pch-storage=memory\""

    if [[ -n "$QUERY_DRIVER" ]]; then
        CLANGD_ARGS_JSON="${CLANGD_ARGS_JSON},
        \"--query-driver=${QUERY_DRIVER}\""
    fi

    CLANGD_ARGS_JSON="${CLANGD_ARGS_JSON}
    ]"

    cat > "$VSCODE_SETTINGS" <<SETTINGS_EOF
{
    // ==================== clangd 配置 ====================
    // clangd 路径
    "clangd.path": "${CLANGD_PATH}",

    // clangd 启动参数
    "clangd.arguments": ${CLANGD_ARGS_JSON},

    // C 语言标准
    "clangd.fallbackFlags": [
        "-std=gnu11"
    ],

    // ==================== 禁用冲突插件 ====================
    // 禁用 Microsoft C/C++ 的 IntelliSense（与 clangd 冲突）
    "C_Cpp.intelliSenseEngine": "disabled",

    // ==================== 文件关联 ====================
    "files.associations": {
        "*.h": "c",
        "*.dts": "dts",
        "*.dtsi": "dts",
        "Kconfig*": "kconfig",
        "Makefile*": "makefile"
    },

    // ==================== 性能优化 ====================
    // 排除不需要监视的目录（减少 CPU 占用）
    "files.watcherExclude": {
        "**/.git/**": true,
        "**/out/**": true,
        "**/rockdev/**": true,
        "**/.repo/**": true,
        "**/prebuilts/**": true
    },
    "search.exclude": {
        "**/out/**": true,
        "**/rockdev/**": true,
        "**/.repo/**": true,
        "**/prebuilts/**": true
    }
}
SETTINGS_EOF

    success "已创建 .vscode/settings.json"
    [[ -n "$QUERY_DRIVER" ]] && info "query-driver: ${QUERY_DRIVER}"
fi

# ==============================================================================
# Step 6: 完成
# ==============================================================================
step "Step 6/6: 部署完成"

echo
echo -e "${GREEN}${BOLD}=============================================="
echo "  部署成功！"
echo "==============================================${NC}"
echo
echo -e "  项目类型:      ${BOLD}${PROJECT_TYPE}${NC}"
echo -e "  源码目录:      ${SOURCE_DIR}"
echo -e "  编译数据库:    ${COMPILE_DB}"
echo -e "  clangd 配置:   ${CLANGD_CFG}"
echo -e "  VSCode 配置:   ${VSCODE_SETTINGS}"
echo
echo -e "${CYAN}${BOLD}VSCode 操作（仅首次需要）:${NC}"
echo
echo "  1. 安装插件: 搜索 \"clangd-insight\" 并安装"
echo "     （如果已装 Microsoft C/C++ 插件，请禁用）"
echo
echo "  2. 用 VSCode 打开源码目录，等待右下角索引完成"
echo
echo -e "${CYAN}${BOLD}快捷键:${NC}"
echo
echo "  F12            跳转到定义"
echo "  Ctrl+Click     跳转到定义"
echo "  Shift+F12      查找所有引用"
echo "  Ctrl+Shift+O   文件内符号搜索"
echo "  Ctrl+T         全局符号搜索"
echo "  Alt+←          跳转后返回"
echo
