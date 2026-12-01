## 1. 基础设施搭建

- [x] 1.1 创建 `scenes/tooltip_popup.tscn` 场景：PanelContainer(top_level=true) → MarginContainer(content_margin_all=8) → RichTextLabel(bbcode_enabled=true, fit_content=true, custom_minimum_size.x=250, autowrap_mode=WORD_SMART, scroll_active=false, mouse_filter=IGNORE)，视觉风格沿用tooltip.tres的StyleBoxFlat（黑色背景0.98透明度、白色3px边框、8px圆角）
- [x] 1.2 创建 `scripts/autoload/tooltip_manager.gd`：extends CanvasLayer，实例化tooltip_popup.tscn，提供show_tooltip(node, bbcode_text, offset)/show_tooltip_at(position, bbcode_text)/hide_tooltip()接口，viewport边界自适应位置，全局唯一popup实例
- [x] 1.3 注册TooltipManager为autoload（project.godot中添加autoload配置）
- [x] 1.4 创建 `scripts/rich_tooltip.gd` 脚本组件：extends TextureRect，存储_rich_tooltip_text变量，提供set_rich_tooltip(bbcode_text)方法，自动连接mouse_enter/mouse_exit信号调用TooltipManager.show_tooltip/hide_tooltip

## 2. TooltipFormatter工具类

