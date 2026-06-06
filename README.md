# Skills

个人常用 AI skills 集合，当前包含 Codex 和 Claude 都可以复用的 `SKILL.md` 风格技能。

## 包含的 Skills

- `draw-io`: draw.io 图表创建、编辑、检查，以及导出 PNG。
- `frontend-design`: 高质量前端界面设计与实现指导。
- `mcp-builder`: MCP Server 设计、实现、测试与评估指南。
- `skill-creator`: 创建、优化和评估新 skill 的工作流。
- `web-to-markdown`: 将网页转换为干净 Markdown，需显式点名使用。

## 快速安装

默认会把 `skills/` 下的所有 skill 安装到两个全局目录：

- Codex: `~/.codex/skills`
- Claude: `~/.claude/skills`

一键安装：

```sh
curl -fsSL https://raw.githubusercontent.com/liuyuxuan0723/skills/master/install.sh | bash
```

交互式选择要安装的 skill：

```sh
curl -fsSL https://raw.githubusercontent.com/liuyuxuan0723/skills/master/install.sh | bash -s -- --interactive
```

远程只安装到 Codex：

```sh
curl -fsSL https://raw.githubusercontent.com/liuyuxuan0723/skills/master/install.sh | bash -s -- --codex
```

远程只安装单个 skill：

```sh
curl -fsSL https://raw.githubusercontent.com/liuyuxuan0723/skills/master/install.sh | bash -s -- --skill mcp-builder
```

本地安装：

```sh
chmod +x install.sh
./install.sh
```

只安装到 Codex：

```sh
./install.sh --codex
```

只安装到 Claude：

```sh
./install.sh --claude
```

只安装单个 skill：

```sh
./install.sh --skill mcp-builder
```

交互式选择：

```sh
./install.sh --interactive
```

预览安装动作，不写入文件：

```sh
./install.sh --dry-run
```

如果目标目录里已有同名 skill，并且你希望先清空再复制：

```sh
./install.sh --clean
```

## Makefile

也可以使用 Makefile：

```sh
make install         # 安装到 Codex 和 Claude 全局 skills
make install-codex   # 只安装到 ~/.codex/skills
make install-claude  # 只安装到 ~/.claude/skills
```

保留原来的项目级 Claude 安装：

```sh
make install-project
```

## 自定义目录

`install.sh` 支持通过环境变量覆盖目录：

```sh
CODEX_SKILLS_DIR=/path/to/codex/skills ./install.sh --codex
CLAUDE_SKILLS_DIR=/path/to/claude/skills ./install.sh --claude
SKILLS_DIR=/path/to/skills ./install.sh
```

`curl | bash` 安装时，脚本会自动拉取这个仓库的临时副本。也可以覆盖仓库来源：

```sh
curl -fsSL https://raw.githubusercontent.com/liuyuxuan0723/skills/master/install.sh \
  | REPO_URL=https://github.com/liuyuxuan0723/skills.git REPO_BRANCH=master bash
```

## 目录结构

```text
.
├── install.sh
├── Makefile
├── README.md
└── skills/
    ├── draw-io/
    ├── frontend-design/
    ├── mcp-builder/
    ├── skill-creator/
    └── web-to-markdown/
```
