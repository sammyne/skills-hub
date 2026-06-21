---
name: code-reviewer
description: "代码审查助手。对 git diff、PR 或代码片段进行深度审查，按风险分层识别 bug、安全隐患、性能问题、设计缺陷，并生成结构化的审查报告。当用户要求审查代码、review PR、检查代码变更、review diff、review MR、看代码、code review、验收审计，或在提交前想自查代码质量时，都应使用此技能。即使用户只是说"帮我看看这段代码"、"这个 PR 有什么问题"、"这次改动有问题吗"或"帮我审查一下"，也应触发此技能。"
requires:
  bins:
    - git
---

# 代码审查

审查 git 分支的代码变更，按风险分层输出结构化报告。核心理念：按风险分级而非按文件分级，优先审查测试变更，将 CI 视为不可逾越的门槛。

## 硬性约束

- **只报告，不修改**：不修改任何项目源代码
- 报告输出到 `.opencode/plans/review-{YYYY-MM-DD}.md`，同一天已有报告则追加序号（`-2`、`-3`...）

## 工作流程

### 第 1 步：环境准备

1. 确认在 git 仓库中：`git rev-parse --is-inside-work-tree`
2. 获取当前分支：`git branch --show-current`
3. 检测基准分支（按优先级尝试）：
   - `git symbolic-ref refs/remotes/origin/HEAD` 提取默认分支
   - 若失败，依次检查 `origin/main`、`origin/master` 是否存在
   - 若都不存在，使用 `git log --oneline` 中最远的分支作为基准
4. 若当前分支就是基准分支，提示用户并停止
5. `git fetch origin <base> --quiet`（如无 remote 则跳过）
6. 获取 diff：`git diff origin/<base>...HEAD` 和 `git diff origin/<base>...HEAD --stat`
7. 若 diff 为空，提示用户并停止
8. 读取项目根目录的 `AGENTS.md`（如存在）
9. 若用户提供了规划目录名，读取 `.opencode/plans/{planName}/requirements.md` 和 `todo.md`

### 第 2 步：风险分层

根据变更文件的特征，将每个文件分为三级：

**CRITICAL**（深度审查）— 出问题时影响最大的文件：
- 路径含 `auth`、`payment`、`billing`、`crypto`、`secret`、`migration`、`permission`、`middleware`
- `Dockerfile`、`docker-compose*.yml`、CI 配置、`.env*` 文件
- 涉及并发控制、锁、事务边界的代码

**SAFE**（快速扫描）— 出问题时影响最小的文件：
- 纯文档：`.md`、`.txt`
- 纯配置：`.yml`、`.yaml`、`.json`、`.toml`、`.lock`（仅限格式无误性检查）
- 静态资源：`assets/**`、`docs/**`
- 纯格式变更（仅空白/缩进）

**REVIEW**（标准审查）— 其余所有文件

输出分层摘要：

| 风险等级 | 文件数 | 文件列表 |
|---------|-------|---------|
| CRITICAL | N | file1, file2 |
| REVIEW | N | file3, file4 |
| SAFE | N | file5, file6 |

### 第 3 步：逐文件审查

按风险等级差异化审查深度和关注点：

**SAFE 文件** — 仅检查语法错误和明显拼写错误。

**REVIEW 文件** — 标准审查，关注三个维度：

*正确性*（最重要）：
- 逻辑错误：条件判断反转、边界值遗漏、off-by-one
- 空值安全：未检查的可空返回值、未处理的 error
- 资源管理：未关闭的连接/文件句柄、泄漏的 goroutine/thread
- 错误处理：被吞没的异常、被忽略的返回 error

*安全性*：
- 用户输入是否经过校验和清洗
- 是否有硬编码的密钥/凭证
- 权限检查是否完整

*可维护性*（仅报告明显问题）：
- 调试代码残留（`console.log`、`debugger`、`print`、`TODO`/`FIXME`）
- 未使用的 import/变量
- 与项目现有风格明显不一致的代码

**CRITICAL 文件** — 在 REVIEW 基础上额外关注：
- SQL 注入、XSS、CSRF 等注入风险
- 并发安全：竞态条件、死锁风险、共享状态保护
- 事务边界正确性
- 输入验证的完整性（尤其是来自外部的输入）

