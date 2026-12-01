## Why

当前 Buff 系统中所有 Buff 都是独立的加法孤岛——每个 Buff 读 `Current.once_total_score` 然后加自己的百分比，Buff 之间无法感知彼此的存在，不存在乘法交互。这导致玩家 BUILD 体验是线性的"越多越好"，缺少 Balatro 式的"发现组合"的指数级爽感。需要引入家族、标签、依赖三层联动体系，让 Buff 之间产生显式联动，形成飞轮效应。

## What Changes

- **重构 Buff 基类**：为每个 Buff 添加 `family`（家族）、`tags`（标签数组）、`requires`（依赖 buff_id 数组）字段，并在 JSON 配置中声明
- **重构 buff_system.gd**：新增家族计数、标签查询、依赖检查方法；在 process_buff 管线中检测族主（同族 Buff≥4）激活 ×1.5 乘法奖励
- **新增 14 个 Buff**：5 个族主（legendary）+ 9 个常规/精英 Buff，覆盖潮涌、铸币、共鸣、连击、绝境 5 大家族
- **更新 buff.json**：为现有 42 个 Buff 补充 family/tags/requires 字段，新增 14 个 Buff 配置
- **新增联动视觉反馈**：Buff 图标之间绘制发光连线（同族白色、依赖金色、族主激活全组光环）
- **更新 buff_debug_panel**：支持显示家族/标签/联动信息

## Capabilities

### New Capabilities
- `buff-family-tags`: Buff 家族与标签体系——5 大家族归属、5 维标签系统、家族计数与标签查询 API
- `buff-dependency`: Buff 依赖链——requires 声明、依赖检查、跨族飞轮依赖链
- `buff-synergy-visual`: 联动视觉效果——Buff 间发光连线、族主激活光环渲染
- `buff-overlord`: 族主 Buff 机制——同族≥4 激活 ×1.5 乘法奖励

### Modified Capabilities
（无已有 spec 需要修改）

## Impact

- **核心文件修改**：`scripts/buff/buff.gd`（基类新增字段）、`scripts/autoload/buff_system.gd`（联动逻辑）、`config/buff.json`（全部 Buff 配置更新）
- **新增文件**：14 个 Buff 脚本、联动视觉渲染组件
- **兼容性**：所有现有 Buff 的 process_buff() 行为不变，新增字段为可选（默认值空数组/空字符串），不破坏现有逻辑
- **数值平衡**：族主 ×1.5 引入乘法层，需要后续测试调整，本次先实现机制，数值后续调优