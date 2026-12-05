# skills

个人 Agent skills 仓库与一键安装脚本，将自建 skill 和第三方 skill 仓库统一同步到 `~/.agents/repo/`，并通过相对软链挂载到 `~/.agents/skills/`。

## 包含内容

- 自建 skills（位于 `skills/`）：
  - `arch-blueprint`（需求访谈、深模块划分与可演进目录蓝图；依赖 `mattpocock-skills` 中的 `grilling`、`domain-modeling`、`codebase-design`）
  - `arch-dojo`（架构划分刻意练习道场；依赖 `mattpocock-skills` 中的 `codebase-design`）
  - `implement-with`（通过指定模型的独立子 agent 镜像执行 `implement`，支持直接传入 ticket 或交接当前讨论，由主会话编排 `code-review` 与修复并保留主会话供复盘；依赖 `mattpocock-skills` 中的 `tdd`、`code-review`）
  - `mcp-deepwiki`（依赖本机 Node.js / `npx`）
- 自动同步的第三方仓库：
  - `mattpocock/skills`（挂载 `engineering`、`productivity`）

## 新环境一键安装 / 日常更新

直接执行（默认通过 HTTPS 克隆仓库，无需提前配 SSH key；脚本依赖 bash 特性，请用 `bash` 而不是 `sh`）：

```bash
curl -fsSL https://raw.githubusercontent.com/lvguanjun/skills/main/install.sh | bash
```

重复执行脚本会对其中的仓库执行 `git pull --ff-only` 并刷新软链；如果 `~/.agents/skills/` 下已存在同名的真实目录，脚本会先将其备份到 `~/.agents/.backup/<timestamp>/` 再创建软链。

## 扩展技能

- **新增自建 skill**：放到 `skills/<skill-name>/SKILL.md` 并推送，再执行一次 `install.sh` 即可自动链接。
- **新增第三方仓库**：在 `install.sh` 的 `main` 中增加 `sync_repo` 与 `link_skill` 调用。

## 环境要求

- `git`
- Node.js / `npx`（仅 `mcp-deepwiki` 需要）