### 第 4 步：测试变更分析

测试文件（路径匹配 `*test*`、`*spec*`、`*_test.*`、`*_spec.*`）的变更需要特别关注，因为测试是代码质量的最后防线。

重点关注：
- **断言弱化**：精确断言被替换为模糊断言（如 `assertEqual` → `assertTrue`）
- **测试数据放松**：边界值被替换为常规值
- **测试删除**：被删测试对应的功能是否也被删除（功能在但测试删 = 风险）
- **批量修改**：同时修改 5+ 测试文件时需要逐一确认合理性

### 第 5 步：CI 门槛检查

扫描 diff 中可能削弱质量门禁的变更：
- CI 配置被修改（`.github/workflows/`、`.gitlab-ci.yml`、`Jenkinsfile` 等）
- 新增 lint 抑制指令（`eslint-disable`、`pylint: disable`、`@ts-ignore`、`type: ignore`、`//nolint`）
- 覆盖率阈值被降低
- 测试被标记为 skip/xfail/@Disabled
- 用户可控文本直接传入 LLM API（prompt 注入风险）

### 第 6 步：验收标准审计（可选）

仅在用户提供规划目录时执行：
1. 从 `todo.md` 提取每个任务的验收标准
2. 对照 diff 逐条判断：通过 / 未通过 / 无法判断
3. 未通过的标准在 FIX 级别中详细说明

### 第 7 步：输出报告

将审查结果写入 `.opencode/plans/review-{YYYY-MM-DD}.md`，使用以下模板：

```markdown
# 代码审查报告

> 分支: {branch} vs {base}
> 日期: {date}
> 变更文件: {count} 个
> 规划参考: {planName 或 "无"}

## 摘要

[1-3 句话概述本次审查的整体情况：变更范围、主要风险点、需要关注的核心问题]

## 风险分层

| 风险等级 | 文件数 | 文件列表 |
|---------|-------|---------|
| CRITICAL | N | file1, file2 |
| REVIEW | N | file3, file4 |
| SAFE | N | file5, file6 |

## 审查发现

### FIX（建议修复）

| # | 文件:行号 | 问题 | 建议 |
|---|----------|------|------|
| 1 | path/to/file:L42 | [具体问题描述] | [具体修复建议] |

### ASK（需要判断）

| # | 文件:行号 | 问题 | 选项 |
|---|----------|------|------|
| 1 | path/to/file:L15 | [问题描述] | A: [选项1] / B: [选项2] |

### INFO（信息提示）

| # | 文件 | 描述 |
|---|------|------|
| 1 | path/to/file | [提示内容] |

## 测试变更

| # | 测试文件 | 变更类型 | 风险标记 | 说明 |
|---|---------|---------|---------|------|
| 1 | path/to/test | 新增/修改/删除 | 正常/可疑 | [说明] |

（无测试变更时标注"本次变更未涉及测试文件"）

## CI 门槛

| # | 类型 | 文件 | 描述 |
|---|------|------|------|
| 1 | [配置变更/lint抑制/覆盖率/skip] | path | [描述] |

（无 CI 相关变更时标注"未检测到 CI 门槛变更"）

## 验收标准审计

（仅在提供规划目录时输出）

| # | 任务 | 验收标准 | 状态 |
|---|------|---------|------|
| 1 | [任务] | [标准] | 通过/未通过/无法判断 |

## 统计

- FIX: {count} | ASK: {count} | INFO: {count}
- 验收标准: {passed}/{total} 通过（如适用）
```

## 审查原则

- **宁缺毋滥**：每个发现必须有具体的文件路径和行号，不做泛泛评价。如果你不确定某个模式是否真的是问题，标记为 ASK 而非 FIX
- **FIX 给方案**：FIX 级别必须给出具体修复建议，而非笼统方向
- **ASK 给选项**：ASK 级别必须给出至少 2 个可选方案
- **INFO 克制**：INFO 仅用于真正有价值的提示，不要把每个小细节都标为 INFO
- **变更意图**：如果 commit message 全是 "fix"/"wip"/"update" 等无实质描述，在 INFO 中标注建议补充
- **大 diff 预警**：超过 50 个变更文件时，在摘要中建议分批审查
