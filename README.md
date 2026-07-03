# roy-loop

把模糊的开发需求变成「规划出任务书 → 按任务书施工 → 独立验收」两阶段受控循环的 agent skill。核心原则：**宁可停下来问，不要猜着做；没有证据就不算做完。**

适用于 Claude Code、Codex 等支持 Agent Skills（`SKILL.md`）格式的编码 agent；纯 Markdown 流程 + bash 脚本 + 文件状态，无其它依赖。

## 它做什么

- **规划（loop-plan）**：把需求问清楚，写成任务书——目标、不做什么、允许改动的范围、可验证的验收标准、带标签的步骤计划。`scripts/check-spec.sh` 机械检查不合格就不许开工。
- **施工（loop-implement）**：每一轮先过 6 项开工检查（STOP/PAUSE 开关、任务书过期、轮数、改动文件数、进展判定，`scripts/check-round.sh` 一键输出）；一步一提交一证据，证据必须四件套齐全（时间、命令、退出码、commit 号）加逐字原始输出。
- **终验 + 独立验收**：全部步骤完成后在最终 HEAD 重跑所有验收命令；验收由一个干净上下文的子 agent 执行，只凭四样原文材料（任务书、commit 明细、diff、证据台账）下结论——干活的不能给自己盖章。
- **随时可控**：`touch .roy-loop/STOP` 立即停，`touch .roy-loop/PAUSE` 干完手头一步停；可选的编辑前门禁钩子能把「任务书没就绪就改代码」变成物理拦截。

## 安装

要求：

- 已安装 `git`
- agent 能读取本地 `SKILL.md`
- 如需门禁脚本，agent 运行环境需要能执行 bash

### Claude Code

全局安装（所有项目可用）：

```bash
git clone https://github.com/RoyDust/roy-loop.git ~/.claude/skills/roy-loop
chmod +x ~/.claude/skills/roy-loop/scripts/*.sh ~/.claude/skills/roy-loop/hooks/*.sh
```

只装进某个项目：

```bash
git clone https://github.com/RoyDust/roy-loop.git <项目根>/.claude/skills/roy-loop
chmod +x <项目根>/.claude/skills/roy-loop/scripts/*.sh <项目根>/.claude/skills/roy-loop/hooks/*.sh
```

### Codex

安装到 Codex / agents skill 目录：

```bash
git clone https://github.com/RoyDust/roy-loop.git ~/.agents/skills/roy-loop
chmod +x ~/.agents/skills/roy-loop/scripts/*.sh ~/.agents/skills/roy-loop/hooks/*.sh
```

如果你的 Codex 配置使用 `~/.codex/skills`：

```bash
git clone https://github.com/RoyDust/roy-loop.git ~/.codex/skills/roy-loop
chmod +x ~/.codex/skills/roy-loop/scripts/*.sh ~/.codex/skills/roy-loop/hooks/*.sh
```

### 安装后验证

```bash
test -f ~/.claude/skills/roy-loop/SKILL.md || test -f ~/.agents/skills/roy-loop/SKILL.md || test -f ~/.codex/skills/roy-loop/SKILL.md
```

任选一个 agent 提示：

```text
使用 roy-loop 规划：做一个最小待办应用，只先产出任务书，不要实现。
```

预期行为：agent 会读取 `roy-loop`，先澄清目标/边界/验收标准，而不是直接开始写代码。

### 更新

```bash
cd ~/.claude/skills/roy-loop 2>/dev/null || cd ~/.agents/skills/roy-loop 2>/dev/null || cd ~/.codex/skills/roy-loop
git pull
chmod +x scripts/*.sh hooks/*.sh
```

### 卸载

```bash
rm -rf ~/.claude/skills/roy-loop ~/.agents/skills/roy-loop ~/.codex/skills/roy-loop
```

### 其它 agent

任何能读文件、能跑 shell 的 agent 都能执行本流程：把仓库放进它的技能目录，或直接让它读 `SKILL.md` 照做。跨 agent 的两处边界见下文。

### 可选：编辑前门禁（仅 Claude Code，强烈建议）

装上后「任务书没就绪就改产品代码」「STOP 出现后继续写」在工具层面直接被拦，不再依赖 agent 自觉；这也是信任等级升到 hands-off（放手）的硬条件。装法见 [hooks/README.md](hooks/README.md)。

## 使用

- 对 agent 说「用 roy-loop 规划：<你的需求>」进入规划，产出 `.roy-loop/runs/<日期>-<短名>/SPEC.md` 任务书。
- 任务书批准后说「执行 loop-implement」开始施工。
- 想停就 `touch .roy-loop/STOP`（立即）或 `touch .roy-loop/PAUSE`（干完手头一步）。
- 斜杠命令 `/loop-plan`、`/loop-implement` 的草稿在 [references/commands.md](references/commands.md)，不自动安装。

> **语言说明**：本 skill 为中文 skill，任务书须用中文章节名（与 `references/templates.md` 模板一致），`scripts/check-spec.sh` 依赖这些中文关键词；用英文章节名写的任务书会被判「不合格」。完整英文支持需要额外双语化脚本与模板，目前未做。

## 目录结构

```
SKILL.md                 入口与硬规则
references/
  loop-plan.md           规划流程与任务书规则
  loop-implement.md      施工流程、开工检查、终验、验收（含验收员标准话术）
  templates.md           .roy-loop/ 全部文件模板与脚手架清单
  trust-levels.md        三级信任（watch / normal / hands-off）
  commands.md            可选斜杠命令草稿
  example-weather-card-run.md  试运行示例
scripts/
  check-spec.sh          任务书机械检查（置 READY 前、开工前必跑）
  check-round.sh         每轮施工的开工检查（6 项一次输出）
hooks/
  pre-edit-gate.sh       编辑前门禁（Claude Code PreToolUse 钩子）
evals/                   8 条测试用例与初始文件
```

## 跨 agent 边界

- 流程文档、两个检查脚本、`.roy-loop/` 状态文件、STOP/PAUSE 开关：**全部 agent 通用**。
- `hooks/pre-edit-gate.sh` 只在 Claude Code 生效（PreToolUse 钩子机制）；没有等价拦截的环境不要使用 hands-off 等级。
- 「干净上下文子 agent 验收」需要运行时支持派子 agent（Claude Code / Codex 均支持）；不支持的环境走文档规定的退路：当场重跑全部验证命令。
