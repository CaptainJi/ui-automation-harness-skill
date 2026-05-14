# UI 自动化 Harness — 参考与占位符

## 仓库布局占位（默认）

在 `agents/analyzer-agent.md` 中下列路径为**占位符**，安装到业务仓库后请替换为真实路径：

| 占位 | 含义 |
|------|------|
| `tests/` | 测试根目录 |
| `services/` | 服务层 |
| `pages/` | 页面对象层 |
| `components/` | 组件封装层 |
| `best-practices/` | 本 skill 内最佳实践文档目录（可改为业务仓内路径） |

若业务仓为 `src/tests` 等，全局替换或在 analyzer 首段写明映射表。

## Artifact 路径

默认使用 skill 内相对路径：

- `artifacts/_analysis.md`
- `artifacts/_verification.md`

总控与子 Agent 必须使用**同一路径约定**（可改为业务仓 `docs/ui-harness/` 等，但三处 prompt 与总控须同步修改）。

## 与原文差异说明

- 原文 `spawn_agent` 为特定产品 API；本 skill 用「子会话 / Task / 单会话分角色」等价替换。
- 原文示例含 midsence / 千问 VL 等；视觉与模型配置留在**业务工程**内，不由 Skill 保存密钥。

## 测试命令占位

在 `agents/verifier-agent.md` 将示例 `pnpm test` / `npx vitest run` 替换为项目真实命令。
