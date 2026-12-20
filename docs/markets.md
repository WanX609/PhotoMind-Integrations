# 插件市场投稿指南

当前只准备本地插件和审核材料。所有发布、上传、添加公开索引及提交目录操作都需要另行授权。

## 通用准备

1. 确认维护者有权使用 PhotoMind 品牌。核查 MIT 许可、原创图标、上游引擎独立授权及所有新增资源出处。未复制其他市场插件的实现或引擎。
2. 按平台单独更新版本、变更说明和兼容范围。在干净账户按两份 README 复测安装、升级、回退、卸载，完成[本机清单](development.md)。记录可复现的测试命令、提交 SHA 和归档校验和。
3. 准备中英文简介、真实截图、示例请求、支持渠道、维护者身份及隐私说明。说明需要本地命令、画作读写、可选桌面启动和独立安装的 PhotoMind。说明客户端可能把预览发送给模型，插件本身不收集遥测。审核前核实最新政策和提交入口。
4. 仅提交单个平台的自包含目录或指定仓库路径。审核人员应能检查脚本，复现拒绝权限、冲突保护和删除步骤。若需撤回，先停止目录分发，再提供已验证的历史提交，避免影响画作。

## Codex

参考 [OpenAI 官方示例](https://github.com/openai/plugins) 中的 GitHub、Figma 插件、[市场清单](https://github.com/openai/plugins/blob/main/.agents/plugins/marketplace.json)及 [Codex 插件文档](https://developers.openai.com/codex/plugins/)。本项目只需要 skills 和图标。用根清单添加测试来源，安装 photomind@photomind-tools 后检查缓存及图标。用新版稳定客户端再测一次。自托管 Git 来源可以独立分发。官方精选目录的开放投稿入口尚未核实，届时按 OpenAI 官网或账号实际提供的提交流程填写仓库、插件子目录 plugins/codex、版本和审核材料。不要把自己添加 Git 来源视为官方收录。

## Claude Code

按 [Anthropic 官方仓库说明](https://github.com/anthropics/claude-plugins-official#contributing)及[清单规范](https://code.claude.com/docs/en/plugins-reference)检查。执行 `claude plugin validate .` 与 `claude plugin validate --profile directory plugins/claude`。保留根 README 和 512 像素 PNG。授权投稿后从 [Claude Directory 管理页](https://claude.ai/directory/manage) 选择相应插件类型，按表单提交仓库、plugins/claude 路径、权限、描述和支持信息。无需对官方插件仓库开 PR。首次保存前核对图标。命令行校验只覆盖部分目录规则，仍需安全和政策审核。

## DeepSeek Harness

遵循[官方打包教程](https://github.com/deepseek-ai/deepseek-harness/blob/master/docs/user/develop/basic/publish.md)、[Skills 服务](https://github.com/deepseek-ai/deepseek-harness/blob/master/docs/subsystems/skills.md)和[插件索引规范](https://github.com/deepseek-ai/deepseek-harness/blob/master/docs/user/guide/plugin-market.md)。参考内置 skill-office 的目录摘要、资源基址和按需加载机制。先用 tgz 在干净 profile 中验证安装、配置合成和卸载。

当前版本提供实验性 Custom plugin indexes，默认不附带索引。获得授权后，可向目标索引维护者提交 format 1 条目，填写 dsh-plugin-photomind、双语描述、图标、version、真实 publishTimestamp、engines.dsh。Git 来源填写 type=git、HTTPS 仓库 URL、完整提交 SHA、path=plugins/dsh。也可在另行批准并核实包名权属后采用 npm 来源。索引用 HTTPS 静态托管，确认无重定向，在 Discover 添加测试索引并核实安装确认页的来源与提交。GitHub 的 dsh-plugin 主题仅帮助发现。
