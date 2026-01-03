# Examples and Configuration

This directory contains example configurations and templates for clangd-kernel-helper.

## 📁 Contents

### Configuration Files

#### `.clangd.example`
Example clangd configuration file for kernel development.

**Usage:**
```bash
# Copy to your project root
cp examples/.clangd.example .clangd

# Or let setup script do it for you
./scripts/setup.sh
```

**Features:**
- Removes clang-unsupported GCC options
- Suppresses unnecessary warnings
- Enables inline hints and hover information
- Optimized for kernel code analysis

### Linting Configuration

#### `.markdownlint.json`
Markdown linting configuration for documentation quality.

**Used by:**
- GitHub Actions CI/CD workflow
- Local markdown linters
- IDE markdown extensions

## 🚀 Quick Start

### 1. Copy clangd Configuration
```bash
# From project root
cp examples/.clangd.example .clangd
```

### 2. Customize for Your Environment
Edit `.clangd` to add/remove compiler flags specific to your setup.

### 3. Verify Configuration
```bash
# Test clangd with your configuration
clangd --check=your_file.c
```

## 📖 More Examples

For complete usage examples, see [docs/EXAMPLES.md](../docs/EXAMPLES.md), which includes:

- Simple driver projects
- Complex multi-directory setups
- Cross-platform development
- CI/CD integration (GitLab, GitHub Actions)
- Docker containerization
- Makefile integration
- VSCode workspace configuration

## 🔧 Customization Tips

### Add Custom Compiler Flags
```yaml
CompileFlags:
  Add:
    - "-I/your/custom/include"
    - "-DYOUR_CUSTOM_DEFINE"
```

### Remove Problematic Flags
```yaml
CompileFlags:
  Remove:
    - "-mproblematic-flag"
```

### Adjust Diagnostics
```yaml
Diagnostics:
  Suppress:
    - "warning-you-want-to-ignore"
  ClangTidy:
    Add: [modernize-*, readability-*]
    Remove: [readability-magic-numbers]
```

## 🌐 Resources

- [clangd Documentation](https://clangd.llvm.org/)
- [clangd Configuration Reference](https://clangd.llvm.org/config)
- [Project Main README](../README.md)

---

**Questions?** Check [docs/CONTRIBUTING.md](../docs/CONTRIBUTING.md) or open an issue!

