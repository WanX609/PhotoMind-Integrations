# PhotoMind Integrations

**Why ask an agent that doesn’t need a mouse to use software built around one?**

So I built PhotoMind, the most agent-native Photoshop. It lets an LLM paint one stroke at a time, with very little back-and-forth.

[English](README.en.md) · [开发与验证](docs/development.md) · [市场投稿指南](docs/markets.md)

<img src="shared/icon.png" width="104" alt="用 PhotoMind 绘制的山间落日">

在 Codex、Claude Code 或 DeepSeek Harness（DSH）里直接说「用 PhotoMind 画一张日落海报，保留可编辑工程，另给我一份 PNG」。插件让 Agent 使用本机的 [PhotoMind](https://github.com/WanX609/PhotoMind) 绘画、试稿、继续编辑和导出。无需安装桌面端的人机协作或快捷键插件。

**插件 0.2.1**　首次下载使用 [PhotoMind 0.19.0](https://github.com/WanX609/PhotoMind/releases/tag/v0.19.0) 中的 Impasto 0.9.1，已有兼容引擎会继续复用。只安装你使用的客户端插件，三个客户端可以共用同一份引擎。无需常驻服务或 MCP。

## 准备画室

1. 安装插件后试说「请帮我画一幅油画」。优先复用本机 Impasto 0.9.x。找不到时，Agent 应先征求同意，再从 PhotoMind GitHub Releases 下载、校验并安装自带运行环境的 Headless 包，接着画原来的画。无需手动安装 Python 或编译。若客户端未选中技能，请明确说「用 PhotoMind 画」。Windows x64 实时观看可另装桌面版。视频导出另需 FFmpeg。
2. Agent 需要本机命令执行权限和画作目录的读写权限。远端沙箱看不到个人电脑的桌面。请只使用可信的安装目录和 PATH。模型提供商可能接收工作路径、预览图和命令结果，请按客户端的隐私策略授权。 自动安装目标为 Windows x64、macOS 15 Intel / Apple Silicon、Ubuntu 22.04 x64 兼容系统。详见[更新、回退与卸载](docs/development.md#首次使用与维护)。
3. 选择一个客户端安装。以下 GitHub 命令默认读取主分支。安装后新开一次会话。

### Codex

在终端执行。测试本地副本时把第一条命令中的仓库名换成当前仓库的绝对路径。

```sh
codex plugin marketplace add WanX609/PhotoMind-Integrations
codex plugin add photomind@photomind-tools
```

更新 Git 来源用 `codex plugin marketplace upgrade photomind-tools`，然后执行 `codex plugin remove photomind@photomind-tools` 和上面的 add 命令刷新安装。卸载只执行 remove。若不再使用该来源，执行 `codex plugin marketplace remove photomind-tools`。

### Claude Code

在 Claude Code 会话中使用新版的一步安装命令。

```text
/plugin install photomind --marketplace WanX609/PhotoMind-Integrations
```

本地副本在终端执行 `claude plugin marketplace add .` 和 `claude plugin install photomind@photomind-tools`。更新先执行 `claude plugin marketplace update photomind-tools`，再执行 `claude plugin update photomind@photomind-tools`。卸载用 `claude plugin uninstall photomind@photomind-tools`，可选 `claude plugin marketplace remove photomind-tools` 移除来源。

### DeepSeek Harness

使用带技能服务的 DSH 0.3（实测 0.3.0-rc.4）。下载 [DSH 插件包](https://github.com/WanX609/PhotoMind-Integrations/releases/latest)，无需解压，在下载目录执行下方命令。或在仓库根目录运行 `python tools/package.py --platform dsh`，进入 dist。将 paint 换成你使用的配置名。

```sh
dsh plugin --profile paint add ./dsh-plugin-photomind-0.2.1.tgz
dsh --profile paint --dump-config
dsh --profile paint
```

确认配置含 dsh-plugin-photomind。保留本地包以便重建。更新时用新版 tgz 再次 add 并重启该配置。卸载用 `dsh plugin --profile paint remove dsh-plugin-photomind`。无需清除整个配置。各平台卸载都不会删除画作。

## 试一试

- 「用 PhotoMind 在当前目录新建一幅 1200 × 800 的海报，无头绘画，把标题和背景分层。」
- 「打开 PhotoMind 实时绘画，等我能看到第一笔后再画。画一座雾中的桥。」
- 「继续修改这份 湖边.photomind，只调整水面倒影。先给我看试稿，确认后导出分层 PSD。」旧版 .impasto 也可继续使用。

Windows 自动检查常见安装目录及 PATH，其他系统查找 impasto。便携包可设置 `$env:PHOTOMIND_DESKTOP='D:\PhotoMind\PhotoMind.exe'`。自定义 CLI 使用 `$env:PHOTOMIND_CLI='D:\Tools\Scripts\impasto.exe'` 或 `export PHOTOMIND_CLI='/opt/paint/bin/impasto'`，再从同一终端启动 Agent。只填绝对文件路径。Windows 也可指定桌面「Agent 连接」复制指令里的 python.exe。仅在需要时设置，关闭终端即可撤销临时配置。

观看失败请保留已建工程，打开「实时绘画」等待页再继续。遇到权限问题先确认允许的保存目录。写入冲突时重新查看当前版本，与文件持有人确认再修改。详见[故障处理](shared/help.md)和[可选 MCP](docs/development.md#可选-mcp)。

## 验证范围与许可

Linux 已验证三个客户端的本地安装、真实 CLI 无头改稿、冲突保护、PNG、PSD、MP4 以及 MCP stdio。Windows 已验证 Codex 从 GitHub 安装、便携版实时首笔及桌面接力。Windows 上的 Claude Code 仅模拟插件加载，未验证全新安装版自动发现。自然语言示例未进行付费模型端到端测试。详见[测试记录](docs/development.md)。

[MIT](LICENSE)。本仓库只分发适配代码和原创资源。PhotoMind 引擎另按其 [AGPL-3.0-only 和商业授权条款](https://github.com/WanX609/PhotoMind/blob/main/LICENSING.md)提供。
