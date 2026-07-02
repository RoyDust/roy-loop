# 规划参考（loop-plan）

规划的产出是一份能通过机械检查的任务书。规划阶段不许改产品代码（装了 `hooks/pre-edit-gate.sh` 后这一条是物理强制的）。

## 开始前

1. **共存检测**：项目里已有别的规范流程（`openspec/` 目录、CLAUDE.md 里写死的强制流程）？有 → 先问用户本任务走哪套。用户选了别套，就把任务书环节让给那套体系的产物，roy-loop 只补它没有的部分（一步一证据、独立验收、STOP/PAUSE 开关）。不许双写两份规格。
2. `.roy-loop/` 不存在 → 按 `references/templates.md` 的脚手架清单建 `config.yaml`、`trust.md`，并在项目 `.gitignore` 加一行 `.roy-loop/`。
3. 查 `.roy-loop/current`：
   - 存在且指向的任务没结束 → 问用户是继续旧任务还是新开一个。
   - 新任务 → 跑 `date -u +%Y-%m-%d` 得日期，建 `runs/<日期>-<短名>/`（按模板建 SPEC / STATUS / EVIDENCE / log 四个文件，SPEC 的 `created_at` 立即跑 `date -u +%Y-%m-%dT%H:%M:%SZ` 填上），把目录名写进 `.roy-loop/current`。

## 必读

- `.roy-loop/config.yaml`
- `.roy-loop/trust.md`
- 当前任务目录下已有的四个文件
- 项目里相关的代码、测试、文档

## 流程

1. 用两三句话向用户复述：要做什么、大概范围、已知约束、风险。
2. **先查代码再提问**：能从仓库里查到答案的问题不许问人。
3. 一次只问一个真正卡方向的问题，格式固定：

   ```text
   问题：……
   推荐答案：……
   影响：这个决定改变什么（范围 / 做法 / 验收标准）
   ```

4. 问题分两类，处理方式不同：
   - **「做什么」级**（影响目标、范围、验收标准）→ 必须等用户回答，任务书保持 `READY: no`。
   - **「怎么做」级**（纯实现细节）→ 可以采纳自己的推荐答案，但必须原话记进任务书的「假设清单」，最终报告里原样展示。
5. 写 SPEC.md（模板见 `templates.md`）：
   - 验收标准每条三件套：说的是什么 + 怎么验证 + 期望看到什么。
   - 步骤计划切成一步一验收的小步，每步标「可自动执行」或「需要人确认：确认什么」，写清前置依赖和完成证据。
   - 产品级需求可以自行加「背景」「用户故事」等章节，但不是必填——必填章节以 `check-spec.sh` 检查的为准。
   - 步骤多于一个时，把步骤粒度、依赖、标签摆给用户过目。
6. 跑 `scripts/check-spec.sh <SPEC.md 路径>`，不合格就修到合格。
7. 请用户批准任务书。批准后：跑 `date -u +%Y-%m-%dT%H:%M:%SZ` 填 `approved_at`；`expires_at` = approved_at 加 `spec_valid_days` 天，命令按平台二选一（macOS：`date -u -v+7d +%Y-%m-%dT%H:%M:%SZ`；Linux：`date -u -d '+7 days' +%Y-%m-%dT%H:%M:%SZ`；天数按 config 实际值换）；`READY` 改 `yes`，STATUS.md 状态改 `READY`。
8. log.md 记一条流水账：时间、阶段=规划、干了什么、结果、状态变化。

## 什么时候允许 READY: yes

三个条件缺一不可：

1. `check-spec.sh` 合格。
2. 没有未决的「做什么」级问题。
3. 用户明确批准。
