## MODIFIED Requirements

### Requirement: Stage clear reward uses remaining HP instead of remaining turns
The stage clear reward SHALL use remaining HP × 1 = coins instead of `10 - count_round` coins. The fixed reward (+1 coin) and highest dice reward (highest_dice_num - 1 coins) SHALL remain unchanged.

#### Scenario: Stage clear with 4 HP remaining
- **WHEN** a stage is cleared with player HP at 4
- **THEN** the remaining HP reward SHALL be 4 coins

#### Scenario: Stage clear with 1 HP remaining
- **WHEN** a stage is cleared with player HP at 1
- **THEN** the remaining HP reward SHALL be 1 coin

#### Scenario: Stage clear with full HP
- **WHEN** a stage is cleared with player HP equal to max_hp (e.g., 6)
- **THEN** the remaining HP reward SHALL be 6 coins

#### Scenario: Total stage clear reward calculation
- **WHEN** a stage is cleared with HP at 3, fixed reward is 1, highest dice is 4
- **THEN** total coins SHALL be 3 (HP) + 1 (fixed) + 3 (highest_dice - 1) = 7 coins

### Requirement: Shop health potion
The shop SHALL offer a health potion that costs 3 coins and restores 2 HP (up to max_hp). This replaces or supplements the existing energy potion slot.

#### Scenario: Buying health potion
- **WHEN** player has 3+ coins and buys the health potion
- **THEN** player HP SHALL increase by 2 (capped at max_hp)
- **AND** 3 coins SHALL be deducted

#### Scenario: Health potion at near-full HP
- **WHEN** player HP is 4, max_hp is 6, and player buys health potion
- **THEN** player HP SHALL become 6 (4 + 2 = 6, at max_hp)

#### Scenario: Not enough coins for health potion
- **WHEN** player has fewer than 3 coins
- **THEN** the health potion button SHALL be disabled
