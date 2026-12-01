## Requirements

### Requirement: four_color_resonance buff 定义
系统 SHALL 提供 `four_color_resonance` buff（buff_id=`four_color_resonance`，post_attack_buff，family=resonance，price=5）。该 buff 替代�?`resonance_echo`，效果为分数加成（不再是金币效果）�?
#### Scenario: buff 配置注册
- **WHEN** �?`config/buff.json` 加载 `four_color_resonance` 条目
- **THEN** �?`buff_type` SHALL �?`post_attack_buff`，`family` SHALL �?`resonance`，`buff_res` SHALL 指向 `res://scripts/buff/four_color_resonance_buff.gd`

### Requirement: 攻击范围�?4 色齐备时本次攻击 +100%
`four_color_resonance` �?`process_buff()` SHALL 统计攻击范围内（`Current.skill_attack_range`）不同颜色史莱姆的数量。当颜色�?�?4（绿、红、黄、蓝）时，SHALL �?`int(Current.once_total_score × 1.0)` 加分�?`Current.total_score` 并显示飘字。当颜色�?< 4 时，SHALL NOT 加分�?
#### Scenario: 4 色齐备触�?+100%
- **WHEN** 攻击范围内存在绿色、红色、黄色、蓝色史莱姆�?1 个，`Current.once_total_score` �?200
- **THEN** `four_color_resonance` SHALL �?`int(200 × 1.0) = 200` �?`Current.total_score`
- **AND** SHALL 显示飘字 "200"

#### Scenario: �?3 色不触发
- **WHEN** 攻击范围内存在绿色、红色、黄色史莱姆，无蓝色
- **THEN** `four_color_resonance` SHALL NOT 修改 `Current.total_score`

#### Scenario: 攻击范围外有�?4 色不触发
- **WHEN** 攻击范围内有绿、红、黄 3 色，攻击范围外有蓝色史莱�?- **THEN** 颜色判定 SHALL 仅计攻击范围内，颜色数为 3，SHALL NOT 触发

#### Scenario: 使用 public_lock 期间处理
- **WHEN** `four_color_resonance` �?`process_buff()` 执行且颜色数 �?4
- **THEN** `"four_color_resonance_buff"` SHALL 被追加到 `Current.public_lock_array`，加分完成后 SHALL 被移�?
### Requirement: 移除�?resonance_echo
`config/buff.json` SHALL NOT 再包�?`resonance_echo` 条目。`res://scripts/buff/resonance_echo_buff.gd` SHALL 被移除或重命名为 `four_color_resonance_buff.gd`�?
#### Scenario: resonance_echo 不再存在于配�?- **WHEN** 检�?`config/buff.json`
- **THEN** SHALL NOT 存在 `buff_id` �?`resonance_echo` 的条�?
#### Scenario: 旧存档容�?- **WHEN** 旧存档加载时遇到 `buff_id=resonance_echo`
- **THEN** 系统 SHALL 跳过该条目而不崩溃（容错处理）
