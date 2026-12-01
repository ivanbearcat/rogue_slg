## MODIFIED Requirements

### Requirement: Point lock buff applies to current turn slimes
点数锁定buff（one_lock~six_lock）SHALL确保每回合生成的史莱姆中至少有1个对应点数的骰子。当多个点数锁定buff同时激活时，每个锁定SHALL分别应用到当前回合新生成的不同史莱姆上，而非跨回合累积的旧史莱姆。

#### Scenario: Single point lock buff active
- **WHEN** 玩家拥有one_lock buff，且当前回合生成3个史莱姆
- **THEN** 当前回合生成的第1个史莱姆的骰子点数SHALL被设置为1点

#### Scenario: Multiple point lock buffs active
- **WHEN** 玩家同时拥有one_lock、two_lock、three_lock三个buff，且当前回合生成3个史莱姆
- **THEN** 当前回合生成的3个史莱姆的骰子点数SHALL分别被设置为1点、2点、3点

#### Scenario: More locks than slimes
- **WHEN** 玩家同时拥有one_lock~six_lock共6个buff，但当前回合只生成3个史莱姆
- **THEN** 当前回合生成的前3个史莱姆SHALL分别被设置为1点、2点、3点，剩余3个锁定不生效

#### Scenario: Point lock after previous turn slimes survive
- **WHEN** 玩家拥有two_lock buff，上一回合有2个史莱姆存活，当前回合生成3个新史莱姆
- **THEN** 当前回合生成的第1个新史莱姆SHALL被设置为2点，上一回合存活的史莱姆SHALL不被修改