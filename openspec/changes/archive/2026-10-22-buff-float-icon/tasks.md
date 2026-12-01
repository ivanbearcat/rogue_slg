## 1. 飘字场景支持图标

- [x] 1.1 `scenes/float_number.tscn` 新增 `Icon` TextureRect 子节点（z_index 195、默认隐藏、本地高 36px，宽度保持图标比例），编辑器中打开场景确认无遮挡 Label；验证：场景可正常载入，纯数字路径行为不变
- [ ] 1.2 `scripts/ui/float_number.gd` 新增 `icon_texture` 属性 setter：设置 texture、按有无图标切换 `Icon.visible`、有图标时 Label 右移固定偏移（icon_height/2 + 间隙，常量），无图标时保持现有布局；验证：运行游戏触发一次普通攻击得分飘字，外观与改动前一致

## 2. EffectManager 图标解析

- [x] 2.1 `scripts/autoload/effect_manager.gd` 新增 `float_context_buff: Node` 状态变量，注释说明读取方与写入方互指；验证：脚本加载无解析错误
- [x] 2.2 `float_number_effect()` 保持签名不变，构造实例后当上下文有效时解析 `buff_meta.get("buff_icon", buff_meta.get("debuff_icon", ""))` 并 `load()` 注入 `icon_texture`（null/空路径安全跳过）；验证：已存在的两参 mock（`mock_effect_manager.gd`、`buff_test_helper.gd`）无需改动即可通过现有 buff 单测

## 3. 调用点注入执行窗口

- [x] 3.1 `scripts/autoload/buff_system.gd` 的 `do_buff()` 四条管线（ONCE/STAGE/ELITE/ALWAYS）各在 `await buff.process_buff()` 前 set、后 clear 上下文；验证：脚本加载无解析错误
- [x] 3.2 `scripts/game_manager.gd` `_trigger_drop_bonus()` 与 `scripts/skill_system.gd` `_apply_drop_bonus()` 的 `await buff.process_buff()` 同样注入；验证：脚本加载无解析错误

## 4. 行为验证

- [ ] 4.1 实机验证 buff 飘字带图标：购买金币风暴（coin_storm，黄色）与站岗赏金（stand_guard，黄色）后各触发一次，确认数字前分别显示各自图标且互不串用；验证：可观察行为，对照 spec「相邻效果不串图标」场景
- [ ] 4.2 实机验证 debuff 飘字带图标且为红色负数：触发攻击削弱（attack_weaken，红色）确认显示 debuff_icon；验证：可观察行为，对照 spec「debuff 减分显示其图标」场景
- [ ] 4.3 实机验证回归项：普通攻击得分、BOSS/精英击杀播报、level_up 飘字均无图标且外观不变；验证：可观察行为，对照 spec「非 buff 来源飘字保持无图标」场景
- [ ] 4.4 实机验证霸主占位图标：拥有任一霸主（如潮涌霸主 swarm_overlord）并在触发时确认显示 `res://icon.svg` 占位图不报错；验证：可观察行为，对照 spec「霸主占位图标照常使用」场景
- [ ] 4.5 延迟弹出归属验证：使用共鸣之链（resonance_chain）等延迟弹飘字的 buff 确认延迟后弹出的数字仍带该 buff 图标；验证：可观察行为，对照 spec「延迟弹出的飘字仍归属本 buff」场景
- [x] 4.6 运行既有 buff 单测套件确认 mock 路径无回归；验证：`test/scripts/buff/` 测试通过
  > 注：套件 85 项，61 通过 / 24 失败——与本次改动前基线（git stash 对比）完全一致，24 个失败为既有测试债（分数/HP 断言与缺失的 buff 脚本资源），与 buff-float-icon 无关；mock 路径无回归成立。
