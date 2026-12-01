## MODIFIED Requirements

### Requirement: move_attack_score_increase 重命名为 swift_amplify
buff_id 从 "move_attack_score_increase" 改为 "swift_amplify"，buff_name 从 "移动力击杀额外加分" 改为 "疾风增幅"。效果不变：攻击后，每有1点移动力，以这次得分为基础，额外增加5%倍率的分数。脚本文件从 move_attack_score_increase_buff.gd 重命名为 swift_amplify_buff.gd。所有引用（buff.json、game_manager.gd、测试文件）SHALL 同步更新。

#### Scenario: buff.json 中 id 已更新
- **WHEN** 读取 config/buff.json
- **THEN** 存在 buff_id 为 "swift_amplify" 的条目，不存在 "move_attack_score_increase"

#### Scenario: 脚本文件已重命名
- **WHEN** 检查 res://scripts/buff/swift_amplify_buff.gd
- **THEN** 文件存在且可正常加载

#### Scenario: 效果不变
- **WHEN** 玩家有移动力3，once_total_score 为 100，swift_amplify 触发
- **THEN** 额外增加 15 分（3 × 5% × 100）
