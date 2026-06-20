# TODO

## 文件结构

| 文件 | 操作 | 职责 |
|------|------|------|
| `skills/code-reviewer/SKILL.md` | 新增 | 代码审查 skill 的完整指令文件，包含 YAML frontmatter、触发条件、工作流程和报告模板 |

## 任务列表

### 1. ✅ 创建 `skills/code-reviewer/SKILL.md` 技能文件

- 优先级: P0
- 依赖项: 无
- 涉及文件: `skills/code-reviewer/SKILL.md`
- 验收标准:
  - 文件存在于 `skills/code-reviewer/SKILL.md`
  - YAML frontmatter 包含 `name: code-reviewer`、`description`（中文）、`requires.bins: [git]`
  - 包含 "触发条件" 章节
  - 包含 "硬性约束" 章节（只报告不修复）
  - 包含 "输入参数" 章节（可选规划目录）
  - 包含完整的 9 步工作流程（步骤 0-8）
  - 包含审查报告模板（FIX / ASK / INFO 三级分类 + 风险分层摘要 + 测试变更分析 + 验收标准审计）
  - 包含 "语气" 规范和 "常见陷阱" 章节
  - 文件总行数不超过 400 行
- 风险/注意点:
  - SKILL.md 是纯指令文件，没有代码逻辑可运行测试，需要在实际项目中手动验证
  - 风险分层的判断规则需要足够具体，避免 LLM 在审查时做出模糊分类
  - 报告模板中的 markdown 表格嵌套在代码块中，注意 markdown 转义
- 信心评估: 5（原始 reviewer agent 提供完整参考，博客文章提供明确优化方向，hacker-news/llm-wiki 提供格式范例）
- 步骤:
  - [x] 创建 `skills/code-reviewer/` 目录
  - [x] 编写 YAML frontmatter：`name: code-reviewer`、`description` 用中文写明触发条件（如"代码审查"、"审查代码变更"、"review diff"、"git diff"）、`requires.bins: [git]`
  - [x] 编写 "# 代码审查" 标题和简介段落（中文）：说明 skill 的核心理念（风险分层、意图重建、测试优先，来自 Agentic Code Review）
  - [x] 编写 "触发条件" 章节（中文）：列出 4-5 个触发场景（用户要求审查代码变更、review diff、检查 PR、验收标准审计等）
  - [x] 编写 "硬性约束" 章节（中文）：只报告不修复、报告输出路径 `.opencode/plans/review-{YYYY-MM-DD}.md`、同日追加序号
  - [x] 编写 "输入参数" 章节（中文）：可选参数 `规划目录: {planName}`，说明有/无规划目录时的行为差异
  - [x] 编写 "步骤 0: 预检"（中文）：确认 git 仓库 → 获取分支名 → 判断是否主分支 → fetch 远程
  - [x] 编写 "步骤 1: 读取上下文"（中文）：读取 AGENTS.md（如存在）→ 读取规划文件（如提供）→ 获取 diff 和 stat → diff 为空时停止
  - [x] 编写 "步骤 2: 风险分层"（中文）：定义 SAFE/REVIEW/CRITICAL 三级分类规则，列出具体的文件类型和路径模式匹配规则（如 `.md`/`.yml` → SAFE，`src/auth/**`/`src/payment/**` → CRITICAL），要求输出风险分层摘要表格
  - [x] 编写 "步骤 3: 意图检查"（中文）：检查 commit message 是否描述变更意图 → 检查 PR description 或 planning files → 缺少意图标记为 ASK 级发现
  - [x] 编写 "步骤 4: 逐文件审查"（中文）：按风险等级差异化审查深度；SAFE 文件仅扫描明显问题；REVIEW 文件做标准 Bug 模式检查（竞争条件/nil 引用/边界错误/资源泄漏/错误吞没）+ 代码风格检查 + 测试覆盖检查；CRITICAL 文件额外检查安全模式和并发问题
  - [x] 编写 "步骤 5: 测试变更分析"（中文）：优先审查测试文件变更 → 检测 assertion 被放宽、expected 值被修改为匹配错误输出的模式 → 标记同时修改 5+ 个测试文件的 diff 为风险项
  - [x] 编写 "步骤 6: CI 门槛检查"（中文）：扫描 diff 中是否删除测试用例、跳过 lint 规则、降低覆盖率阈值、引入用户可控文本进入 LLM 调用（prompt injection）
  - [x] 编写 "步骤 7: 验收标准审计"（中文）：如提供规划目录，逐条检查 todo.md 验收标准，对照代码变更判断满足情况
  - [x] 编写 "步骤 8: 输出报告"（中文）：完整报告模板，包含头部元信息（分支/日期/文件数/规划参考）、风险分层摘要表、测试变更分析结果、FIX/ASK/INFO 三级发现表、验收标准审计表（如有）、统计汇总
  - [x] 编写 "语气" 章节（中文）：客观具体、引用文件和行号、不做泛泛评价、FIX 给修复建议、ASK 给至少 2 个选项
  - [x] 编写 "常见陷阱" 章节（中文）：列出 4-5 个常见陷阱（不修改代码、不跳过预检、大 diff 给出分批建议、风险分层要有具体依据而非笼统判断）

## 实现建议

- **参考原始 reviewer agent**：`https://github.com/sammyne/opencode-kit/blob/main/.opencode/agents/reviewer.md` 中的 步骤 0-4 工作流程和报告模板可直接复用，在此基础上增加 步骤 2（风险分层）、步骤 3（意图检查）、步骤 5（测试变更分析）、步骤 6（CI 检查）
- **参考 Agentic Code Review 文章**：Addy Osmani 博客中的核心原则 — "tier by risk, not by author"、"read the test changes more carefully than the code"、"treat CI as the wall that does not move" — 转化为 skill 中的具体审查步骤
- **格式参考**：`skills/hacker-news/SKILL.md` 和 `skills/llm-wiki/SKILL.md` 的 frontmatter 格式和章节组织方式
- **依赖声明参考**：`docs/nanobot-metadata.md` 中 `requires.bins` 字段的说明
