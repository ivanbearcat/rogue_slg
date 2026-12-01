## MODIFIED Requirements

### Requirement: Pre-attack buff event SHALL be emitted before attack resolves
The `do_pre_attack_buff` event SHALL be emitted via EventBus in `skill_system.gd`'s `skill_attack()` function, before the attack scoring and damage are applied. This enables buffs to modify game state (e.g., adjust scores, apply conditions) prior to the attack resolving. The attack scoring SHALL now include the drop slot dice in the input array, and only dice forming the highest-scoring combination SHALL contribute to the score — all other dice SHALL drop.

#### Scenario: Skill attack triggers pre-attack buff event with drop slot dice included
- **WHEN** `skill_attack()` is called to execute an attack
- **THEN** `EventBus.event_emit("do_pre_attack_buff")` SHALL be called before `Current.total_score` is modified
- **AND** the scoring input SHALL include killed slimes' dice plus the drop slot dice (if any)

#### Scenario: Skill attack resolves with drop slot dice consumed
- **WHEN** `skill_attack()` resolves and the drop slot dice is part of the best combination
- **THEN** the drop slot dice SHALL be consumed (removed from the drop slot)
- **AND** remaining unmatched dice SHALL drop for player selection

#### Scenario: Skill attack resolves with drop slot dice not consumed
- **WHEN** `skill_attack()` resolves and the drop slot dice is NOT part of the best combination
- **THEN** the drop slot dice SHALL become dropped dice along with other unmatched dice
- **AND** player SHALL select one from all dropped dice to keep in the drop slot

## REMOVED Requirements

### Requirement: None dice type scoring
**Reason**: Replaced by drop slot mechanism — dice that don't form any combination now drop instead of scoring with "none" multiplier
**Migration**: The `_count_none()` method in `scoring_algorithm.gd`, the `none_percent` variable in `current.gd`, the none row in `dice_multiplier.json`, the `disable_none` debuff in `debuff.json`, and the none-related cards in `card_level_up.json` SHALL all be removed