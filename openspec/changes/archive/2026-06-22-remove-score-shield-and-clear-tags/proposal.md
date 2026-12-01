# 删除 score_shield buff & 清空 tags 字段

## 背景

`score_shield` buff 是一个"被动标记 buff"——其 `process_buff()` 为空，实际效果由 4 个 debuff 脚本通过 `BuffSystem.get_buffs_by_tag("score_shield")` 检测后执行扣分减半。现决定移除此 buff，同时清空 buff.json 中所有 tags 字段内容。

## 变更内容

### 1. 删除 score_shield buff（BREAKING）

- 删除 `config/buff.json` 中 `score_shield` 整个条目
- 删除 `res://scripts/buff/score_shield_buff.gd` 脚本文件
- 移除 4 个 debuff 脚本中的 score_shield 减半逻辑（3行/文件）：
  - `scripts/debuff/drop_penalty_buff.gd`
  - `scripts/debuff/power_backlash_buff.gd`
  - `scripts/debuff/score_drain_buff.gd`
  - `scripts/debuff/swarm_drain_buff.gd`
- 删除 `test/scripts/buff/test_desperation_buffs.gd` 中的 `test_score_shield_buff()` 测试函数

**影响**：4 个 debuff 的扣分将不再减半，直接扣全额。

### 2. 清空 buff.json 中 tags 字段内容

- 将 buff.json 中所有 61 处 `"tags": [...]` 改为 `"tags": []`
- 不修改 `buff.gd` 的 `tags` 属性、`BuffSystem.get_buffs_by_tag()` API、测试中的 tags 断言

## 不在范围内

- `buff.gd` 中的 `tags` 属性（保留，默认空数组）
- `BuffSystem.get_buffs_by_tag()` 方法（通用 API 保留）
- `openspec/specs/` 及 `openspec/changes/archive/` 中的规范文档（历史记录，非运行时）
- `score_shield_buff.gd.uid` 文件（随 .gd 删除后自然无用，可一并清理）
