#!/usr/bin/env bash
# pre-edit-gate.sh — roy-loop 编辑前门禁（Claude Code PreToolUse 钩子）
# 退出码 0 = 放行；退出码 2 = 拦截（stderr 的说明会反馈给 agent）。
# 拦截逻辑和安装方法见 hooks/README.md。

set -u

INPUT=$(cat)

ROOT="${CLAUDE_PROJECT_DIR:-$PWD}"
LOOP_DIR="$ROOT/.roy-loop"

# 1. 不在 roy-loop 任务中（没有 current 文件）→ 不干预日常工作
[ -f "$LOOP_DIR/current" ] || exit 0

# 从钩子输入里取要写入的文件路径（Edit/Write 用 file_path，NotebookEdit 用 notebook_path）
if command -v jq >/dev/null 2>&1; then
  FILE_PATH=$(printf '%s' "$INPUT" | jq -r '.tool_input.file_path // .tool_input.notebook_path // empty')
else
  FILE_PATH=$(printf '%s' "$INPUT" | sed -nE 's/.*"(file_path|notebook_path)"[[:space:]]*:[[:space:]]*"([^"]*)".*/\2/p' | head -n 1)
fi

# 2. 写 .roy-loop/ 自己的文件 → 放行（规划阶段要写任务书本身）
case "$FILE_PATH" in
  "$LOOP_DIR"/*|.roy-loop/*) exit 0 ;;
esac

# 3. STOP 存在 → 拦截
if [ -f "$LOOP_DIR/STOP" ]; then
  echo "roy-loop 门禁：.roy-loop/STOP 存在，禁止继续改动。请停止施工，向用户报告当前状态（五件事）。" >&2
  exit 2
fi

# 4. 当前任务书未就绪 → 拦截
RUN_NAME=$(tr -d '[:space:]' < "$LOOP_DIR/current")
SPEC="$LOOP_DIR/runs/$RUN_NAME/SPEC.md"
if [ ! -f "$SPEC" ] || ! grep -q '^READY: yes' "$SPEC"; then
  echo "roy-loop 门禁：当前任务书未就绪（$SPEC 缺失或没有 READY: yes），禁止改动产品代码。请先完成规划并获得用户批准。" >&2
  exit 2
fi

exit 0
