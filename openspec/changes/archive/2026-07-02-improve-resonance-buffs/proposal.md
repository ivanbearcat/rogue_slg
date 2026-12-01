## Why

共鸣系 (resonance) BUFF 存在多项设计与实现缺陷：颜色判定范围三套标准（攻击范围 vs 全场）导致玩家无法形成稳定策略预期；`resonance_chain` 叠层条件过宽且无上限，2-3 回合即可失控；`color_resonance` 单个史莱姆即触发违反"共鸣"语义；`resonance_echo` 是金币效果却归入分数系，对领主累积零贡献；`resonance_overlord` 的 ramp 按"次"叠加而非按"关"，与设计意图不符且执行顺序存在隐藏耦合。本次变更统一判定范围、重做两个核心 buff、替换定位混乱的 echo、修复触发条件，并清理性能与测试遗留问题。

## What Changes

- **统一颜色判定范围**：所有共鸣系基于颜色的 buff（`color_resonance`、`rainbow_surge`、`resonance_chain`、`chromatic_frenzy`、新的四色共鸣）SHALL 统一使用 `Current.skill_attack_range`（攻击范围）作为颜色判定来源，不再使用 `Current.all_enemy_array`（全场）。`rainbow_surge` 和 `color_resonance` 已符合，无需改动。
- **resonance_chain 重做（延迟叠层，方案 B）**：**BREAKING**。触发条件改为"本次攻击触发了同色类骰型（`tongse`/`tongdui`/`tongshun`）"→ 下次攻击 +10% 倍率（叠层无上限）；本次攻击未触发同色类骰型 → 叠层 -10%（最低 0%）。叠层在本次攻击结束后调整，效益作用于下一次攻击。
- **color_resonance 触发条件修正**：触发条件从 `colors.size() > 0 且全同色` 改为 `colors.size() >= 2 且全同色`。单个史莱姆不再触发"同色共鸣"。
- **resonance_echo 替换为四色共鸣 (four_color_resonance)**：**BREAKING**。移除原 `resonance_echo`（金币效果）。新增 `four_color_resonance`：post_attack 时序，攻击范围内存在 4 种不同颜色的史莱姆时，本次攻击 +100% 倍率。family 仍为 `resonance`。
- **resonance_overlord 重做（永久叠层，方案 B）**：**BREAKING**。效果改为：每触发一次共鸣系 BUFF 的 `process_buff` 且产生正向得分贡献 → `resonance_ramp += 0.01`（永久，无上限，不随关卡重置）；下次攻击 post_attack 时，额外获得 `once_total_score × resonance_ramp` 的得分。移除原有的"每关 +5% 上限 50%"逻辑与"≥4 才激活"门槛（改为只要存在正向贡献即累加；领主自身仍 auto_activate 注册）。
- **fetch_slime_scene 正则缓存**：`Tools.fetch_slime_scene` SHALL 缓存编译后的 `RegEx` 实例，避免每次调用重新编译。
- **chromatic_frenzy 测试注释清理**：移除测试中"每回合 1 个史莱姆变色"的过时注释，对齐实现（无变色逻辑）。

## Capabilities

### New Capabilities
- `resonance-color-scope`: 共鸣系颜色判定范围统一标准——所有基于颜色的 resonance buff SHALL 使用 `skill_attack_range` 判定；包含 `color_resonance` 触发需 ≥2 个同色史莱姆的规范。
- `resonance-chain-delayed`: `resonance_chain` 延迟叠层重做——基于同色类骰型触发判定，叠层作用于下次攻击，未触发则衰减。
- `four-color-resonance`: `four_color_resonance` 新 buff——攻击范围内 4 色齐备时本次攻击 +100%，替代原 `resonance_echo`。
- `resonance-overlord-delayed`: `resonance_overlord` 永久叠层重做——正向贡献累加 1% 永久 ramp，效益延迟至下次攻击。

### Modified Capabilities
- `chromatic-frenzy`: 判定范围从 `all_enemy_array` 改为 `skill_attack_range`；确认无变色副作用。
- `resonance-tradeoff-buffs`: 移除 `resonance_echo` 需求（被 `four-color-resonance` 替代）。
- `buff-overlord`: `resonance_overlord` 效果从"累积 × ramp（每关 +5% 上限 50%、≥4 激活）"变更为"永久 ramp 每次正向贡献 +1%、延迟至下次攻击、无上限"。

## Impact

- **代码文件**：
  - `scripts/buff/resonance_chain_buff.gd`（重写 process_buff 逻辑、新增跨攻击叠层状态）
  - `scripts/buff/color_resonance_buff.gd`（触发条件 `>= 2`）
  - `scripts/buff/resonance_echo_buff.gd`（重命名为 `four_color_resonance_buff.gd` 并重写）
  - `scripts/buff/resonance_overlord_buff.gd`（重写为延迟永久叠层）
  - `scripts/buff/chromatic_frenzy_buff.gd`（判定范围改为 `skill_attack_range`）
  - `scripts/autoload/tools.gd`（`fetch_slime_scene` 正则缓存）
  - `scripts/autoload/buff_system.gd`（`_track_family_contribution` 中 resonance_ramp 累加逻辑调整：改为按正向贡献 +0.01、移除 ≥4 门槛与 0.50 上限、`clear_stage_buff` 不再重置 `resonance_ramp`）
- **配置**：`config/buff.json`——移除 `resonance_echo` 条目，新增 `four_color_resonance` 条目（post_attack、price、family=resonance）。
- **测试**：`test/scripts/buff/test_resonance_buffs.gd`——重写 `test_resonance_chain_buff`、`test_resonance_echo_buff`（改为 `test_four_color_resonance_buff`）、`test_resonance_overlord_buff`；修正 `test_color_resonance_buff` 单色用例；清理 `test_chromatic_frenzy_buff` 注释。
- **存档兼容**：**BREAKING**——旧存档若持有 `resonance_echo` buff 将无法找到对应脚本；`resonance_chain` 的 `_chain_count` 语义变更。需在 game_manager 的 buff 加载处对旧 buff_id 做容错跳过或迁移。
- **UI/Tooltip**：`scripts/tooltip_formatter.gd` 中 `resonance_echo` 相关展示需更新为 `four_color_resonance`。
