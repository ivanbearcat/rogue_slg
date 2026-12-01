## Why

`dice_mastery` 是 resonance 家族中唯一一个不基于颜色、而基于"骰型种类数"（`Current.dice_type_count`）的 buff。家族其他成员（`color_resonance`、`rainbow_surge`、`resonance_chain`、`resonance_echo`、`chromatic_frenzy`）全部以史莱姆颜色为判定维度，唯独 `dice_mastery` 读取骰型种类数，破坏了家族的"颜色共鸣"叙事一致性。

同时，现有 `dice_mastery` 的触发条件（一次攻击触发 ≥2 种骰型 +20%、≥3 种 +40%）在数值上与家族内同类 buff（`hunt_pursuit` +35%、`color_resonance` +35%）竞争力不足，且触发难度偏高。

本次改造将 `dice_mastery` 重构为"纯色精通"，判定维度统一到颜色，采用三档阶梯加成（同色击杀 ≥3/+15%、≥4/+30%、≥5/+50%），使家族叙事一致并提供更高的天花板。

## What Changes

- **BREAKING**: `dice_mastery` buff 的判定逻辑从"骰型种类数（`Current.dice_type_count`）"改为"击杀的史莱姆中同一颜色的最大数量"
- **BREAKING**: `dice_mastery` buff 的效果从"≥2 种骰型 +20%、≥3 种 +40%"改为三档阶梯："同色击杀 ≥3 → +15%、≥4 → +30%、≥5 → +50%"，以 `Current.once_total_score` 为基数
- `dice_mastery` 的 `buff_name` 从"骰型精通"改为"纯色精通"
- `dice_mastery` 的 `buff_tooltip` 更新为"击杀的史莱姆中同色≥3只+15%，≥4只+30%，≥5只+50%"
- `buff.json` 中 `dice_mastery` 条目的 `buff_name` 和 `buff_tooltip` 字段同步更新
- `dice_mastery_buff.gd` 的 `process_buff()` 实现完全重写：遍历 `Current.all_enemy_array` 中在 `Current.skill_attack_range` 内的史莱姆，按颜色统计击杀数，取最大同色数匹配阶梯

## Capabilities

### New Capabilities

（无新增 capability）

### Modified Capabilities

- `dice-mastery`: 判定维度从骰型种类数改为击杀同色史莱姆数量；效果改为三档阶梯加成（+15%/+30%/+50%）；buff 名称改为"纯色精通"

## Impact

- **代码文件**: `scripts/buff/dice_mastery_buff.gd`（`process_buff()` 完全重写）
- **配置文件**: `config/buff.json`（`dice_mastery` 条目的 `buff_name`、`buff_tooltip` 字段更新）
- **测试文件**: `test/scripts/buff/test_resonance_buffs.gd`（`test_dice_mastery_buff` 用例重写，从 mock `dice_type_count` 改为 mock 史莱姆颜色和位置）
- **数据依赖**: 新实现依赖 `Current.all_enemy_array`、`Current.skill_attack_range`、`Tools.fetch_slime_scene()` 和颜色映射字典，这些在攻击结算时均已可用（`post_attack_buff` 时序下被击杀的史莱姆仍在数组中，仅播放了 die 动画）
- **无 API 变更**: `Buff` 基类接口不变，`BuffSystem` 管线不变，`Current` autoload 不新增字段
- **家族影响**: 改造后 `dice_mastery` 与 `color_resonance`（全同色 +35%）形成梯度互补：`color_resonance` 奖励小范围全同色，`dice_mastery` 奖励大范围多同色击杀；与 `rainbow_surge`（奖多色）形成对偶
