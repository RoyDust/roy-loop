# 可选斜杠命令草稿

这些是草稿，skill 不会自动安装。要用的话，把下面代码块的内容存为本地命令文件（Claude Code 放 `~/.claude/commands/loop-plan.md` 和 `~/.claude/commands/loop-implement.md`；Codex 按其自定义提示词机制放置）。

## `/loop-plan <需求>`

````md
---
description: Roy Loop 规划：问清需求，写出能通过机械检查的任务书。
argument-hint: "<需求>"
---

调用 roy-loop skill，按其 references/loop-plan.md 执行规划。

需求：

```text
$ARGUMENTS
```

要求：

1. 先做共存检测（项目里有别的规范流程就先问用户走哪套）和脚手架检查。
2. 只做规划，不改产品代码。
3. 一次只问一个卡方向的问题，带推荐答案和影响说明；能查代码的不许问人。
4. 写 SPEC.md 后必须跑 scripts/check-spec.sh，不合格就修到合格。
5. READY: yes 需要三个条件：脚本合格 + 无未决「做什么」级问题 + 用户明确批准。
6. 结束时报告五件事（状态 / 改动 / 证据 / 待决事项 / 能否施工），并说明下一步能否 /loop-implement。
````

## `/loop-implement`

````md
---
description: Roy Loop 施工：执行就绪的任务书，一步一证据一提交，独立验收。
argument-hint: ""
---

调用 roy-loop skill，按其 references/loop-implement.md 执行施工。

要求：

1. 先过开工资格：.roy-loop/current 存在、SPEC.md 有 READY: yes、check-spec.sh 当场合格、信任等级允许。
2. 每一轮先过 6 项开工检查（STOP / PAUSE / 时间 / 轮数 / 改动文件数 / 进展），推荐直接跑 scripts/check-round.sh。
3. 一步一证据一提交；「需要人确认」的步骤停下等人，不替用户做决定。
4. 全部步骤完成后先做终验：在最终 HEAD 重跑全部验收命令并逐字记录，没有终验不得进入验收。
5. 验收由干净上下文的子 agent 执行，只给任务书、commit 明细、diff、证据台账四样原文材料；开不了子 agent 就当场重跑全部验证命令。
6. DONE 只能由验收环节设置。
7. 结束时报告五件事。
````
