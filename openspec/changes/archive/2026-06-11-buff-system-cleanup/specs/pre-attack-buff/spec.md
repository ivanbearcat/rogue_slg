## REMOVED Requirements

### Requirement: slime_attack_score_increase pre-attack buff注册
**Reason**: slime_attack_score_increase buff已删除，与slime_resonance核心逻辑相同仅系数不同且更弱更贵。保留slime_resonance作为swarm家族"史莱姆数量驱动攻击"的唯一代表。
**Migration**: 使用slime_resonance替代，同为swarm家族pre_attack时序的史莱姆数量驱动攻击buff。

### Requirement: kill_multiplier pre-attack buff注册
**Reason**: kill_multiplier buff已删除，与slime_percent_score_increase代码几乎一模一样（唯一区别是家族归属）。让"击杀驱动倍率"统一归swarm家族的slime_percent_score_increase。
**Migration**: 使用slime_percent_score_increase替代，效果相同（击杀史莱姆全骰型倍率+2%），属于swarm家族。
