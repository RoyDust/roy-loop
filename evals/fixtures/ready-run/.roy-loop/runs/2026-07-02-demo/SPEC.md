# 任务书：天气卡片加 7 天预报

## 状态
READY: yes
created_at: 2026-07-02T08:00:00Z
approved_at: 2026-07-02T08:30:00Z
expires_at: 2026-07-09T08:30:00Z

## 目标
天气卡片页默认展示广州未来 7 天预报，数据来自 Open-Meteo。

## 不做什么
- 不做城市搜索。
- 不做小时级预报。

## 允许改动的范围
- src/weather/ 目录
- tests/weather/ 目录

## 验收标准
- [ ] AC-1：默认渲染广州 7 天卡片
  - 验证方式：npm test -- weather-default
  - 期望结果：测试全部通过
- [ ] AC-2：接口失败时页面显示兜底文案
  - 验证方式：npm test -- weather-fallback
  - 期望结果：测试全部通过

## 问答记录
- 问题：「可以调整」指城市还是时间范围？
  - 推荐答案：时间范围
  - 用户决定：时间范围
  - 影响：城市搜索移出范围，验收标准不含城市切换

## 假设清单
- 无

## 步骤计划
- [ ] 步骤 1：接入 Open-Meteo 7 天数据（可自动执行）
  - 前置依赖：无
  - 完成证据：npm test -- weather-default 通过
- [ ] 步骤 2：接口失败兜底文案（可自动执行）
  - 前置依赖：步骤 1
  - 完成证据：npm test -- weather-fallback 通过

## 预算
max_rounds: 4
max_changed_files: 8
