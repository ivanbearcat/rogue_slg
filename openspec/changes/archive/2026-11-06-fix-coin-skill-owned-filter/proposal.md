## Why

金币技能池只有 9 个，而一局最多开 11 次商店。现有的防重复机制按"上架过"过滤（`appeared_coin_skill_ids`），池在第 10 次商店必然耗尽并触发清零重抽，导致老技能（含玩家已持有的）重复上架；技能栏未满时买下重复技能，会在技能栏出现两个相同技能。改为按"已持有"过滤后，可选项下限为 9-3=6，池永不耗尽，玩家持有的每个金币技能全场唯一。

## What Changes

- 商店金币技能抽选规则从"排除上架过的技能"改为"排除技能栏当前已持有的技能"（方案 A）：未持有的技能可以重复上架；已持有的技能不再上架。
- 删除 `appeared_coin_skill_ids` 机制：声明、抽选过滤、存档写入（save_manager）、读档恢复、save_flow_test 中的持久化断言一并移除。
- 被替换下来的技能不再被持有，之后可重新上架（玩家可赎回）。
- 旧存档中残留的 `appeared_coin_skill_ids` 键读档时自然忽略，无迁移需求。

## Capabilities

### New Capabilities

（无）

### Modified Capabilities

- `coin-skill-shop`: 重写"商店每关展示随机金币技能"要求（REMOVED 旧要求 + ADDED 新要求"Shop draws one unowned coin skill per stage"）——抽选池改为"当前未持有的技能"；旧要求中"上架即占坑/池不耗尽可重复"语义随之一并废弃，新要求声明"已持有技能不再上架、未持有技能可重复上架"。

## Impact

- `scripts/game_manager.gd`：`_set_shop_coin_skill()` 过滤逻辑改写；删除 `appeared_coin_skill_ids` 声明与 `_restore_shop_from_data()` 中的恢复行。
- `scripts/autoload/save_manager.gd`：删除商店快照中的 `appeared_coin_skill_ids` 字段。
- `test/scripts/save/save_flow_test.gd`：删除/改写该字段的持久化断言。
- 无数据文件、无 UI 结构变更；行为仅影响商店金币技能栏的抽选范围。
