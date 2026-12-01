## ADDED Requirements

### Requirement: Global death immunity state
Current单例 SHALL 维护 `has_death_immunity: bool` 和 `death_immunity_used: bool` 两个变量。初始值均为false。

#### Scenario: Death immunity state initialization
- **WHEN** 新run开始
- **THEN** Current.has_death_immunity = false，Current.death_immunity_used = false

### Requirement: Death immunity granted by desperation overlord
绝境霸主(desperation_overlord)激活时 SHALL 设置 `Current.has_death_immunity = true`。仅首次激活时授予，不重复授予。

#### Scenario: Death immunity granted on overlord activation
- **WHEN** 绝境系≥4 buff首次满足条件，desperation_overlord自动注册
- **THEN** Current.has_death_immunity = true，Current.death_immunity_used = false

#### Scenario: Death immunity not re-granted
- **WHEN** Current.has_death_immunity已为true，绝境系购买第5个buff
- **THEN** has_death_immunity保持true，不重复触发授予逻辑

### Requirement: Death immunity consumption
game_manager的死亡判定逻辑 SHALL 在玩家即将死亡时检查：若`Current.has_death_immunity && !Current.death_immunity_used`，则消耗免死（`death_immunity_used = true`），玩家HP恢复至1，不死。

#### Scenario: Death immunity consumed on fatal damage
- **WHEN** 玩家HP将降至0或以下，且has_death_immunity=true且death_immunity_used=false
- **THEN** death_immunity_used = true，玩家HP设为1而非0，玩家不死亡

#### Scenario: Death immunity already used
- **WHEN** 玩家HP将降至0或以下，且death_immunity_used=true
- **THEN** 正常死亡流程，免死不生效

#### Scenario: No death immunity
- **WHEN** 玩家HP将降至0或以下，且has_death_immunity=false
- **THEN** 正常死亡流程

### Requirement: Death immunity is run-level persistent
免死效果 SHALL 在整个run中持续有效（跨关不重置），但一旦使用后不可恢复。

#### Scenario: Death immunity persists across stages
- **WHEN** 第1关中绝境霸主激活授予免死，第3关中玩家遭遇致命伤害
- **THEN** 免死生效，death_immunity_used=true
