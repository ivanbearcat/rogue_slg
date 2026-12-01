## 1. 基础架构：Buff 基类与 buff_system 联动支持

- [x] 1.1 修改 `scripts/buff/buff.gd`：新增 `family: String`、`tags: Array`、`requires: Array` 属性，从 `buff_meta` 中读取并缓存（默认值 family="" tags=[] requires=[]）
- [x] 1.2 修改 `scripts/autoload/buff_system.gd`：新增 `get_family_count(family_name: String) -> int` 方法，遍历所有已注册 Buff 数组统计同族数量
- [x] 1.3 修改 `scripts/autoload/buff_system.gd`：新增 `get_buffs_by_tag(tag: String) -> Array` 方法
- [x] 1.4 修改 `scripts/autoload/buff_system.gd`：新增 `is_requires_satisfied(buff: Buff) -> bool` 方法，检查 buff.requires 中每个 buff_id 是否已在系统中注册
- [x] 1.5 修改 `scripts/autoload/buff_system.gd`：在 `set_*_buff()` 方法中，注册后调用 `is_requires_satisfied()`，若不满足则标记 buff 为 `dormant`（新增 `is_dormant: bool` 属性），不执行 `set_buff()`
- [x] 1.6 修改 `scripts/autoload/buff_system.gd`：在每个 `do_*_buff()` 方法中，遍历 Buff 前先检查沉睡 Buff 的 requires 是否已满足，若满足则执行 `set_buff()` 并取消 dormant 标记

## 2. 族主 ×1.5 乘法机制

- [x] 2.1 修改 `scripts/autoload/buff_system.gd`：在每个 `do_*_buff()` 方法中，遍历前记录 `Current.total_score` 快照，每个 Buff 执行后按 family 累计差值到 `family_accumulation: Dictionary`（{family: accumulated_score}）
- [x] 2.2 修改 `scripts/autoload/buff_system.gd`：在 `do_*_buff()` 遍历完所有 Buff 后，检查每族是否满足族主条件（同族已激活 Buff≥4 且该族族主已注册），若满足则追加 `family_accumulation[family] × 0.5` 到 `Current.total_score`
- [x] 2.3 新增族主激活飘字效果：在追加 ×1.5 分数时，调用 `EffectManager.float_number_effect()` 显示 "×1.5" 飘字

## 3. 更新现有 buff.json 配置

- [x] 3.1 为 `config/buff.json` 中所有 42 个现有 Buff 添加 `family` 字段，按以下分配：
  - swarm: slime_plus_one, slime_sum_score_increase, slime_attack_score_increase, slime_resonance, thorn_armor
  - coin: turn_coin_increase, coin_attack_score_increase, free_refresh_one_times, slime_sum_score_increase(共享)
  - resonance: color_resonance, dice_master, green_lock, red_lock, blue_lock, yellow_lock, one_lock, two_lock, three_lock, four_lock, five_lock, six_lock, color_chaos(debuff中)
  - combo: combo_storm, kill_combo, position_master, movement_plus_one, move_attack_score_increase, full_range_slime_double_score, drop_hunter
  - desperation: late_bloom, life_barrier, iron_wall, sturdy, point_guard, type_guard, score_shield
- [x] 3.2 为所有 42 个现有 Buff 添加 `tags` 字段（按5维标签体系分配）
- [x] 3.3 为需要 requires 的现有 Buff 添加 `requires` 字段（大部分为空数组，少数如 drop_bonus 可选配）

## 4. 新增 14 个 Buff 脚本

