#!/usr/bin/env bash
# check-spec.sh — 任务书机械检查
# 用法: scripts/check-spec.sh <SPEC.md 路径>
# 全部通过输出「结果: 合格」退出 0；否则列出所有问题，输出「结果: 不合格」退出 1。
# 规划阶段把 READY 改成 yes 之前、施工开工之前，都必须跑本脚本。
# 注意：本 skill 为中文 skill，任务书章节名必须与 references/templates.md 的中文模板一致
#       （## 目标 / ## 不做什么 / ## 允许改动的范围 / ## 验收标准 / ## 步骤计划）。
#       用英文章节名写的任务书会被判「缺少章节」而不合格——这是有意为之，非 bug。

set -u

SPEC="${1:-}"
FAIL=0

err() { echo "问题: $1"; FAIL=1; }

if [ -z "$SPEC" ]; then
  echo "用法: check-spec.sh <SPEC.md 路径>"
  exit 2
fi

if [ ! -f "$SPEC" ]; then
  echo "问题: 文件不存在: $SPEC"
  echo "结果: 不合格"
  exit 1
fi

ISO='[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2}Z'

# 1. 不许残留 TBD 占位符
TBD_COUNT=$(grep -c 'TBD' "$SPEC")
if [ "$TBD_COUNT" -gt 0 ]; then
  err "残留 ${TBD_COUNT} 处 TBD 占位符，必须全部填成实际内容"
fi

# 2. 必填章节存在且非空
for SECTION in 目标 不做什么 允许改动的范围 验收标准 步骤计划; do
  if ! grep -q "^## ${SECTION}\$" "$SPEC"; then
    err "缺少章节「## ${SECTION}」（章节名须与 templates.md 中文模板一致）"
    continue
  fi
  LINES=$(awk -v s="## ${SECTION}" '$0==s{on=1;next} /^## /{on=0} on' "$SPEC" | grep -cv '^[[:space:]]*$')
  if [ "$LINES" -eq 0 ]; then
    err "章节「## ${SECTION}」是空的"
  fi
done

# 3. 至少一条验收标准，且每条都配齐「验证方式」和「期望结果」
AC=$(grep -c '^- \[.\] AC-' "$SPEC")
VERIFY=$(grep -c '验证方式' "$SPEC")
EXPECT=$(grep -c '期望结果' "$SPEC")
if [ "$AC" -lt 1 ]; then
  err "没有验收标准（至少一条「- [ ] AC-1：…」）"
else
  [ "$VERIFY" -lt "$AC" ] && err "验收标准 ${AC} 条，但「验证方式」只有 ${VERIFY} 条"
  [ "$EXPECT" -lt "$AC" ] && err "验收标准 ${AC} 条，但「期望结果」只有 ${EXPECT} 条"
fi

# 4. created_at 必须是 UTC 时间（date -u +%Y-%m-%dT%H:%M:%SZ）
grep -Eq "^created_at: ${ISO}\$" "$SPEC" || err "created_at 缺失或格式不对（应形如 2026-07-02T08:00:00Z）"

# 5. READY: yes 时必须有批准时间和过期时间
if grep -q '^READY: yes' "$SPEC"; then
  grep -Eq "^approved_at: ${ISO}\$" "$SPEC" || err "READY 已是 yes，但 approved_at 缺失或格式不对"
  grep -Eq "^expires_at: ${ISO}\$" "$SPEC" || err "READY 已是 yes，但 expires_at 缺失或格式不对"
fi

# 6. 每个步骤都要标「可自动执行」或「需要人确认」
STEPS=$(grep '^- \[.\] 步骤' "$SPEC")
if [ -z "$STEPS" ]; then
  err "步骤计划里没有步骤行（形如「- [ ] 步骤 1：…（可自动执行）」）"
else
  UNLABELED=$(printf '%s\n' "$STEPS" | grep -cv -e '可自动执行' -e '需要人确认')
  [ "$UNLABELED" -gt 0 ] && err "有 ${UNLABELED} 个步骤没标「可自动执行」或「需要人确认」"
fi

echo
if [ "$FAIL" -eq 0 ]; then
  echo "结果: 合格"
  exit 0
else
  echo "结果: 不合格"
  exit 1
fi
