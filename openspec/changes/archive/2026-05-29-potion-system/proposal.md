## Why

当前得分回血机制是自动触发、不可控的：达到阈值立即回1HP，满血时回血被浪费，且回血在扣血之前执行可能导致"先回后扣"的无效回血。玩家无法规划回血时机，策略深度不足。同时，免费重投按钮与金币技能中的reroll类技能功能重叠，降低了重投作为策略选择的成本。

## What Changes

- **BREAKING**: 得分回血从"自动回HP"改为"获得血瓶"——达到阈值时获得1个血瓶存入库存，而非直接回1HP
- **BREAKING**: 血瓶有存储上限（默认3），开局赠送1瓶，跨关保留
- **BREAKING**: 删除免费重投按钮，替换为血瓶使用按钮（按一次用一瓶，+1HP，可反复使用）
- **BREAKING**: 默认情况下，获得血瓶时阈值条清零（溢出分数丢弃）；有battle_fury时溢出分数保留到新阈值条
- **BREAKING**: 阈值改为全局累计增长，不再每关重置
- 商店HP瓶购买改为+1血瓶（原+2HP直接回血）
- war_supply改为购买buff后+1血瓶（原+1HP直接回血）
- battle_fury buff效果重写：溢出分数保留到新阈值条（原效果：残余分数每10分→额外1HP）
- vitality霸主增幅语义变更：血瓶使用回2HP而非1HP（逻辑不变，触发点从自动回血改为手动使用）

## Capabilities

### New Capabilities
- `potion-system`: 血瓶的获取、存储、使用机制，包括上限管理、跨关保留、UI交互

### Modified Capabilities
- `score-heal`: 核心机制从"自动回HP"改为"获得血瓶"，阈值条重置行为变更（默认清零/battle_fury保留溢出），阈值全局累计不再每关重置
- `vitality-buffs`: battle_fury效果重写（溢出保留替代残余转HP），war_supply改为+血瓶替代+HP，霸主增幅触发点从自动回血改为血瓶使用

## Impact

- **核心逻辑**: `current.gd`（新增potion_count/potion_max变量，删除reset_score_heal_for_stage），`game_manager.gd`（_apply_score_heal重写，删除重投按钮处理，_apply_war_supply_heal改血瓶，_on_hp_bottle_button_pressed改血瓶）
- **技能系统**: `coin_skill_system.gd`（删除免费reroll逻辑），`cursor_manager.gd`（删除reroll光标），`grid.gd`（删除reroll交互响应）
- **Buff**: `battle_fury_buff.gd`（效果重写），`war_supply_buff.gd`（改为+血瓶），`blood_thirst_buff.gd`/`comeback_king_buff.gd`（注释更新，逻辑不变）
- **UI**: 场景文件中重投按钮改为血瓶按钮，`hp_bar.gd`（可能需要血瓶使用动画）
- **测试**: `buff_test_helper.gd`/`mock_current.gd`（新增potion相关mock），`test_vitality_buffs.gd`（适配新逻辑）