- [x] 4.1 新增 `scripts/buff/swarm_heart_buff.gd`：潮涌系，requires=[slime_plus_one]，每有3个存活史莱姆额外生成1个
- [x] 4.2 新增 `scripts/buff/slime_explosion_buff.gd`：潮涌系，攻击时每有5个存活史莱姆+20%
- [x] 4.3 新增 `scripts/buff/tide_crusher_buff.gd`：潮涌系，requires=[slime_plus_one]，存活≥8时+50%
- [x] 4.4 新增 `scripts/buff/swarm_overlord_buff.gd`：潮涌系族主，族内≥4时激活×1.5（process_buff为空，逻辑在buff_system中处理）
- [x] 4.5 新增 `scripts/buff/mint_press_buff.gd`：铸币系，requires=[slime_plus_one]，每次击杀+1金币
- [x] 4.6 新增 `scripts/buff/golden_touch_buff.gd`：铸币系，requires=[turn_coin_increase]，每5金币+15%
- [x] 4.7 新增 `scripts/buff/coin_storm_buff.gd`：铸币系，金币≥8时回合结束额外得目标分3%
- [x] 4.8 新增 `scripts/buff/tax_collector_buff.gd`：铸币系，购买Buff后下次攻击+25%
- [x] 4.9 新增 `scripts/buff/gold_empire_buff.gd`：铸币系族主，族内≥4时激活×1.5
- [x] 4.10 新增 `scripts/buff/rainbow_surge_buff.gd`：共鸣系，击杀4色各1时+35%
- [x] 4.11 新增 `scripts/buff/resonance_chain_buff.gd`：共鸣系，requires=[color_resonance]，同色触发后下回合+15%叠层
- [x] 4.12 新增 `scripts/buff/dice_harmony_buff.gd`：共鸣系，requires=[dice_master]，≥3种骰型+30%
- [x] 4.13 新增 `scripts/buff/resonance_overlord_buff.gd`：共鸣系族主，族内≥4时激活×1.5
- [x] 4.14 新增 `scripts/buff/rush_strike_buff.gd`：连击系，requires=[movement_plus_one]，移动≥3格+25%
- [x] 4.15 新增 `scripts/buff/combo_frenzy_buff.gd`：连击系，requires=[combo_storm]，连击≥3回合+20%
- [x] 4.16 新增 `scripts/buff/combo_overlord_buff.gd`：连击系族主，族内≥4时激活×1.5
- [x] 4.17 新增 `scripts/buff/crisis_power_buff.gd`：绝境系，requires=[life_barrier]，HP≤2时+50%
- [x] 4.18 新增 `scripts/buff/curse_burner_buff.gd`：绝境系，每debuff+12%
- [x] 4.19 新增 `scripts/buff/desperation_overlord_buff.gd`：绝境系族主，族内≥4时激活×1.5

## 5. 新增 Buff JSON 配置

- [x] 5.1 在 `config/buff.json` 中添加 14 个新 Buff 条目（含 buff_id/buff_name/buff_icon/buff_tooltip/buff_res/buff_type/buff_price/family/tags/requires）
- [x] 5.2 新增 Buff 的 buff_icon 暂用 `res://icon.svg` 占位

## 6. 联动视觉效果

- [x] 6.1 在 `scripts/autoload/buff_system.gd` 的 `_ready()` 中创建 `synergy_overlay`（Control 节点），作为 game_manager.buff_container 的兄弟节点
- [x] 6.2 新增 `_update_synergy_lines()` 方法：遍历所有已注册且非 dormant 的 Buff，计算同族连线和依赖连线，创建/更新 Line2D
- [x] 6.3 同族连线：Line2D color=Color(1,1,1,0.5) width=2，连接同族 Buff 的 buff_texture 中心点
- [x] 6.4 依赖连线：Line2D color=Color(1,0.84,0,0.5) width=2，连接 requires 关系的 Buff 图标
- [x] 6.5 族主光环：族主激活时，该族所有 buff_texture.modulate 脉冲动画（tween modulate.a 0.8→1.2 循环）
- [x] 6.6 在 `set_*_buff()` 和 `clear_*_buff()` 后调用 `_update_synergy_lines()` 更新连线

## 7. 调试面板更新

- [x] 7.1 修改 `scripts/ui/buff_debug_panel.gd`：新增 Buff 按钮的 tooltip 中显示 family/tags/requires 信息
- [x] 7.2 修改 `scripts/ui/buff_debug_panel.gd`：新增 14 个 Buff 的按钮（自动从 buff.json 加载，无需手动添加）

## 8. 验证与修复

- [x] 8.1 使用 `godot_validate_script` 验证所有新增 Buff 脚本无语法错误
- [x] 8.2 运行游戏验证：购买现有 Buff 时 family/tags/requires 正确加载
- [x] 8.3 运行游戏验证：购买 requires Buff 时依赖检查正常（不满足时 dormant，满足后激活）
- [x] 8.4 运行游戏验证：族主 ×1.5 乘法正确计算
- [x] 8.5 运行游戏验证：联动连线正确渲染