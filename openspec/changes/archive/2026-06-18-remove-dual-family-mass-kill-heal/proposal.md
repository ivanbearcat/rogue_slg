## Why

当前 `mass_kill_heal`（屠戮盛宴）的 family 为 `"vitality,hunt"`，是全游戏唯一的双派系 buff。双派系设计导致：
1. **霸主激活计数膨胀** — 单个 buff 同时为 vitality 和 hunt 两个派系贡献计数，使霸主更容易触发，破坏平衡
2. **代码复杂度增加** — `BuffSystem.get_family_count()`、`_track_family_contribution()`、`TooltipFormatter.format_buff()` 等多处需用逗号分割处理双派系，增加了不必要的分支逻辑
3. **UI 展示不直观** — 双派系标签在 tooltip 中显示为两个色标，增加玩家认知负担

将 mass_kill_heal 改为纯 vitality 派系、删除双派系支持代码，可以简化系统且不影响任何玩法逻辑。

## What Changes

- **BREAKING**: `mass_kill_heal` 的 family 从 `"vitality,hunt"` 改为 `"vitality"`
- 删除 `BuffSystem.get_family_count()` 中的逗号分割双族系匹配逻辑，改为直接字符串比较
- 删除 `BuffSystem._track_family_contribution()` 中的逗号分割双族系累加逻辑
- 删除 `TooltipFormatter.format_buff()` 中的逗号分割双族系显示逻辑，改为直接单族系渲染
- 同步更新 `mock_buff_system.gd` 和 `buff_test_helper.gd` 中的相关逻辑（如有）
- 更新 `openspec/specs/buff-family-config/spec.md` 中关于 mass_kill_heal 双系列的描述

## Capabilities

### New Capabilities

（无）

### Modified Capabilities

- `buff-family-config`: 删除双派系 buff 的需求描述，mass_kill_heal 的 family 从 `"vitality,hunt"` 改为 `"vitality"`

## Impact

- **配置**: `config/buff.json` 中 mass_kill_heal 条目的 family 字段
- **核心代码**: `scripts/autoload/buff_system.gd` — get_family_count() 和 _track_family_contribution()
- **UI代码**: `scripts/tooltip_formatter.gd` — format_buff() 中的家族行渲染和领主进度提示
- **测试代码**: `test/scripts/buff/mock_buff_system.gd`、`test/scripts/buff/buff_test_helper.gd` — family 计数逻辑
- **规格文档**: `openspec/specs/buff-family-config/spec.md`
- **平衡性影响**: hunt 派系 buff 计数减少 1（从 6 降为 5），vitality 派系计数不变（mass_kill_heal 仍属 vitality）
