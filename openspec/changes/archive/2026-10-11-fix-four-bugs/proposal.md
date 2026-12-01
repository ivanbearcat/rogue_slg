## Why

四个本次实测确认的游戏缺陷破坏了核心体验：商店刷新按钮从第2关起样式回退为文字（应全关为图片样式）、"点数封印"DEBUFF 因共享展示场景加载失败而完全失效（DEBUFF 显示但分值未清0）、拥有免费刷新BUF时金币为0反而无法使用刷新按钮、回退英雄移动与"移动史莱姆"技能组合会导致英雄与史莱姆重叠。四项均已通过运行时诊断（game_eval 插桩 + 日志）确认根因。

## What Changes

- `scenes/debuff_texture.tscn`：修复对已删除资源 `res://images/enemy_icon/current_score_down.png` 的引用（改为指向存在的贴图资源）。该场景加载失败会导致**所有使用它的 debuff**（含 `point_seal_*` 封印系）的 `set_buff()` 直接中断封印失效。
- `scripts/game_manager.gd`：`buff_refresh_cost` setter 的富文本由"换一批+金币"改为与第1关手动设置一致的纯图片样式 `[img=24]res://images/ui_icon/refresh.png[/img] [img=16]res://images/ui_icon/coin.png[/img] {N}`，费用/免费刷新逻辑不变。
- `scripts/autoload/current.gd`：`total_coins` setter 中刷新按钮禁用判断增加 `Current.zero_coin_refresh_times <= 0` 前置条件，免费刷新次数>0 时不因金币不足禁用。
- `scripts/game_manager.gd` + `scripts/autoload/current.gd`：撤回移动由"仅记录英雄位置"升级为**全量回合快照**——在 `hero_move()` 记录英雄+全部在场史莱姆的 `position`/`grid_index`，回退时全量恢复并 `reset_astar_solid()`，杜绝"移动史莱姆技能"把史莱姆移进英雄原位造成重叠。
- `scripts/debuff/point_seal_buff.gd`：简化封印账本——原值仅在 `set_buff()` 记录一次，`process_buff()` 只负责保持清0，消除多次累积导致的恢复错账。

## Capabilities

### New Capabilities
- `shop-refresh-button`: 商店刷新按钮的行为规格——全关卡统一的图片样式（refresh 图标 + 金币图标 + 数量）、免费刷新次数>0 且金币不足时按钮保持可用、点击时零金币走免刷分支。
- `debuff-texture-scene`: debuff 共享展示场景（`debuff_texture.tscn`）加载有效性及其可靠性的规格——场景引用的资源必须存在，加载失败不得中断 debuff 语义生效（封印清分逻辑运行）。

### Modified Capabilities
- `undo-move`: "Undo move restores hero position" 需求升级为"恢复移动前全量位置快照（英雄+全部史莱姆）"，防止后续占用英雄原位导致回退重叠。

## Impact

- **代码**：`scenes/debuff_texture.tscn`（1处资源引用）、`scripts/game_manager.gd`（刷新label setter、`hero_move` 快照、`_on_undo_move_button_pressed` 恢复）、`scripts/autoload/current.gd`（禁用判断、快照容器变量）、`scripts/debuff/point_seal_buff.gd`（账本简化）。
- **UI**：商店刷新按钮视觉全关统一（图片样式）；刷新按钮可用性随免刷次数变化。
- **游戏性**：封印系 debuff 恢复生效（基础分清0、攻击封印点不得分）；回退移动变成"回合重置"效果。
- **无破坏性变更**：不改变费用逻辑、localStorage、存档结构。
- 顺带清理：`scripts/game_manager.gd~RFebb08ad9.TMP` 为编辑器临时残留文件，不在本次范围内（不动）。
