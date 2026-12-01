## 1. 数据层：Current autoload 新增血瓶变量

- [x] 1.1 在 `current.gd` 中新增 `potion_count: int` 和 `potion_max: int` 属性（含setter，setter中调用_update_potion_ui()），初始化 potion_count=1, potion_max=3
- [x] 1.2 在 `current.gd` 中新增 `_update_potion_ui()` 函数，更新血瓶数量/上限显示
- [x] 1.3 删除 `current.gd` 中 `reset_score_heal_for_stage()` 函数，修改 `score_heal_base_threshold` 为35，删除关卡系数相关逻辑
- [x] 1.4 在 `current.gd` 的游戏初始化逻辑中设置 `score_heal_threshold = 35`，`potion_count = 1`

## 2. 核心逻辑：重写 _apply_score_heal()

- [x] 2.1 重写 `game_manager.gd` 中 `_apply_score_heal()`：获得血瓶替代自动回HP，while循环中检查potion_count < potion_max，满则break保留accumulated
- [x] 2.2 在 `_apply_score_heal()` 中实现battle_fury溢出保留逻辑：有battle_fury时 `accumulated -= effective_threshold`，无时 `accumulated = 0`
- [x] 2.3 在 `_apply_score_heal()` 中保留blood_thirst/comeback_king的有效阈值计算逻辑（不改变）
- [x] 2.4 删除 `_apply_score_heal()` 中的vitality霸主回血量×1.5逻辑（霸主增幅移至血瓶使用时）

## 3. 血瓶使用按钮

- [x] 3.1 在 `game_manager.gd` 中将 `_on_reroll_button_pressed()` 改为 `_on_potion_button_pressed()`：实现按一次用一瓶，potion_count -= 1, player_hp += 1（霸主时+2）
- [x] 3.2 添加满血时血瓶按钮不可用逻辑：player_hp >= max_hp 时禁用按钮
- [x] 3.3 添加无血瓶时按钮不可用逻辑：potion_count <= 0 时禁用按钮
- [x] 3.4 在血瓶使用后调用 hp_bar.play_heal_effect() 提供视觉反馈

## 4. 删除免费重投系统

- [x] 4.1 在 `coin_skill_system.gd` 中删除 `reroll()` / `reroll_clicked()` 函数及其EventBus订阅
- [x] 4.2 在 `coin_skill_system.gd` 中从 `reset_all_button()` 删除reroll_button相关逻辑
- [x] 4.3 在 `game_manager.gd` 中删除reroll_button和reroll_button_label的@onready引用
- [x] 4.4 在 `cursor_manager.gd` 中删除 "reroll" 光标映射
- [x] 4.5 在 `grid.gd` 中删除 "reroll" 的交互响应case

## 5. 商店改动

- [x] 5.1 修改 `_on_hp_bottle_button_pressed()`：改为 potion_count += 1（不超过potion_max），花费3金币，删除 +2HP 直接回血
- [x] 5.2 修改 `_apply_war_supply_heal()`：改为 potion_count += 1（不超过potion_max），删除直接回HP逻辑
- [x] 5.3 修改war_supply_buff.gd注释：说明改为加血瓶而非回血

## 6. Buff适配

- [x] 6.1 重写 `battle_fury_buff.gd`：更新注释说明新效果为"溢出分数保留到新阈值条"，process_buff保持为空（外部_apply_score_heal中处理）
- [x] 6.2 更新 `blood_thirst_buff.gd` 注释：语义从"回血阈值"改为"血瓶获取阈值"
- [x] 6.3 更新 `comeback_king_buff.gd` 注释：语义从"回血阈值"改为"血瓶获取阈值"

## 7. 删除重投相关代码清理

- [x] 7.1 在 `current.gd` 中删除reroll_button的enable/disable逻辑
- [x] 7.2 在 `game_manager.gd` 中删除 `reset_score_heal_for_stage()` 的两处调用（关初始化和过关商店）
- [x] 7.3 确认 `reroll_slime_buff.gd` 保留（它是buff触发的自动重掷，与免费按钮无关），但检查是否有引用需更新

## 8. UI场景文件

- [x] 8.1 修改场景文件：将重投按钮节点改为血瓶按钮（更新图标、标签、信号连接）
- [x] 8.2 添加血瓶数量/上限显示（如 "1/3" 标签）到血瓶按钮旁或上
- [x] 8.3 更新 `_update_score_heal_ui()` 显示逻辑：加入血瓶数量显示

## 9. 测试适配

- [x] 9.1 在 `mock_current.gd` 中新增 `potion_count` / `potion_max` 属性
- [x] 9.2 在 `buff_test_helper.gd` 中新增potion相关mock，修改reset逻辑
- [x] 9.3 更新 `test_vitality_buffs.gd`：battle_fury测试改为验证溢出保留，war_supply测试改为验证+血瓶
- [x] 9.4 新增血瓶核心逻辑测试：获得、上限、储备触发、battle_fury溢出保留
