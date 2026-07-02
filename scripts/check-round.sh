#!/usr/bin/env bash
# check-round.sh — 每轮施工的开工检查（对应 loop-implement.md「开工检查」6 项）
# 用法: scripts/check-round.sh [项目根目录]   （默认当前目录）
# 第 1-5 项任一不过 → 该项输出 FAIL，最终退出码 1；第 6 项（进展）只给记录，由 agent 判定。
# 顺带校验 STATUS.md 基本格式。

set -u

ROOT="${1:-$PWD}"
LOOP="$ROOT/.roy-loop"
FAIL=0

bad()  { echo "FAIL $1"; FAIL=1; }
ok()   { echo "PASS $1"; }
info() { echo "INFO $1"; }

# 定位当前任务
if [ ! -f "$LOOP/current" ]; then
  echo "FAIL 没有进行中的任务（.roy-loop/current 不存在）"
  echo "结果: 不可开工"
  exit 1
fi
RUN_NAME=$(tr -d '[:space:]' < "$LOOP/current")
RUN="$LOOP/runs/$RUN_NAME"
SPEC="$RUN/SPEC.md"
STATUS="$RUN/STATUS.md"
CONFIG="$LOOP/config.yaml"
for f in "$SPEC" "$STATUS" "$CONFIG"; do
  if [ ! -f "$f" ]; then
    echo "FAIL 缺文件: $f"
    echo "结果: 不可开工"
    exit 1
  fi
done

# 预算读取：任务书「预算」节优先，config.yaml 兜底
budget() {
  local v
  v=$(grep -E "^$1:" "$SPEC" | head -n1 | awk '{print $2}')
  [ -n "$v" ] || v=$(grep -E "^[[:space:]]+$1:" "$CONFIG" | head -n1 | awk '{print $2}')
  echo "$v"
}

# ISO-8601 UTC → epoch 秒；GNU 与 BSD date 双兼容
iso_to_epoch() {
  date -u -d "$1" +%s 2>/dev/null || date -u -j -f '%Y-%m-%dT%H:%M:%SZ' "$1" +%s
}

# 1. STOP
if [ -f "$LOOP/STOP" ]; then bad "1) STOP 存在 → 立即停，状态记 BLOCKED"; else ok "1) STOP 不存在"; fi

# 2. PAUSE
if [ -f "$LOOP/PAUSE" ]; then bad "2) PAUSE 存在 → 本轮不开始，状态记 WAITING_FOR_HUMAN"; else ok "2) PAUSE 不存在"; fi

# 3. 时间（ISO UTC 字符串可直接按字典序比较）
NOW=$(date -u +%Y-%m-%dT%H:%M:%SZ)
EXPIRES=$(grep -E '^expires_at:' "$SPEC" | head -n1 | awk '{print $2}')
APPROVED=$(grep -E '^approved_at:' "$SPEC" | head -n1 | awk '{print $2}')
MAX_HOURS=$(budget max_run_hours)
if [ -z "$EXPIRES" ] || [ "$EXPIRES" = "—" ]; then
  bad "3) SPEC 没有 expires_at（任务书还没批准？）"
elif [ "$NOW" \> "$EXPIRES" ]; then
  bad "3) 任务书已过期：现在 $NOW > expires_at $EXPIRES → 要求用户重新确认"
elif [ -n "$MAX_HOURS" ] && [ -n "$APPROVED" ] && [ "$APPROVED" != "—" ]; then
  NOW_E=$(iso_to_epoch "$NOW"); APP_E=$(iso_to_epoch "$APPROVED")
  ELAPSED_H=$(( (NOW_E - APP_E) / 3600 ))
  if [ "$ELAPSED_H" -ge "$MAX_HOURS" ]; then
    bad "3) 距批准已 ${ELAPSED_H}h ≥ max_run_hours=${MAX_HOURS}h → 停"
  else
    ok "3) 时间：现在 $NOW 未过期（expires $EXPIRES），距批准 ${ELAPSED_H}h < ${MAX_HOURS}h"
  fi
