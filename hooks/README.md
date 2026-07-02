# 编辑前门禁（可选安装）

`pre-edit-gate.sh` 是给 Claude Code 用的 PreToolUse 钩子。装上后，两种最危险的行为从「skill 说不许」变成「物理上做不到」：

- `.roy-loop/STOP` 出现后还在改文件；
- 任务书没有 `READY: yes` 就改产品代码（顺带把「规划阶段不许改产品代码」也变成硬约束——规划期 current 已存在而 READY 还是 no，改产品代码会被直接拦下）。

这也是信任等级升到 `hands-off` 的硬条件：没有物理拦截的「放手」等于裸奔。

## 拦截逻辑

1. `.roy-loop/current` 不存在（当前不在 roy-loop 任务里）→ 放行，不干预日常工作。
2. 写入目标在 `.roy-loop/` 目录内 → 放行（规划要写任务书本身）。
3. `.roy-loop/STOP` 存在 → 拦截。
4. 当前任务的 SPEC.md 没有 `READY: yes` → 拦截。

退出码 0 = 放行；退出码 2 = 拦截，stderr 的说明会反馈给 agent。

## Claude Code 装法

在项目 `.claude/settings.json` 或全局 `~/.claude/settings.json` 里加：

```json
{
  "hooks": {
    "PreToolUse": [
      {
        "matcher": "Edit|Write|NotebookEdit",
        "hooks": [
          {
            "type": "command",
            "command": "bash ~/.claude/skills/roy-loop/hooks/pre-edit-gate.sh"
          }
        ]
      }
    ]
  }
}
```

路径按实际安装位置调整。钩子运行时 Claude Code 会提供 `CLAUDE_PROJECT_DIR` 环境变量，脚本用它定位项目根，没有时退回当前目录。

## 已知边界

- 只拦 `Edit` / `Write` / `NotebookEdit` 工具；通过 Bash 的 `echo > file` 之类写文件拦不住。要更严可以把 matcher 加上 `Bash`，但误拦会明显增多，默认不建议。
- 解析钩子输入优先用 `jq`，没有 `jq` 时退化为 `sed` 提取（文件路径里含转义引号的极端情况可能解析不到，此时会走后面的拦截检查，偏严不偏松）。
- Codex CLI 目前没有等价的工具前钩子：Codex 侧此门禁退化为流程要求（开工前照跑 `check-spec.sh` 自查）。所以**没有钩子的环境不应使用 `hands-off` 等级**。
