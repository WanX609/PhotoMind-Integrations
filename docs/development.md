# 开发与验证

## 首次使用与维护

核心验收标准是只安装插件后，用户说一次绘画需求即可完成首画。插件加载与发现均离线。无兼容安装时才请求授权，并在验证成功后继续原任务。不要增加绘画策略或工具目录到常驻上下文。三个客户端共享 shared/ 下的脚本和发行号。

- 用户目录为 Windows 的 `%LOCALAPPDATA%\PhotoMind\headless` 或其他系统的 `~/.photomind/headless`。仅信任自己的用户目录和 PATH。显式 CLI 覆盖无效时先解决覆盖问题。
- 从 [PhotoMind Releases](https://github.com/WanX609/PhotoMind/releases) 获取固定版本与同源 SHA256。可检测损坏，不能抵御发布账户被接管。网络失败检查代理和版本是否已发布。缺包时停止，不自动切源码。
- 更新插件不会升级兼容引擎。明确授权升级时执行新插件内 `sh install.sh --update` 或 `& .\install.ps1 -Update`。通过版本及笔刷查询后原子切换 active。旧目录保留。关闭所有客户端后可把 active 改为旧 engine.* 目录名一行，或清理不用的目录。卸载插件保留引擎。完全卸载只删除上述 headless 目录。画作须另存。
- 优先固定带齐四个平台无头包的桌面正式标签（如 v0.19.0）。单独发行引擎时也可固定独立标签（如 headless-0.9.0-1）。避免随最新版漂移。
- 发行顺序为引擎先发布，确认四个平台附件后同步 shared/headless.version、三个插件版本和生成副本，再发布插件。用 `python tools/package.py` 打包后，Linux 下安装测试依赖 Pillow，运行 `PM_BUNDLE=/绝对路径/photomind-linux-x86_64.tar.gz python -m unittest discover -s tests -v`，同目录需有 .sha256。该测试替换下载传输，解包、首画、冲突检测、PNG 和分层 PSD 为真实执行。Windows 单元测试模拟下载与 CLI。仍需各宿主实测自然语言选中、授权和续画。

## 设计依据

核对 [PhotoMind README](https://github.com/WanX609/PhotoMind/blob/fd15e1dfb893e4dee315dbb70bd320cf046dae33/README.md)、[设计原则](https://github.com/WanX609/PhotoMind/blob/fd15e1dfb893e4dee315dbb70bd320cf046dae33/DESIGN.md)、[接入文档](https://github.com/WanX609/PhotoMind/blob/fd15e1dfb893e4dee315dbb70bd320cf046dae33/docs/INTEGRATION.md)、[命令行实现](https://github.com/WanX609/PhotoMind/blob/fd15e1dfb893e4dee315dbb70bd320cf046dae33/python/impasto/cli.py)与 [live.watch](https://github.com/WanX609/PhotoMind/blob/fd15e1dfb893e4dee315dbb70bd320cf046dae33/python/impasto/live.py)。目标版本以 impasto --version 为准，桌面安装包有单独版本。

- 客户端只需发现一个短技能。技能给出常用命令和修订规则。观看、安装与恢复说明单独加载。笔刷、动作签名由本地 reference 按主题提供。创作方法和是否试稿由 Agent 决定。高密度笔触可以调用公开 Python SDK。
- 发现只在调用技能后运行。脚本返回已验证的可执行路径或 PowerShell 参数数组。CLI 后续直接执行，保留原生输出、退出码和权限控制。用户提供的覆盖若无效就停止，避免误用另一套引擎。PATH 和安装位置必须可信，版本检查不验证软件签名。
- Windows 使用桌面交接命令中的 Python 和公开文档列出的 [runtime/python.exe](https://github.com/WanX609/PhotoMind/blob/fd15e1dfb893e4dee315dbb70bd320cf046dae33/docs/PERFORMANCE.md) 作为发现线索。目录位置只作候选，用 -I -B -X utf8 -m impasto --version 验证。无需解析桌面私有配置、配对协议、数据库或插件状态。建议主程序未来公开稳定的 CLI 启动器及机器可读能力清单，减少安装目录猜测和版本白名单维护。
- Codex 和 Claude 使用各自的 marketplace.json 指向独立插件目录。DSH 使用 Cordis patch 插入声明 skills 依赖的 provider，list 不读文件，get 才加载正文。无自建工具循环、后台进程、自动联网或安装钩子。各平台安装缓存可能只包含插件根目录，因此同步可独立复制的普通文件，禁用跨目录依赖。

## 开发命令

在仓库根目录使用 Python 3.10+ 和 Node.js 22+（当前测试 24，含 npm）。插件生产环境不需要安装本仓库的开发依赖。编辑 shared/ 后运行同步，提交生成的副本。单个平台升级只改对应清单中的 version，使用该平台的 --platform 参数。公共内容有变化时为每个受影响的平台升版。

```sh
python3 tools/package.py --sync
python3 -m unittest discover -s tests -v
node tests/dsh.mjs
python3 tools/package.py
python3 tools/package.py --platform dsh
(cd dist && sha256sum -c *.sha256)
```

打包前自动核对共享内容。PR 运行快速测试、Windows 模拟安装和打包，只上传工作流工件。合入 main 后还会校验四个平台的引擎包并在 Linux 上完成首画，再以 DSH 版本号创建新的插件合集，已有标签不会覆盖。ZIP 是单插件目录的归档，Git 安装要保留仓库顶层市场文件。DSH 的 tgz 通过 npm pack --ignore-scripts 生成并检查文件列表。不要运行 npm publish。

0.2.0 和 0.2.1 在 Windows x64 的独立用户目录中用 Windows PowerShell 5.1 验证了实际下载。另用测试夹具检查进程未继承处理器架构变量时的安装。Codex 的安装脚本从公开发行页下载并验证 Headless，Claude Code 和 DSH 复用同一份引擎。三套脚本均完成中文路径下的试画、改稿、冲突拒绝及 PNG、分层 PSD 和 MP4 导出。测试直接运行插件脚本，未覆盖模型选择技能或用户授权对话。

0.2.1 使用 PhotoMind v0.19.0 的正式附件。干净目录首次安装取得 Impasto 0.9.1。另一份目录里已有 0.9.0，安装时沿用原引擎，主动更新后三个客户端的脚本都找到了 0.9.1，原来的 0.9.0 仍可运行。

## 可选 MCP

仅在用户需要持久试画、结构化工具或客户端不方便运行 CLI 时配置。按[主程序安装文档](https://github.com/WanX609/PhotoMind/blob/main/docs/START.md)安装 mcp extra。在客户端的本地 stdio 配置中将 command 指向 impasto 的绝对路径，args 设为 `["mcp","--root","/absolute/art-folder"]`。只授权已存在的专用画作目录。提供给工具的工程路径相对该目录。关闭连接会丢失内存试稿。卸载插件时单独删除手工添加的服务器条目。无需监听网络端口。

## 验证记录与复测

Linux，PhotoMind fd15e1d，Impasto 0.9.0。激活单独安装了该引擎及 MCP extra 的环境后，从仓库根目录执行以下命令。工程、图片及视频均在临时目录内生成。

```sh
TEST_VIDEO=1 python tests/engine.py
python tests/mcp_smoke.py
```

不提供 TEST_VIDEO 则不执行视频导出。检查了中文与空格路径、PNG 像素、试画不落盘、真实改稿、过期基准退出 3 且修订不变、重开工程、PSD 文件头与非扁平回执、MP4 容器标识、MCP 初始化与默认八项工具的列举及 create/info 修订一致性。尚未用 Photoshop 验收图层或逐帧审片。

| 客户端 | Linux 本地实测 |
| --- | --- |
| Codex CLI 0.172.0-alpha.2 | 本地市场添加、安装、移除、重装、从安装缓存发现 CLI |
| Claude Code 2.1.353 | 本地市场验证及更新、安装、移除、重装、安装缓存发现、plugin validate --profile directory plugins/claude |
| DSH 0.3.0-rc.4 | tgz 安装、--dump-config、移除与重装，在真实 Cordis 和 SkillRegistry 中列出、读取、卸载技能 |

未验证有模型凭证的对话触发、跨版本远端更新或市场在线审核。PowerShell 脚本已在 Linux 做解析检查。Windows 工作流用模拟可执行文件测试参数传递，以下为 Windows x64 本机复测清单。

1. 全新用户安装桌面版，不设置变量，检查 discover.ps1 的 cli、version 和 desktop。用含空格与中文的便携包路径再测 PHOTOMIND_DESKTOP，确认没有调用其他安装。
2. 三个客户端分别发起实时新建，确认 watch=ready 后才收到首笔。拒绝启动权限，确认只留一份空稿。恢复权限，重新连接并在同一文件继续。
3. 使用受限保存目录，确认失败后只申请必要权限。人工接手后用旧修订提交，应拒绝写入。确认断开观看没有转移写入权。
4. 在新会话重开 .photomind 与 .impasto，检查图层、中文标签和导出文件。独立卸载各插件，确认原工程与另外两个客户端不受影响。

## Windows x64 验收记录

- 从 PhotoMind 的 fd15e1d 源码用 maturin build --release --locked 构建，在独立 Python 3.12 环境安装 wheel。激活环境后在插件仓库执行 `$env:TEST_VIDEO=1` 和 `python tests/engine.py`。使用 PATH 发现 impasto.exe。便携版测试另设 PHOTOMIND_DESKTOP，覆盖含中文和空格的目录及内置 Python 参数。
- Codex CLI 0.171.0 在独立 CODEX_HOME 从 GitHub 安装、移除、重装 0.1.0，另从本地市场安装 0.1.1、读取已有工程并卸载。Windows 上 Claude Code 仅模拟解包、发现和读写，DSH 测试覆盖技能提供器及解包后的 CLI 调用。
- 本地 PhotoMind 0.16.0 便携包确认 watch=ready 后首笔可见。独立 Windows 桌面运行主程序的 check_live.py、check_live.py --collaboration 和 check_handoff.py，覆盖停止、接手、重连、冲突、独立副本与视频解码。接手由程序自测触发。该便携包未公开发行，不能据此推断安装版首次启动或商店审核结果。
