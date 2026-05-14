# Artifacts（产物契约）

本目录用于 Agent 间传递结构化结论，**禁止**仅用聊天摘要代替文件内容。

## 文件

| 文件 | 写入方 | 读取方 |
|------|--------|--------|
| `_analysis.md` | 分析 Agent | 实现 Agent、用户（确认节点） |
| `_verification.md` | 验证 Agent | 总控 JUDGE、实现 Agent（retry_fix） |

## 初始化

每轮新需求开始前，可删除两文件或由分析 Agent 覆盖写入。首跑无历史时，验证 Agent 仍应创建完整的 `_verification.md`。

## 模板位置

- 分析输出结构：见 `agents/analyzer-agent.md` 内「输出格式」。
- 验证输出结构：见 `agents/verifier-agent.md` 内「输出格式」。

状态行必须含以下之一（供总控解析）：`ARCHITECTURE_VIOLATION`、`AI_ONLY_VIOLATION`、`✅ 通过`、`❌ 失败`。
