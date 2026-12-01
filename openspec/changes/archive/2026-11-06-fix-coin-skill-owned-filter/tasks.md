## 1. 抽选逻辑改造

- [x] 1.1 `_set_shop_coin_skill()` 重写过滤：`available_skills` 改为 `coin_skill_json_data` 中排除 `Current.coin_skill_array_dict` 各行 `coin_skill_id` 的行；删除 `appeared_coin_skill_ids` 过滤、池耗尽 clear 分支及 append 计入；验证：debug 场景持有任一技能后打开商店，抽出的技能 id 不等于已持有 id
- [x] 1.2 删除 `appeared_coin_skill_ids` 声明（game_manager.gd 约 291 行）及 `_restore_shop_from_data()` 中的恢复行（约 579 行）；验证：全局搜索无残留引用

## 2. 存档与测试同步

- [x] 2.1 `save_manager.gd` 商店快照删除 `appeared_coin_skill_ids` 字段（约 260 行）；验证：存档 JSON 中不再出现该键，读档流程（save_flow_test）通过
- [x] 2.2 `save_flow_test.gd` 改写 571 行附近断言：移除 appeared 列表持久化检查，改为"恢复技能栏后商店抽选结果不在已持有技能中"的行为级检查；验证：该测试场景通过
- [x] 2.3 回归验证完整商店流程：同一技能未购买时可在后续商店再次上架；购买后不再上架；满栏替换下来后可重新上架；全流程无报错（openspec validate + 相关测试套件通过）
