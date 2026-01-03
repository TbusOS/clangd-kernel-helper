# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added
- Initial release of clangd-kernel-helper
- Automatic extraction of CONFIG_* macros from autoconf.h
- Smart scanning of kernel compiled .c files
- Auto-generation of compile_commands.json from .cmd files
- Path fixing for relative/absolute paths
- Support for merging driver and kernel compilation commands
- Support for multiple architectures (ARM, ARM64, x86_64, etc.)
- Command-line options for kernel directory, cross-compiler, and architecture
- Comprehensive documentation in English and Chinese
- Contributing guidelines
- Example usage scenarios
- GitHub issue and PR templates
- CI/CD workflow for linting

## [1.0.0] - YYYY-MM-DD

### Added
- First stable release

[Unreleased]: https://github.com/YOUR_USERNAME/clangd-kernel-helper/compare/v1.0.0...HEAD
[1.0.0]: https://github.com/YOUR_USERNAME/clangd-kernel-helper/releases/tag/v1.0.0

