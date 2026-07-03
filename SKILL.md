---
name: roy-loop
description: Use when the user explicitly asks for roy-loop, loop-plan, loop-implement, a spec-then-build workflow, or a bounded implementation run with acceptance evidence and stop controls. Do not trigger merely because a request seems vague.
---

# Roy Loop

把一句模糊的开发需求变成两步走：

- **规划（loop-plan）**：把需求问清楚，写成一份任务书（SPEC.md）——写明要做什么、不做什么、做到什么程度算完、用什么办法证明做完了。
- **施工（loop-implement）**：严格按任务书干活，每完成一小步就留证据，最后由没参与干活的验收员对照任务书逐条验收。

两条底线贯穿始终：**宁可停下来问，不要猜着做；没有证据就不算做完。**

## 硬规则

- 所有状态放在项目的 `.roy-loop/` 里；每个任务一个目录 `runs/<日期>-<短名>/`，永不覆盖历史。
- 触发本 skill 时，先看项目里有没有别的规范流程（如 `openspec/` 目录）；有就先问用户走哪套，不许双写两份规格。
- 规划阶段不许改产品代码。
- 施工前必须满足：当前任务 SPEC.md 里有 `READY: yes`，且 `scripts/check-spec.sh` 当场跑一遍合格。
- 每一轮施工开始前，先过开工检查（STOP/PAUSE 文件、时间、轮数、改动文件数、进展）。
- 证据必须是四件套：命令 + 逐字原始输出 + 时间 + commit 号。缺任何一样按「证据不足」处理。
- 全部步骤完成后必须做终验：在最终 HEAD 重跑所有验收命令并逐字记录，没有终验不得进入验收。
- 干活的不能给自己验收：验收由干净上下文的子 agent 执行，只给它任务书、commit 明细、diff、证据台账四样原文材料（四项须完整放进给子 agent 的 prompt / 消息正文，fork 子 agent 读不到你的上下文，也别让它自己读文件）；开不了子 agent 就当场重跑全部验证命令。
- `DONE` 只能由验收环节设置。
- 预算数字只有一个优先级规则：任务书里写了就用任务书的，没写就用 `config.yaml` 的默认值。
- 本 skill 为中文 skill：任务书章节名须与 `templates.md` 中文模板一致，`check-spec.sh` 依赖这些中文关键词；英文章节名的任务书会被判「不合格」。

## 快速开始

1. `.roy-loop/` 不存在 → 按 `references/templates.md` 的脚手架清单搭建。
2. 规划照 `references/loop-plan.md` 执行。
3. 施工照 `references/loop-implement.md` 执行。
4. 信任等级照 `references/trust-levels.md` 判断。
5. 用户要斜杠命令 → 用 `references/commands.md` 的草稿。

## 状态（只有 6 个）

`PLANNING` / `READY` / `WORKING` / `WAITING_FOR_HUMAN` / `DONE` / `BLOCKED`

验收结论（通过 / 证据不足 / 失败）只出现在 EVIDENCE.md 里，是对单条验收标准的判断，不是任务状态。

## 停下来时的报告（固定五件事）

1. 当前状态。
2. 改了哪些文件。
3. 有哪些证据。
4. 有没有等用户决定的事。
5. 下一步是否允许继续施工。

## 参考文件

- `references/loop-plan.md`：规划流程和任务书规则。
- `references/loop-implement.md`：施工流程、开工检查、验收。
- `references/templates.md`：`.roy-loop/` 全部文件模板和脚手架清单。
- `references/trust-levels.md`：三级信任等级。
- `references/commands.md`：可选斜杠命令草稿。
- `references/example-weather-card-run.md`：试运行示例。
- `scripts/check-spec.sh`：任务书机械检查。
- `scripts/check-round.sh`：每轮施工的开工检查（6 项一次输出）。
- `hooks/`：编辑前门禁（可选安装，见 `hooks/README.md`）。
