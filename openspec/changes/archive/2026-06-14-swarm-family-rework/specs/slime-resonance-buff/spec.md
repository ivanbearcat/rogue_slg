## MODIFIED Requirements

### Requirement: Slime resonance buff provides score bonus based on total slime count
The system SHALL provide a `slime_resonance` buff (post_attack_buff, ALWAYS lifecycle, price 5, common rarity, swarm family). When `process_buff()` is called after an attack, the buff SHALL read `Current.slime_die_sum` as the number of killed slimes. For each killed slime, the buff SHALL perform an independent 30% probability check. The total number of successful checks determines how many new slimes to spawn via `game_manager.spawn_slime_at_random_grid(count)`. If `slime_die_sum` is 0, the buff SHALL NOT spawn any slimes or display any float number effect.

#### Scenario: Kill 3 slimes with some successful checks
- **WHEN** `process_buff()` is called and `Current.slime_die_sum` is 3, and 2 of 3 independent 30% checks succeed
- **THEN** `game_manager.spawn_slime_at_random_grid(2)` SHALL be called

#### Scenario: No slimes killed
- **WHEN** `process_buff()` is called and `Current.slime_die_sum` is 0
- **THEN** no slimes SHALL be spawned and no float number effect SHALL be displayed

#### Scenario: Slime resonance uses public lock during processing
- **WHEN** `process_buff()` is called and the kill count is greater than 0 with successful checks
- **THEN** `"slime_resonance_buff"` SHALL be appended to `Current.public_lock_array` during spawning and removed after completion

## REMOVED Requirements

### Requirement: Slime resonance adds score based on alive slime count
**Reason**: Effect moved to swarm_overlord (潮涌霸主). The "每有1个史莱姆存活，以这次得分为基础，额外增加3%倍率的分数" mechanic is now the swarm overlord's effect.
**Migration**: swarm_overlord_buff.gd now implements `once_total_score × slime_count × 0.03` as its process_buff logic.
