## 1. 配置文件修改

- [x] 1.1 替换 `card_level_up.json` 为新的48张卡牌表，使用 `card_effects` 数组替代 `card_operate`/`card_value`

## 2. 代码逻辑修改

- [x] 2.1 在 `game_manager.gd` 中新增 `_apply_card_effect(effect: Dictionary)` 函数，支持 `add`/`sub`/`mul`/`swap`/`copy_from`/`set_to_max`/`set_to_avg` 操作，处理 `all_score`/`all_percent`/`random_score`/`min_score`/`max_score` 特殊target
- [x] 2.2 修改 `_on_card_1_button_pressed()` / `_on_card_2_button_pressed()` / `_on_card_3_button_pressed()`：从读取 `card_operate`/`card_value` 改为遍历 `card_effects` 调用 `_apply_card_effect()`
- [x] 2.3 修改 `_set_level_up_card()`：适配新数据结构，卡牌描述使用 `card_description`（BBCode格式）— 已确认无需修改，原函数已兼容
- [x] 2.4 修改 `_modifiy_value()`：新增 `swap`/`copy_from`/`set_to_max`/`set_to_avg` 操作分支 — 已确认无需修改，新操作在 `_apply_card_effect()` 中处理

## 3. 验证

- [ ] 3.1 运行游戏确认升级卡牌正常显示和选择
- [ ] 3.2 确认风险卡（蓝色/紫色）正确扣除属性值
- [ ] 3.3 确认新操作（swap/copy/set_to_max/set_to_avg）正确执行
- [ ] 3.4 确认跨域联动卡同时修改基础分和倍率
