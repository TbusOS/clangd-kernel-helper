# Scripts

Helper scripts for clangd-kernel-helper.

## 📁 Contents

### `setup.sh`
Quick setup script for new users.

**What it does:**
- ✅ Checks if clangd is installed
- ✅ Verifies Python 3 installation
- ✅ Creates `.clangd` configuration from template
- ✅ Makes `clangd-kernel-helper` executable
- ✅ Provides next steps guidance

**Usage:**
```bash
# Run from project root
./scripts/setup.sh
```

**Requirements:**
- Bash shell
- Python 3.6+
- clangd (will warn if not found)

## 🚀 Script Details

### setup.sh

#### Features
- 🔍 **Environment Check**: Verifies required tools
- ⚙️ **Auto-Configuration**: Sets up clangd config automatically
- 📝 **User Guidance**: Shows clear next steps
- 🎨 **Colored Output**: Easy-to-read status messages

#### Example Output
```bash
==========================================
  clangd-kernel-helper Quick Setup
==========================================

[INFO] Checking for clangd...
[OK] Found: clangd version 15.0.0

[INFO] Checking Python version...
[OK] Found: Python 3.9.7

[INFO] Creating .clangd configuration file...
[OK] Created .clangd from template

[INFO] Making clangd-kernel-helper executable...
[OK] Done

==========================================
  Setup Complete!
==========================================

Next steps:
  1. Edit clangd-kernel-helper to set your kernel path:
     DEFAULT_KERNELDIR = "/path/to/your/kernel"

  2. Or use command-line options:
     ./clangd-kernel-helper --kernel-dir /path/to/kernel

  3. For driver development only (fastest):
     ./clangd-kernel-helper

  4. For driver + kernel (full code intelligence):
     ./clangd-kernel-helper --with-kernel

  5. Open your project in VSCode/Cursor and enjoy!

For more information, see README.md
```

## 🔧 Customizing Scripts

Feel free to modify `setup.sh` for your specific needs:

### Add Custom Checks
```bash
# Check for custom tools
if ! command -v your-tool &> /dev/null; then
    warn "your-tool not found!"
fi
```

### Add Environment Setup
```bash
# Set environment variables
export YOUR_VAR="value"
```

## 📖 More Information

- [Main README](../README.md)
- [Contributing Guide](../docs/CONTRIBUTING.md)
- [Examples](../docs/EXAMPLES.md)

---

**Questions?** Open an issue on [GitHub](https://github.com/TbusOS/clangd-kernel-helper/issues)

