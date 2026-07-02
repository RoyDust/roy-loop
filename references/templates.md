# 模板与脚手架

## 脚手架清单

**首次使用**（项目里还没有 `.roy-loop/`）：

1. `mkdir -p .roy-loop/runs`
2. 按下面的模板写 `config.yaml`、`trust.md`。
3. 项目 `.gitignore` 加一行 `.roy-loop/`（里面有问答记录和本机时间戳，不适合进仓库；任务完成后若任务书有留存价值，由用户决定复制到 `docs/` 归档）。

**每个新任务**：

1. 跑 `date -u +%Y-%m-%d` 得日期，建 `runs/<日期>-<短名>/`。
2. 按模板写 SPEC.md（`created_at` 立即跑 `date -u +%Y-%m-%dT%H:%M:%SZ` 填上）、STATUS.md、EVIDENCE.md、log.md。
3. 目录名（如 `2026-07-02-weather-card`）写进 `.roy-loop/current`。

**两个开关文件**（内容随意，存在即生效）：

- `.roy-loop/STOP`：立即停止。
- `.roy-loop/PAUSE`：干完手头这一步就暂停等人。

模板里的 `TBD` 是故意的占位符：`check-spec.sh` 禁止任务书残留任何 TBD，填完才可能合格。

## `.roy-loop/config.yaml`

```yaml
version: 2
trust_level: watch   # watch（观察）/ normal（正常）/ hands-off（放手），见 trust-levels.md

# 硬要求：这里不允许存在没有检查手段的限制。每项后面注明用什么命令检查。
defaults:
  max_rounds: 5              # 施工最多跑几轮。检查：对比 STATUS.md 的 ROUND
  max_attempts_per_step: 2   # 同一步失败后最多再试几次。检查：STATUS.md 的各步骤尝试次数
  max_run_hours: 4           # 从批准时刻起最长施工时长。检查：date -u 与 SPEC 的 approved_at 之差
  spec_valid_days: 7         # 任务书批准后几天内有效。检查：date -u 与 SPEC 的 expires_at 对比
  max_changed_files: 10      # 未经确认最多改动文件数。检查：git diff --name-only $BASE_COMMIT...HEAD 加 git status --short 合计
  max_subagents: 3           # 一次施工最多派几个子 agent。检查：自行计数并记入 log.md
```

## `.roy-loop/trust.md`

```md
# 信任等级记录

当前等级见 config.yaml 的 trust_level。等级含义和调级规则见 skill 的 references/trust-levels.md。

## 调级历史
（每次调级一条：时间 | 从什么到什么 | 谁决定的 | 理由）
- 2026-01-01T00:00:00Z | 初始化为 watch | —— | 新项目默认
```

## `runs/<日期>-<短名>/SPEC.md`（任务书）

```md
# 任务书：TBD

## 状态
READY: no
created_at: TBD
approved_at: —
expires_at: —

## 目标
TBD（一句话：做完后用户得到什么）

## 不做什么
- TBD（明确排除的事项，防止施工时「顺手」扩大范围）

## 允许改动的范围
- TBD（哪些目录/文件可以动；范围外一律先问）

## 验收标准
- [ ] AC-1：TBD
  - 验证方式：TBD（命令，或人工检查步骤）
  - 期望结果：TBD

## 问答记录
- 问题：TBD
  - 推荐答案：TBD
  - 用户决定：TBD
  - 影响：TBD

## 假设清单
- 无（没等到用户回答、自行采纳推荐答案的地方，原话记在这里）

## 步骤计划
- [ ] 步骤 1：TBD（可自动执行）
  - 前置依赖：无
  - 完成证据：TBD

## 预算
（本节可整节删除，删除则用 config.yaml 的默认值；写了就以这里为准）
max_rounds: 5
max_changed_files: 10
```

## `runs/<日期>-<短名>/STATUS.md`

```md
# 状态

STATE: PLANNING        # PLANNING / READY / WORKING / WAITING_FOR_HUMAN / DONE / BLOCKED
ROUND: 0
CURRENT_STEP: 无
BASE_COMMIT: 无         # 开工时填 git rev-parse HEAD 的结果，验收 diff 和改动文件数都从这里起算

## 各步骤尝试次数
- 步骤 1：0 次

## 等用户决定的事
- 无

## 上一轮有没有进展
- 无记录（进展 = 有验收标准从未过变通过，或失败原因和上轮不同）
```

## `runs/<日期>-<短名>/EVIDENCE.md`

```md
# 证据台账

（每条证据四件套：时间、命令、退出码、代码版本，外加逐字原始输出和对应的验收标准。缺任何一样按「证据不足」处理。格式见 loop-implement.md。）

## 终验
（全部步骤完成后，在最终 HEAD 重跑全部验收命令的记录；没有本节，验收员应判「证据不足」）
- 未终验

## 验收结论
（只有验收环节能写本节；每条验收标准一行：通过 / 证据不足 / 失败 + 一句理由）
- 未验收
```

## `runs/<日期>-<短名>/log.md`

```md
# 流水账

格式：时间 | 阶段 | 干了什么 | 结果 | 状态变化

- 2026-01-01T00:00:00Z | 规划 | 建立任务目录 | 完成 | 无 → PLANNING
```
