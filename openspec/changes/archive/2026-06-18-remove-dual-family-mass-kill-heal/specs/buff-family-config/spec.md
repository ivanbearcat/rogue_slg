## MODIFIED Requirements

### Requirement: Buff family classification

The buff system SHALL support exactly 8 families: swarm, coin, resonance, desperation, vitality, hunt, swift, evolution. The families "slaughter" and "combo" SHALL NOT exist. No buff SHALL belong to more than one family (the family field SHALL be a single string, not a comma-separated list).

#### Scenario: Former dual-family buff with slaughter updates
- **WHEN** mass_kill_heal (屠戮盛宴) is loaded
- **THEN** its family field SHALL be `"vitality"` (single family) and it SHALL contribute to vitality family count only

#### Scenario: Hunt overlord activation threshold unchanged
- **WHEN** hunt family count reaches 4 or more
- **THEN** hunt overlord SHALL activate with its existing effect (猎杀系得分额外+15%)

#### Scenario: Vitality overlord activation includes mass_kill_heal
- **WHEN** mass_kill_heal is registered and vitality family count reaches 4 or more
- **THEN** vitality overlord SHALL activate with its existing effect (过关时hp+1；若满血则max_hp+1)

## REMOVED Requirements

### Requirement: Dual-family buff support
**Reason**: mass_kill_heal was the only dual-family buff. Dual-family support added unnecessary complexity (split(",") logic in 3 locations) for a single buff. The buff's effect (heal HP) aligns with vitality, not hunt.
**Migration**: mass_kill_heal's family changed from `"vitality,hunt"` to `"vitality"`. All comma-split logic in BuffSystem.get_family_count(), _track_family_contribution(), and TooltipFormatter.format_buff() is replaced with direct string comparison.
