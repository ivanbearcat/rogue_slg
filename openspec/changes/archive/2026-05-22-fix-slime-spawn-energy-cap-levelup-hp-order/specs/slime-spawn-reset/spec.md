## ADDED Requirements

### Requirement: 关卡切换时重置史莱姆生成数量
系统在关卡切换时 SHALL 将 `Current.slime_create_num` 重置为基础值3，确保新关卡第一回合预生成的史莱姆数量正确。

#### Scenario: 8-10回合后过关，新关卡第一回合生成3个史莱姆
- **WHEN** 玩家在第8-10回合（slime_create_num=6）过关，触发关卡切换
- **THEN** 新关卡第一回合预生成3个史莱姆（而非6个）

#### Scenario: 关卡切换后第二回合开始正常应用回合加成
- **WHEN** 新关卡开始，玩家进入第二回合
- **THEN** `_turn_process` 正常重置 `slime_create_num=3` 并根据回合数和buff应用加成

### Requirement: 关卡切换时清空预生成史莱姆告警
系统在关卡切换时 SHALL 清除上一关残留的预生成史莱姆告警（warning标记），确保新关卡的告警仅对应新预生成的史莱姆。

#### Scenario: 过关后新关卡不显示旧告警
- **WHEN** 玩家过关，上一关有6个预生成史莱姆的warning标记
- **THEN** 新关卡开始时所有旧warning标记被清除，仅显示新预生成的3个史莱姆的warning
