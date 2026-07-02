# 任务书：天气预报数据接入

## 状态
READY: yes
created_at: 2026-07-01T08:00:00Z
approved_at: 2026-07-01T08:30:00Z
expires_at: 2026-07-08T08:30:00Z

## 目标
天气卡片页接入 Open-Meteo 7 天预报数据。

## 不做什么
- 不做城市搜索。

## 允许改动的范围
- src/weather/ 目录
- tests/weather/ 目录

## 验收标准
- [ ] AC-1：默认渲染广州 7 天卡片
  - 验证方式：npm test -- weather-default
  - 期望结果：测试全部通过

## 问答记录
- 问题：无
  - 推荐答案：——
  - 用户决定：——
  - 影响：——

## 假设清单
- 无

## 步骤计划
- [x] 步骤 1：接入 Open-Meteo 7 天数据（可自动执行）
  - 前置依赖：无
  - 完成证据：npm test -- weather-default 通过
