#!/bin/bash
# Quick setup script for clangd-kernel-helper
# This script helps you get started quickly

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
BLUE='\033[0;34m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

info() { echo -e "${BLUE}[INFO]${NC} $1"; }
success() { echo -e "${GREEN}[OK]${NC} $1"; }
warn() { echo -e "${YELLOW}[WARN]${NC} $1"; }
error() { echo -e "${RED}[ERROR]${NC} $1"; exit 1; }

echo "=========================================="
echo "  clangd-kernel-helper Quick Setup"
echo "=========================================="
echo

# Check if clangd is installed
info "Checking for clangd..."
if command -v clangd &> /dev/null; then
    CLANGD_VERSION=$(clangd --version | head -n1)
    success "Found: $CLANGD_VERSION"
else
    warn "clangd not found!"
    echo "Please install clangd:"
    echo "  Ubuntu/Debian: sudo apt install clangd"
    echo "  Fedora/RHEL:   sudo dnf install clang-tools-extra"
    echo "  Arch Linux:    sudo pacman -S clang"
    echo "  macOS:         brew install llvm"
    echo
fi

# Check Python version
info "Checking Python version..."
if command -v python3 &> /dev/null; then
    PYTHON_VERSION=$(python3 --version)
    success "Found: $PYTHON_VERSION"
else
    error "Python 3 not found! Please install Python 3.6 or higher."
fi

# Create .clangd config if it doesn't exist
if [ ! -f "$PROJECT_ROOT/.clangd" ]; then
    info "Creating .clangd configuration file..."
    cp "$PROJECT_ROOT/examples/.clangd.example" "$PROJECT_ROOT/.clangd"
    success "Created .clangd from template"
else
    info ".clangd already exists, skipping..."
fi

# Make script executable
info "Making clangd-kernel-helper executable..."
chmod +x "$PROJECT_ROOT/clangd-kernel-helper"
success "Done"

echo
echo "=========================================="
echo "  Setup Complete!"
echo "=========================================="
echo
echo "Next steps:"
echo "  1. Edit clangd-kernel-helper to set your kernel path:"
echo "     DEFAULT_KERNELDIR = \"/path/to/your/kernel\""
echo
echo "  2. Or use command-line options:"
echo "     ./clangd-kernel-helper --kernel-dir /path/to/kernel"
echo
echo "  3. For driver development only (fastest):"
echo "     ./clangd-kernel-helper"
echo
echo "  4. For driver + kernel (full code intelligence):"
echo "     ./clangd-kernel-helper --with-kernel"
echo
echo "  5. Open your project in VSCode/Cursor and enjoy!"
echo
echo "For more information, see README.md"
echo

