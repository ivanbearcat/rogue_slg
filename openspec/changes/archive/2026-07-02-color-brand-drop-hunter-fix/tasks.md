## 1. 掉落猎手时序修复

- [x] 1.1 在 `scripts/skill_system.gd` 的 `skill_attack()` 中，将 `drop_slot_consumed_this_turn` 的计算逻辑（读取 `Current.drop_slot_dice`、遍历 `dice_type_result[3]` 检查匹配、设置标志）提取到 `EventBus.emit("do_post_attack_buff")`（Line 133）之前执行
- [x] 1.2 从 `_process_dropped_dice()` 中移除 168-175 行的重复标志计算逻辑（避免双写）
- [x] 1.3 验证 `drop_hunter_buff.process_buff()` 在 post_attack 管线中能读到正确的 `drop_slot_consumed_this_turn` 值

## 2. 同色烙印 buff 实现

- [x] 2.1 创建 `scripts/buff/color_brand_buff.gd`：实例变量 `branded_color: String = ""`，`process_buff()` 先检查烙印匹配加 +25% 再统计主色更新烙印，`clear_buff()` 重置 `branded_color = ""`
- [x] 2.2 删除 `scripts/buff/color_resonance_buff.gd`
- [x] 2.3 在 `config/buff.json` 中移除 `color_resonance` 条目，新增 `color_brand` 条目（buff_id=color_brand, buff_name=同色烙印, buff_type=post_attack_buff, buff_price=4, family=resonance, tags=[]）

## 3. 测试更新

- [x] 3.1 在 `test/scripts/buff/test_combo_buffs.gd` 中验证掉落猎手测试仍通过（现有测试手动设标志，不受时序改动影响）
- [x] 3.2 在 `test/scripts/buff/test_resonance_buffs.gd` 中移除 color_resonance 相关测试，新增 color_brand 测试用例：首攻无加成、烙印匹配 +25%、烙印不匹配无加成、主色平票不更新烙印、无击杀不更新烙印、clear_buff 重置烙印
- [x] 3.3 运行全部 buff 测试套件（test_combo_buffs, test_resonance_buffs, test_swarm_buffs 等）验证无回归