else
  ok "3) 时间：现在 $NOW 未过期（expires $EXPIRES）"
fi

# 4. 轮数
ROUND=$(grep -E '^ROUND:' "$STATUS" | head -n1 | awk '{print $2}')
MAX_ROUNDS=$(budget max_rounds)
if [ -z "$ROUND" ] || ! [ "$ROUND" -ge 0 ] 2>/dev/null; then
  bad "4) STATUS.md 的 ROUND 缺失或不是数字"
elif [ -n "$MAX_ROUNDS" ] && [ "$ROUND" -ge "$MAX_ROUNDS" ]; then
  bad "4) 轮数用尽：ROUND=$ROUND ≥ max_rounds=$MAX_ROUNDS"
else
  ok "4) 轮数：ROUND=$ROUND < max_rounds=${MAX_ROUNDS:-未设}"
fi

# 5. 改动文件数（已提交 + 工作区，合并去重）
BASE=$(grep -E '^BASE_COMMIT:' "$STATUS" | head -n1 | awk '{print $2}')
MAX_FILES=$(budget max_changed_files)
if ! git -C "$ROOT" rev-parse HEAD >/dev/null 2>&1; then
  bad "5) 仓库还没有任何提交——先做初始提交再开工（空仓库 BASE_COMMIT 填不了）"
elif [ -z "$BASE" ] || [ "$BASE" = "无" ]; then
  DIRTY=$(git -C "$ROOT" status --short | awk '{print $NF}' | sort -u | grep -c .)
  info "5) BASE_COMMIT 未填（首轮开工时填 git rev-parse HEAD 的结果）；当前工作区改动 $DIRTY 个文件"
else
  COUNT=$( { git -C "$ROOT" diff --name-only "$BASE"...HEAD 2>/dev/null; git -C "$ROOT" status --short | awk '{print $NF}'; } | sort -u | grep -c . )
  if [ -n "$MAX_FILES" ] && [ "$COUNT" -gt "$MAX_FILES" ]; then
    bad "5) 改动文件数 $COUNT > max_changed_files=$MAX_FILES → 停，等用户确认"
  else
    ok "5) 改动文件数 $COUNT ≤ max_changed_files=${MAX_FILES:-未设}"
  fi
fi

# 6. 进展（脚本只给记录，「连续 2 轮没进展」由 agent 对照定义判定）
info "6) 进展记录（进展 = 有验收标准从未过变通过，或失败原因和上轮不同）："
awk '/^## 上一轮有没有进展/{on=1;next} /^## /{on=0} on' "$STATUS" | grep -v '^[[:space:]]*$' | head -n3 | while IFS= read -r l; do
  echo "     $l"
done

# 附：STATUS.md 基本格式
STATE=$(grep -E '^STATE:' "$STATUS" | head -n1 | awk '{print $2}')
case "$STATE" in
  READY|WORKING) ok "附) STATE=$STATE，可施工状态" ;;
  PLANNING)      bad "附) STATE=PLANNING，任务还在规划，先过开工资格" ;;
  DONE)          bad "附) STATE=DONE，任务已完成，不应再开工" ;;
  BLOCKED)       info "附) STATE=BLOCKED，先解决阻塞原因并经用户确认再继续" ;;
  WAITING_FOR_HUMAN) info "附) STATE=WAITING_FOR_HUMAN，确认「等用户决定的事」已有答复再开工" ;;
  *)             bad "附) STATUS.md 的 STATE=「${STATE:-空}」不在 6 个合法状态里" ;;
esac
if [ "$STATE" = "WORKING" ] && { [ -z "$BASE" ] || [ "$BASE" = "无" ]; }; then
  bad "附) STATE=WORKING 但 BASE_COMMIT 未填"
fi

echo
if [ "$FAIL" -eq 0 ]; then
  echo "结果: 可以开工（第 6 项自行判定）"
  exit 0
else
  echo "结果: 不可开工"
  exit 1
fi
