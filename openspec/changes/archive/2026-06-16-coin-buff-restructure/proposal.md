## Why

金币系(coin)的族系定位应聚焦于"金币数量转化为分数/资源"的核心循环，但当前`free_refresh_one_times`（免费刷新商店）和`tax_collector`（购买折扣）属于通用经济工具，与金币流的identity不匹配。移出这两个buff能让金币系主题更聚焦，同时通过新增buff和重命名让整个系更清晰一致。

## What Changes

- **族系变更**: `free_refresh_one_times` 从 coin 族系移出为无族系（`family: ""`）
- **族系变更**: `tax_collector` 从 coin 族系移出为无族系（`family: ""`）
- **新增buff**: `stand_guard`（站岗赏金）— 金币系，本回合没有移动过则金币+2
- **重命名**: `turn_coin_increase` → `triple_round_toll`（三合税），buff_name/buff_id/脚本文件名/测试引用全量更新
- **重命名**: `coin_attack_score_increase` → `coin_mirror_score`（金币镜像），buff_name/buff_id/脚本文件名/测试引用全量更新

## Capabilities

### New Capabilities
- `stand-guard-buff`: 新增金币系buff"站岗赏金"，检测英雄未移动状态，回合结束给予金币奖励

### Modified Capabilities
- `coin-family-buffs`: 金币系buff族系归属调整（移出2个非核心buff），2个buff重命名，金币系从8个buff变为7个buff

## Impact

- **config/buff.json**: 5条记录变更（2个family字段清空、2个buff_id+buff_name重命名、1个新增条目）
- **脚本文件**: 新增`stand_guard_buff.gd`，重命名2个脚本文件（`turn_coin_increase_buff.gd` → `triple_round_toll_buff.gd`，`coin_attack_score_increase_buff.gd` → `coin_mirror_score_buff.gd`）
- **脚本内容**: 新buff脚本、重命名脚本内部引用、Current.is_moved状态读取
- **测试代码**: `test_coin_buffs.gd`中的buff_id引用、测试函数名、断言需同步更新
- **game_manager.gd**: `tax_collector`引用处不受影响（仅按buff_id查询，id不变）
- **金币系霸主**: coin系7个buff ≥ 4，金元帝国激活条件不受影响
