## REMOVED Requirements

### Requirement: crisis_power buff
**Reason**: 与desperation系其他buff定位重叠，删除以精简buff池
**Migration**: 从buff.json删除条目，删除scripts/buff/crisis_power_buff.gd脚本文件

### Requirement: current_score_down的pre_hero_turn时序版本
**Reason**: debuff.json中存在两条current_score_down记录，pre_hero_turn版本与pre_enemy_turn版本重复
**Migration**: 删除debuff.json中debuff_type为"pre_hero_turn_buff"的current_score_down条目，保留"pre_enemy_turn_buff"版本。脚本文件current_score_down_buff.gd无需修改（两个版本共用同一脚本）
