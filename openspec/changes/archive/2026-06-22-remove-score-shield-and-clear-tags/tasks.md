## 1. 删除 score_shield buff.json 条目

- [x] 1.1 从 `config/buff.json` 中删除 score_shield 整个条目（约 L427-441）

## 2. 删除 score_shield_buff.gd 脚本

- [x] 2.1 删除 `res://scripts/buff/score_shield_buff.gd`
- [x] 2.2 删除 `res://scripts/buff/score_shield_buff.gd.uid`（如存在）

## 3. 移除 4 个 debuff 中的 score_shield 减半逻辑

- [x] 3.1 `scripts/debuff/drop_penalty_buff.gd`：移除 `## 分数护盾：扣分减半` 注释和 `if BuffSystem.get_buffs_by_tag("score_shield").size() > 0:` 及其 body（`sub_num = int(sub_num / 2.0)`），共 3 行
- [x] 3.2 `scripts/debuff/power_backlash_buff.gd`：同上，移除 3 行
- [x] 3.3 `scripts/debuff/score_drain_buff.gd`：同上，移除 3 行
- [x] 3.4 `scripts/debuff/swarm_drain_buff.gd`：同上，移除 3 行

## 4. 删除测试

- [x] 4.1 从 `test/scripts/buff/test_desperation_buffs.gd` 中删除 `test_score_shield_buff()` 函数（约 L157-168）

## 5. 清空 buff.json 中所有 tags 字段内容

- [x] 5.1 将 `config/buff.json` 中所有 61 处 `"tags": [...]` 改为 `"tags": []`

## 6. 验证

- [x] 6.1 运行游戏确认无报错
- [x] 6.2 确认 debuff 扣分不再减半
