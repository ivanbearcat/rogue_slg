## MODIFIED Requirements

### Requirement: Undo move rolls back buff side effects
When undoing a move, the system SHALL reverse any score changes caused by `do_post_hero_move_buff`, and SHALL pair-rollback the run's earned-score accumulator so that the rolled-back score delta is not counted as permanently earned.

#### Scenario: Buff score delta rolled back
- **WHEN** the undo move button is pressed AND `do_post_hero_move_buff` had previously changed `Current.total_score`
- **THEN** the score delta (total_score after move - total_score before move) SHALL be subtracted from `Current.total_score`
- **AND** the earned-score accumulator SHALL be restored to the value recorded at move start, so the rolled-back delta is not counted as earned

#### Scenario: No buff effects to roll back
- **WHEN** the undo move button is pressed AND `do_post_hero_move_buff` had no registered buffs
- **THEN** `Current.total_score` SHALL remain unchanged
- **AND** the earned-score accumulator SHALL remain unchanged
