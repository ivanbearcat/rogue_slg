## REMOVED Requirements

### Requirement: 共鸣回声BUFF (resonance_echo)
**Reason**: `resonance_echo` 是金币效果却归入分数系 (resonance) 家族，对共鸣霸主的累积零贡献，定位混乱。已被新的 `four_color_resonance`（四色共鸣，攻击范围内 4 色齐备时本次攻击 +100% 分数加成）替代。
**Migration**: 玩家若需"多色奖励"策略，应使用 `four_color_resonance`（post_attack，分数加成）或 `rainbow_surge`（post_attack，每色 +10%）。原 `resonance_echo` 的金币增减效果不再提供；如需金币系 buff，参考 coin 家族（如 `coin_storm`、`mint_press`）。旧存档加载 `buff_id=resonance_echo` 时系统 SHALL 跳过该条目而不崩溃。