- [x] 2.1 创建 `scripts/tooltip_formatter.gd` 静态工具类，定义颜色常量：FAMILY_COLORS（swarm=#8BC34A, coin=#FFD700, resonance=#42A5F5, combo=#FF7043, desperation=#AB47BC）、FAMILY_NAMES（swarm→蜂群, coin→铸币, resonance→共鸣, combo→连击, desperation→绝境）、TAG_COLOR=#AAAAAA、INCREASE_COLOR=#0fff5b、DECREASE_COLOR=#cc0808、ELITE_COLOR=#cc0808、BOSS_COLOR=#AB47BC
- [x] 2.2 实现数值自动着色函数 `_colorize_numbers(text, default_tendency)`：正则匹配+/-符号（+N/+N%→绿色, -N/-N%→红色）、增加/减少关键词匹配（增加/提升/强化/额外增加→绿色, 减少/下降/损失/禁用/扣→红色），default_tendency为"buff"时默认绿色、为"debuff"时默认红色
- [x] 2.3 实现 `format_buff(buff_meta)` 函数：[img=24]{buff_icon}[/img] + [b][font_size=18]{buff_name}[/font_size][/b] → [color={family_color}]{family_cn}系[/color] → 数值着色描述文本 → [color=#AAAAAA]标签列表[/color]
- [x] 2.4 实现 `format_debuff(debuff_meta)` 函数：[img=24]{debuff_icon}[/img] + [color=#cc0808]▼ 减益[/color] + [b][font_size=18]{debuff_name}[/font_size][/b] → 数值着色（倾向红色）描述文本
- [x] 2.5 实现 `format_coin_skill(skill_meta)` 函数：[img=24]{coin_skill_icon}[/img] + [b][font_size=18]{coin_skill_name}[/font_size][/b] → 数值着色描述文本
- [x] 2.6 实现 `format_elite_slime(is_boss, gate_type, gate_count, dice_point)` 函数：[color=#cc0808]★ 精英史莱姆[/color]或[color=#AB47BC]★ BOSS史莱姆[/color] → [color=#FFD700]需要: {gate_cn} ×{count}[/color] → 骰子: [b]{point}点[/b]

## 3. Buff/Debuff Tooltip改造

- [x] 3.1 改造 `scenes/buff_texture.tscn`：添加RichTooltip脚本，移除tooltip_text占位符（"1"）和tooltip.tres主题引用
- [x] 3.2 改造 `scenes/debuff_texture.tscn`：添加RichTooltip脚本，移除tooltip_text占位符（"分数下降"）和tooltip.tres主题引用
- [x] 3.3 批量改造所有buff脚本的tooltip赋值：`buff_texture.tooltip_text = buff_meta["buff_tooltip"]` → `buff_texture.set_rich_tooltip(TooltipFormatter.format_buff(buff_meta))`，涉及约40个buff脚本（slime_plus_one_buff, battle_fury_buff, coin_storm_buff, color_resonance_buff, combo_frenzy_buff, swarm_heart_buff, swarm_overlord_buff, coin_attack_score_increase_buff, gold_empire_buff, golden_touch_buff, tax_collector_buff, resonance_chain_buff, resonance_overlord_buff, rush_strike_buff, combo_storm_buff, combo_overlord_buff, crisis_power_buff, desperation_overlord_buff, comeback_king_buff, deadline_walker_buff, drop_bonus_buff, drop_hunter_buff, slime_attack_score_increase_buff, slime_sum_score_increase_buff, slime_percent_score_increase_buff, slime_base_score_increase_buff, slime_resonance_buff, slime_explosion_buff, slime_plus_one_buff, power_slime_plus_one_buff, power_attack_score_increase_buff, attack_power_slime_score_increase_buff, dice_master_buff, dice_harmony_buff, movement_plus_one_buff, move_attack_score_increase_buff, iron_wall_buff, iron_stomach_buff, sturdy_buff, sustain_buff, thorn_armor_buff, free_refresh_one_times_buff, full_range_slime_double_score_buff, turn_coin_increase_buff, war_supply_buff, late_bloom_buff, vitality_overlord_buff, mint_press_buff, point_lock_buff, position_master_buff, tide_crusher_buff, color_lock_buff, rainbow_surge_buff, curse_burner_buff, max_power_puls_one_buff, score_shield_buff, life_barrier_buff, turn_plus_one_buff）
- [x] 3.4 批量改造所有debuff脚本的tooltip赋值：`debuff_texture.tooltip_text = buff_meta["debuff_tooltip"]` → `debuff_texture.set_rich_tooltip(TooltipFormatter.format_debuff(buff_meta))`，涉及约20个debuff脚本（disable_one_buff, disable_two_buff, disable_three_buff, disable_four_buff, disable_five_buff, disable_six_buff, disable_duizi_buff, disable_shunzi_buff, disable_tongse_buff, disable_tongdui_buff, disable_tongshun_buff, current_score_down_buff, target_score_up_buff, move_down_buff, dice_decay_buff, no_power_slime_buff, no_drop_slot_buff, slime_current_score_down_buff, slime_move_buff, power_current_score_down_buff, drop_penalty_buff, attack_score_down_buff, score_cap_buff, fragile_buff, armor_break_buff, reroll_slime_buff, color_chaos_buff）
- [x] 3.5 特殊处理 `scripts/buff/type_guard_buff.gd`：tooltip追加动态文本"（免疫X）"，改为 `set_rich_tooltip(TooltipFormatter.format_buff(buff_meta, extra_text="（免疫" + _type_names[_immune_type] + "）"))`
- [x] 3.6 特殊处理 `scripts/buff/point_guard_buff.gd`：同上，追加"（免疫X点）"动态文本

## 4. Game Manager Tooltip改造

- [x] 4.1 改造商店buff图标tooltip（3处）：`buff_shop_icon_1/2/3.tooltip_text = shop_buff_1/2/3["buff_tooltip"]` → `TooltipManager.set_tooltip(buff_shop_icon_1/2/3, TooltipFormatter.format_buff(shop_buff_1/2/3))`
- [x] 4.2 改造商店金币技能图标tooltip（1处）：`shop_coin_skill_icon.tooltip_text = shop_coin_skill_row["coin_skill_tooltip"]` → `TooltipManager.set_tooltip(shop_coin_skill_icon, TooltipFormatter.format_coin_skill(shop_coin_skill_row))`
- [x] 4.3 改造技能替换按钮tooltip（3处）：`replace_skill_1/2/3.tooltip_text = name + ": " + tooltip` → `TooltipManager.set_tooltip(replace_skill_1/2/3, TooltipFormatter.format_coin_skill(Current.coin_skill_array_dict[0/1/2]))`
- [x] 4.4 改造金币技能按钮tooltip（6处）：`coin_skill_1/2/3.tooltip_text = row["coin_skill_tooltip"]` → `TooltipManager.set_tooltip(coin_skill_1/2/3, TooltipFormatter.format_coin_skill(row))`
- [x] 4.5 改造难度图标tooltip（1处）：`difficulty_icon.tooltip_text = current_stage_info.get("stage_type", "普通")` → `TooltipManager.set_tooltip(difficulty_icon, "[b]" + stage_type_text + "[/b]")`

## 5. 精英/Boss史莱姆Tooltip改造

- [x] 5.1 改造 `scripts/slime_small.gd`：移除 `_elite_tooltip_label` 变量声明和 `_create_elite_tooltip()` 函数
- [x] 5.2 改造 `_on_area_2d_mouse_entered()`：将 `_create_elite_tooltip() + _elite_tooltip_label.visible = true` 替换为 `TooltipManager.show_tooltip_at(self.global_position + Vector2(-80, -40), TooltipFormatter.format_elite_slime(is_boss, gate_type, gate_count, dice_point))`
- [x] 5.3 改造 `_on_area_2d_mouse_exited()`：将 `_elite_tooltip_label.visible = false` 替换为 `TooltipManager.hide_tooltip()`

## 6. 其他Tooltip改造

- [x] 6.1 改造 `scripts/ui/buff_debug_panel.gd`：将button.tooltip_text的纯文本拼接改为使用TooltipFormatter.format_buff/format_debuff格式化，包含家族着色和标签高亮
- [x] 6.2 改造 `scripts/ui/drop_selection_ui.gd`：将 `button.tooltip_text = dice[0] + " " + str(dice[1])` 改为BBCode格式tooltip

## 7. 测试与验证

- [ ] 7.1 运行游戏，hover查看各种buff tooltip，确认BBCode渲染正确（图标显示、绿色增加数值、红色减少数值、粗体名称）
- [ ] 7.2 验证家族颜色：hover查看不同家族的buff，确认每个家族名显示对应颜色（蜂群=浅绿, 铸币=金, 共鸣=蓝, 连击=橙红, 绝境=紫）
- [ ] 7.3 验证标签高亮：hover查看带tags的buff，确认标签以灰色粗体显示
- [ ] 7.4 验证debuff tooltip：确认红色"▼ 减益"标识、数值倾向红色着色
- [ ] 7.5 验证coin_skill tooltip：确认图标显示、数值着色正确
- [ ] 7.6 验证精英/Boss tooltip：确认BBCode格式正确、门槛信息着色、固定位置显示在史莱姆上方
- [ ] 7.7 验证tooltip位置自适应：将节点移到屏幕边缘，确认tooltip不超出viewport边界
- [ ] 7.8 验证TooltipManager全局唯一：快速在不同tooltip节点间移动鼠标，确认同一时刻只有一个tooltip弹窗