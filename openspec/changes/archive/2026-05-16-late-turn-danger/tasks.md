## 1. 史莱姆翻倍生成

- [x] 1.1 在 `scripts/game_manager.gd` 的回合处理逻辑中，当 `Current.count_round` 为 8、9、10 时，将 `Current.slime_create_num` 设为 6（翻倍基础值3）
- [x] 1.2 在回合开始时重置 `Current.slime_create_num` 为基础值3，再根据回合数判断是否翻倍，确保buff叠加在翻倍后的基础上

## 2. 危险提示显示

- [x] 2.1 在 `scripts/game_manager.gd` 的回合处理逻辑中，当 `Current.count_round` 为 8 时，使用 `stage_effect_label` 显示"危险⚠️"（仅触发一次，不在9、10回合重复）
- [x] 2.2 使用与关卡提示相同的 `EffectManager.stage_change_effect()` 机制显示提示效果

## 3. 验证

- [ ] 3.1 运行游戏，验证第8回合开始史莱姆生成数量为6
- [ ] 3.2 验证第7回合史莱姆生成数量仍为3
- [ ] 3.3 验证第8回合开始时显示"危险⚠️"提示，第9、10回合不重复显示
- [ ] 3.4 验证buff叠加在翻倍基础上正常工作