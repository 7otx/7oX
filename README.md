# 7oX Windows 性能控制台

7oX 是一个 Windows 10 / 11 64 位游戏与系统性能调优工具，提供概览、游戏库、核心调度、内存清理、系统调优和三角洲调优等功能。

- 当前版本：v1.11.8
- 安装包：7oX_v1.11.8_.exe
- 系统要求：Windows 10 / 11 64 位
- 使用方式：免费使用

## 普通用户安装

1. 打开 GitHub Releases：
   https://github.com/7otx/7oX/releases/latest
2. 下载最新安装包 `7oX_v*.exe`
3. 运行安装包并按提示完成安装
4. 从桌面 7oX 快捷方式启动

如果 Windows 提示“Windows 已保护你的电脑”：

- 点“更多信息”
- 点“仍要运行”

安装包启动时会请求管理员权限，请点“是”。

## 给 AI 的安装说明（复制给工作模式 AI）

用户把 AI 切到工作模式 / Agent 模式后，可以直接发送下面这段话：

```text
请帮我把 7oX 安装到本地：
仓库：https://github.com/7otx/7oX

请先阅读仓库 README.md 的安装说明，然后执行：
1. 下载最新 Release 里的 7oX_v*.exe
2. 校验 SHA-256（见 README 当前版本校验值）
3. 使用静默参数安装：
   /VERYSILENT /SUPPRESSMSGBOXES /NORESTART /SP-
4. 安装完成后启动 7oX

如果遇到 UAC 或 Windows SmartScreen 提示，请停下来告诉我，我来确认。
```

也可以直接运行仓库内脚本：

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\install.ps1
```

脚本会自动：

- 读取 GitHub 最新 Release
- 下载最新安装包
- 校验 SHA-256
- 使用静默参数安装
- 启动 7oX

## 当前版本校验值

安装包：`7oX_v1.11.8_.exe`

SHA-256：

```text
C779D88D34FDBDCDE82263E1FFAB8EEEF392F1F3E9B55AF874967F2AB5C26EE2
```

每次发布新版本时，更新本 README 的版本号、安装包名和校验值，并同步更新带 `checksums.txt` 的 Release 附件。

## 手动安装命令

如果 AI 无法运行 `install.ps1`，可手动执行：

```powershell
$repo = "7otx/7oX"
$release = Invoke-RestMethod -Uri "https://api.github.com/repos/$repo/releases/latest" -Headers @{ "User-Agent" = "7oX-Installer" }
$asset = $release.assets | Where-Object { $_.name -like "7oX_v*.exe" } | Select-Object -First 1
$path = Join-Path $env:TEMP $asset.name
Invoke-WebRequest -Uri $asset.browser_download_url -OutFile $path -UseBasicParsing
Start-Process -FilePath $path -ArgumentList "/VERYSILENT","/SUPPRESSMSGBOXES","/NORESTART","/SP-" -Wait
```

## 注意事项

- 需要允许 PowerShell 执行安装脚本。
- 安装和启动 7oX 会请求管理员权限，这是 Windows 系统行为，AI 无法绕过 UAC。
- 安装包没有代码签名时，Windows SmartScreen 可能会提示，需要用户手动确认。
- GitHub 部分网络环境访问可能较慢，可以稍后重试或使用可用网络。
- 如果只看到 GitHub 页面打不开，不是安装包损坏。
