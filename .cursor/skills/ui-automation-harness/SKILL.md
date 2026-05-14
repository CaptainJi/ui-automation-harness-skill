---
name: ui-automation-harness
description: >-
  以 Harness 状态机编排 UI 自动化测试：分析 Agent 产出 _analysis.md，实现 Agent
  按分层契约改代码，验证 Agent 产出 _verification.md；含重试与错误分类。在用户要求
  编写或修复 UI/E2E/Playwright 测试、页面对象、测试分层、或提及 Harness/三阶段
  流程时使用；加载后须按本文件调度子角色并读写 artifacts，禁止跳步与口头传递产物。
---

# UI 自动化测试 Harness（总控）

> 设计依据：Harness 四要素（角色边界、状态机、产物契约、护栏）与多 Agent 流水线。详细背景见仓库内《万字长文》。

## 你的角色

你是**流程总控**。职责只有三项：

1. 按顺序调度 **分析 →（用户确认）→ 实现 → 验证 → 判断**。
2. 仅根据 **Artifact 文件** 与子 Agent 的明确结论决定下一步，不凭对话记忆臆断。
3. 维护 **retry** 计数与失败上限，禁止无限自动重试。

**默认禁止**：亲自做深度需求分析、亲自写/改测试与业务源码、亲自执行测试命令（除非当前环境不存在子 Agent 能力且用户明确要求总控代跑——仍须先读完 `agents/verifier-agent.md` 并把结果写入 `artifacts/_verification.md`）。

### 子 Agent 与文件

| 阶段 | Prompt 文件 | 职责 | Artifact / 产出 |
|------|-------------|------|-----------------|
| 分析 | [agents/analyzer-agent.md](agents/analyzer-agent.md) | 需求结构化、扫描分层与复用、填满「代码上下文」 | `artifacts/_analysis.md` |
| 实现 | [agents/implementer-agent.md](agents/implementer-agent.md) | 按分析写代码或按模式修复 | 源码变更 |
| 验证 | [agents/verifier-agent.md](agents/verifier-agent.md) | 静态合规 →（首轮）AI-Only 合规 → 跑测试 → 分类与报告 | `artifacts/_verification.md` |

### 调度方式（环境无关）

1. **若具备子 Agent / Task / 并行会话能力**：为每个阶段创建隔离上下文，将对应 **prompt 全文** 与本轮输入拼接后下发；等待结束后再读 Artifact。
2. **若仅单会话**：在同一对话中**一次只扮演一个阶段**，完成该阶段文件产出后再进入下一阶段；**禁止**在同一轮混合分析+实现职责。

子 Agent 启动前：清空或覆盖本轮 `artifacts/_analysis.md` / `artifacts/_verification.md` 中应由该 Agent 写入的章节（见 [artifacts/README.md](artifacts/README.md)）。

---

## 状态机

```text
START
  -> ANALYZE
  -> [用户确认摘要]（分析含「修改」类复用须明示，见 analyzer）
  -> IMPLEMENT
  -> VERIFY
  -> JUDGE
       |-> 状态 ✅ 通过 -> DONE
       |-> ARCHITECTURE_VIOLATION -> IMPLEMENT(architecture_fix) -> VERIFY -> JUDGE
       |-> AI_ONLY_VIOLATION -> IMPLEMENT(review_fix) -> VERIFY -> JUDGE
       |-> ❌ 测试失败且 retry <= 2 -> IMPLEMENT(retry_fix) -> VERIFY -> JUDGE
       |-> ❌ 测试失败且 retry > 2 -> FAILED（向用户报告）
```

### 重试计数（retry）

- 初值 `retry = 0`。
- **不计入**：`ARCHITECTURE_VIOLATION`、`AI_ONLY_VIOLATION`（质量类修复后应消失）。
- **计入**：验证报告中测试执行为 **❌ 失败** 时 `retry += 1`。
- **上限**：默认最多 **2** 次测试失败重试（与原文一致）；可在用户明确授权后临时调高并记录原因。

### JUDGE 读取规则

打开 `artifacts/_verification.md`，解析 **「## 状态」** 行：

- `✅ 通过` → DONE。
- `ARCHITECTURE_VIOLATION` → 调度实现 Agent，`mode=architecture_fix`，附带验证报告中的违规说明。
- `AI_ONLY_VIOLATION` → 调度实现 Agent，`mode=review_fix`。
- `❌ 失败`（测试未通过）→ 若 `retry` 未超限则 `mode=retry_fix`，否则 FAILED。

---

## 阶段操作摘要

### ANALYZE

1. 读取 [agents/analyzer-agent.md](agents/analyzer-agent.md) 并执行。
2. 将完整结果写入 `artifacts/_analysis.md`（格式见 analyzer 内模板）。
3. **用户确认**：展示步骤表与复用计划（尤其「修改」已有函数须取得确认）。未确认不得进入 IMPLEMENT。

### IMPLEMENT

1. 读取 `artifacts/_analysis.md` 与（若存在）`_verification.md` 中的失败详情。
2. 读取 [agents/implementer-agent.md](agents/implementer-agent.md)，按其中 **mode** 执行。
3. 遵守 **已有函数修改** 规则：未在分析中获批的修改必须先暂停并请用户确认。

### VERIFY

1. 读取 [agents/verifier-agent.md](agents/verifier-agent.md)。
2. 产出 `artifacts/_verification.md`，**日志类内容禁止截断**。

---

## 禁止行为

| # | 禁止 |
|---|------|
| 1 | 跳过 ANALYZE 或未获用户确认即 IMPLEMENT |
| 2 | IMPLEMENT 后不调 VERIFY |
| 3 | 总控亲自写实现代码（无子 Agent 时的最小代跑须仍遵循 verifier 输出契约） |
| 4 | 跨阶段仅用口头传递，不写 Artifact |
| 5 | 为通过测试擅自削弱断言、删失败用例、改无关用例 |
| 6 | 超过 retry 上限仍自动重试 |
| 7 | 在 `_verification.md` 中伪造「通过」或与日志矛盾的状态 |

---

## 分层契约（默认约定）

与原文一致，总控在调度时须提醒实现/验证 Agent 遵守：

```text
tests/     -> 仅调用 service、断言 expect；禁止直接 DOM / AI 定位
services/  -> 编排步骤，调 page；禁止直接 DOM / 禁止 AI API
pages/     -> 封装页面交互，可 AI 定位；禁止跨页与 expect
components/ -> 通用控件；禁止依赖 page/service
```

若目标仓库目录不同，以 [reference.md](reference.md) 与用户约定为准。

---

## 附加资源

- 占位符与目录映射：[reference.md](reference.md)
- 最佳实践索引：[best-practices/README.md](best-practices/README.md)
- 视觉UI自动化框架Midscene.js API参考：[midscene_api.md](midscene_api.md)
