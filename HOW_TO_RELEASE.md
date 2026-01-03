# 如何在 GitHub 上发布 Release

## 方法一：通过网页发布（推荐，最简单）

### 步骤：

1. **访问 Release 页面**
   ```
   https://github.com/TbusOS/clangd-kernel-helper/releases/new
   ```

2. **选择标签**
   - 在 "Choose a tag" 下拉框中选择：`v1.0.0`
   - 标签已经存在（我们之前创建的）

3. **填写 Release 标题**
   ```
   v1.0.0 - Initial Stable Release
   ```

4. **填写 Release 说明**
   - 打开文件：`.github/RELEASE_NOTES.md`
   - 复制全部内容
   - 粘贴到 "Describe this release" 文本框

5. **设置为最新版本**
   - ✅ 勾选 "Set as the latest release"
   - ✅ 勾选 "Create a discussion for this release" (可选，推荐)

6. **点击 "Publish release"**

---

## 方法二：使用 GitHub CLI（需要安装）

### 安装 GitHub CLI

```bash
# Ubuntu/Debian
sudo apt install gh

# 或者从官方下载
curl -fsSL https://cli.github.com/packages/githubcli-archive-keyring.gpg | \
  sudo dd of=/usr/share/keyrings/githubcli-archive-keyring.gpg
echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/githubcli-archive-keyring.gpg] https://cli.github.com/packages stable main" | \
  sudo tee /etc/apt/sources.list.d/github-cli.list > /dev/null
sudo apt update
sudo apt install gh
```

### 登录认证

```bash
gh auth login
# 选择: GitHub.com
# 选择: SSH
# 按提示完成认证
```

### 创建 Release

```bash
cd /home/zhangbh/cursor-tools/clangd-kernel-helper

# 创建 Release（使用我们准备好的说明文件）
gh release create v1.0.0 \
  --title "v1.0.0 - Initial Stable Release" \
  --notes-file .github/RELEASE_NOTES.md \
  --latest
```

---

## 📋 Release 检查清单

发布前确认：

- [ ] ✅ 代码已推送到 main 分支
- [ ] ✅ 版本标签 v1.0.0 已创建并推送
- [ ] ✅ 所有文档已更新
- [ ] ✅ CHANGELOG.md 已更新
- [ ] ✅ README 中的链接都正确
- [ ] ✅ 测试脚本可以正常运行
- [ ] ✅ CI/CD 测试通过

发布后：

- [ ] 在 GitHub 仓库添加描述和标签
- [ ] 启用 GitHub Discussions
- [ ] 分享到社区
- [ ] 更新个人简介/博客

---

## 🎯 发布后的推广

### 1. 更新仓库信息

访问：https://github.com/TbusOS/clangd-kernel-helper/settings

**About 部分**：
- Description: `Generate compile_commands.json for Linux kernel driver development with clangd support`
- Website: (可选)
- Topics 添加：
  ```
  clangd
  linux-kernel
  kernel-driver
  code-intelligence
  compile-commands
  lsp
  c
  embedded
  arm
  cross-compile
  developer-tools
  ide
  ```

### 2. 启用 Discussions

Settings → Features → ✅ Discussions

### 3. 分享到社区

#### Reddit
- r/linux
- r/kernel
- r/embedded
- r/C_Programming
- r/programming

**标题建议**：
```
[Release] clangd-kernel-helper v1.0.0 - Bring Modern IDE Features to Linux Kernel Development
```

#### 中文社区
- 知乎 - Linux 内核开发话题
- CSDN
- 掘金
- V2EX
- 开源中国

**标题建议**：
```
[开源] clangd-kernel-helper - 让 Linux 内核驱动开发拥有现代 IDE 体验
```

#### Twitter/X
```
🎉 Excited to announce clangd-kernel-helper v1.0.0!

Bring modern IDE features to Linux kernel development:
✅ Code completion
✅ Go to definition
✅ Find references
✅ Real-time diagnostics

GitHub: https://github.com/TbusOS/clangd-kernel-helper

#Linux #Kernel #clangd #OpenSource
```

#### Hacker News
访问：https://news.ycombinator.com/submit

标题：`clangd-kernel-helper – Modern IDE Features for Linux Kernel Development`
URL：`https://github.com/TbusOS/clangd-kernel-helper`

### 4. 写博客文章

**中文标题**：
- 《让 Linux 内核驱动开发拥有现代 IDE 体验》
- 《开源项目发布：clangd-kernel-helper 助力内核开发》

**英文标题**：
- "Bringing Modern IDE Features to Linux Kernel Development"
- "Introducing clangd-kernel-helper: Better Tools for Kernel Developers"

### 5. 提交到 Awesome Lists

- awesome-c
- awesome-linux
- awesome-embedded
- awesome-developer-tools

---

## 📊 监控指标

发布后关注：
- ⭐ GitHub Stars
- 🔀 Forks
- 👁️ Views
- ⬇️ Clones
- 🐛 Issues
- 💬 Discussions

---

## 🎊 恭喜！

准备发布你的第一个正式版本！

记住：
1. Release 是永久的，发布前仔细检查
2. 发布后积极回应反馈
3. 定期维护和更新
4. 感谢每一位用户和贡献者

祝项目成功！🚀

