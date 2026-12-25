# Spec Delta

## ADDED Requirements

### Requirement: BOSS 选择随存档持久化

存档元信息 SHALL 携带 run 选中的 boss_id（与英雄同层持久化）；主菜单"继续"进入战局恢复流程时 SHALL 恢复该选择，使读档重建的 BOSS 形象、弱点门槛与固定诅咒取数与保存点的选中 BOSS 一致（见 slimes-and-bosses 域）。旧版本存档缺失该字段时 SHALL 回退默认 BOSS（混沌之王），不视为坏档。run 结束删除存档后，下一次新局的 BOSS 选择回到选人画面的默认态，SHALL NOT 继承上一局的选择。

#### Scenario: 继续游戏恢复选中

- **WHEN** 点击"继续"读取保存点存档
- **THEN** 战局按存档中的 boss_id 恢复 BOSS 选择，重建的 BOSS 形象与诅咒和退出前一致

#### Scenario: 旧档缺字段回退

- **WHEN** 读取不含 boss 选择字段的旧版本存档
- **THEN** 按混沌之王（默认 BOSS）恢复，正常进入战局

#### Scenario: 新局不继承旧选择

- **WHEN** 上一局结束（存档删除）后重新开始游戏进入选人画面
- **THEN** BOSS 行为默认选中态（第一格），确认后写入的选择与本局格子一致
