# UI 自动化 Harness Skill 安装指南

本仓库提供基于 [Harness 多 Agent 理念](万字长文_如何用_harness_的理念设计一个_AI_驱动的_UI_自动化工程.md) 的 **UI 自动化测试 Skill**：总控状态机 + 分析 / 实现 / 验证 三角色 + Artifact 文件契约。各 AI 编码工具只需将技能目录复制到对应「技能加载路径」即可使用。

技能源码根目录（请整体复制，保留子目录 `agents/`、`artifacts/`、`best-practices/`）：

```text
.cursor/skills/ui-automation-harness/
```

---

## 环境依赖（运行 UI 测试的工程侧）

本 Skill 描述的是 **工作流与分层约束**；实际跑通测试仍需目标仓库具备典型 UI 自动化栈（按你项目调整版本）：

| 依赖 | 说明 |
|------|------|
| **Node.js** | 建议 LTS（≥ 18） |
| **包管理器** | `npm` / `pnpm` / `yarn` 之一 |
| **浏览器自动化** | 例如 [Playwright](https://playwright.dev/)：`npx playwright install` 安装浏览器 |
| **测试运行器** | 例如 Vitest / Jest，与 Playwright 或你选用的驱动集成 |
| **多模态 / 视觉 UI**（可选） | 若使用 AI 视觉定位（如文中 midsence 类方案），需在项目中配置模型 API 与凭证，**勿**将密钥写入 Skill |

在目标业务仓库中完成依赖安装后，再安装本 Skill，由 Agent 按 `SKILL.md` 调度三阶段流程。

---

## 一键安装（推荐）

在**本仓库根目录**执行（需 `bash`，会复制整个技能目录到各目标；已存在则先备份再覆盖）：

```bash
bash scripts/install-ui-automation-harness-skill.sh
```

默认行为：

- 安装到当前用户的 **Cursor** 个人技能：`~/.cursor/skills/ui-automation-harness`
- 安装到当前用户的 **Claude Code** 个人技能：`~/.claude/skills/ui-automation-harness`
- 安装到当前用户的 **OpenClaw** 共享技能：`~/.openclaw/skills/ui-automation-harness`

可通过环境变量关闭某项或指定 OpenClaw 工作区技能路径，例如：

```bash
INSTALL_CURSOR=0 INSTALL_CLAUDE=0 OPENCLAW_WORKSPACE_SKILLS="$HOME/my-workspace/skills" \
  bash scripts/install-ui-automation-harness-skill.sh
```

变量说明：

| 变量 | 默认 | 含义 |
|------|------|------|
| `INSTALL_CURSOR` | `1` | 是否写入 `~/.cursor/skills/` |
| `INSTALL_CLAUDE` | `1` | 是否写入 `~/.claude/skills/` |
| `INSTALL_OPENCLAW_USER` | `1` | 是否写入 `~/.openclaw/skills/` |
| `OPENCLAW_WORKSPACE_SKILLS` | 空 | 若设置，则**额外**复制到该目录（工作区级，OpenClaw 优先级更高） |

**项目内共享（提交到 Git）**：直接将本仓库中的 `.cursor/skills/ui-automation-harness/` 原样纳入你的业务仓库，团队成员用 Cursor 打开该仓库即可加载项目技能；Claude Code 则使用业务仓库下的 `.claude/skills/ui-automation-harness/`（可复制同一份目录）。

---

## 分工具手动安装

### Cursor

- **项目级**（推荐团队共享）：把 `ui-automation-harness` 目录放到业务仓库的 `.cursor/skills/ui-automation-harness/`。
- **用户级**：复制到 `~/.cursor/skills/ui-automation-harness/`。

每个技能为独立文件夹，内含 `SKILL.md`。详见 Cursor 文档「Agent Skills」。

### Claude Code

- **项目级**：`<你的仓库>/.claude/skills/ui-automation-harness/`
- **用户级**：`~/.claude/skills/ui-automation-harness/`

目录内需包含 `SKILL.md` 及本仓库随附的 `agents/` 等子目录。安装后重启会话或按 Claude Code 文档刷新技能。

### OpenClaw

OpenClaw 与 Cursor 类似：技能为带 `SKILL.md` 的目录。常见位置（优先级从高到低含工作区配置，以你本机 [OpenClaw Skills 文档](https://docs.openclaw.ai/tools/skills) 为准）：

- 工作区：`<workspace>/skills/ui-automation-harness/`
- 用户共享：`~/.openclaw/skills/ui-automation-harness/`

复制后执行 `openclaw skills list` 验证；必要时 `openclaw gateway restart` 或新开会话 `/new`。

### Codex 与其他 CLI

OpenAI Codex 及同类工具若无统一「技能目录」，建议：

1. 将 `ui-automation-harness` 整目录放入业务仓库的 `docs/agent-skills/ui-automation-harness/`，并在团队 README 中写明：**执行 UI 测试相关任务时，请读取该目录下 `SKILL.md` 作为总控**；或  
2. 使用符号链接指向本仓库技能目录，避免重复维护。

---

## 使用前配置（必读）

1. **路径占位符**：在 `agents/analyzer-agent.md` 等处将 `tests/`、`pages/`、`services/`、`components/`、`best-practices/` 换成你仓库的真实目录（或与 `reference.md` 中「仓库布局约定」一致）。
2. **最佳实践目录**：在 `best-practices/` 下按模块补充 `.md`（分析 Agent 会按关键词选读）；至少保留 `best-practices/README.md` 索引。
3. **Artifact**：分析前清空或归档 `artifacts/_analysis.md`、`artifacts/_verification.md`，由 Agent 按契约重写。模板见 `artifacts/README.md`。
4. **测试命令**：在 `agents/verifier-agent.md` 中把「运行测试」示例命令改为你项目真实命令（如 `pnpm test`、`npx vitest run ...`）。

---

## 触发方式（示例）

自然语言描述步骤或参考现有用例，例如：

```text
请按 ui-automation-harness 技能：为「进入列表 → 搜索 xxx → 断言结果」编写 UI 自动化测试。
```

主 Agent 应加载 `SKILL.md`，按状态机调度分析 →（用户确认）→ 实现 → 验证 → 判断。

---

## 文档索引

| 文件 | 作用 |
|------|------|
| `万字长文_如何用_harness_的理念设计一个_AI_驱动的_UI_自动化工程.md` | 设计理念与原文详解 |
| `.cursor/skills/ui-automation-harness/SKILL.md` | Harness 总控（状态机 + 护栏） |
| `.cursor/skills/ui-automation-harness/agents/*.md` | 三个子 Agent 提示词 |
| `.cursor/skills/ui-automation-harness/reference.md` | 扩展说明与占位符约定 |
| `scripts/install-ui-automation-harness-skill.sh` | 可选安装脚本 |
