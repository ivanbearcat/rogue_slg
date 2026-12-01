## 1. 嗜血战意(blood_fury)修改

- [x] 1.1 修改 `_apply_score_heal()` 删除blood_fury_count阈值降低逻辑（删除 `effective_threshold = maxi(1, effective_threshold - blood_fury_count * 5)` 及相关变量）
- [x] 1.2 修改 `_apply_score_heal()` 保留溢出保留分支，在while循环后添加封顶逻辑：`if blood_fury and accumulated > effective_threshold: accumulated = effective_threshold`
- [x] 1.3 修改 `config/buff.json` 中blood_fury的buff_price从10改为7
- [x] 1.4 修改 `scripts/buff/blood_fury_buff.gd` 删除阈值-5相关逻辑

## 2. 逆境翻盘(comeback_king)修改

- [x] 2.1 修改 `_apply_score_heal()` 删除逆境翻盘阈值降低逻辑（删除comeback_king相关的excess计算和阈值减3逻辑）
- [x] 2.2 修改 `_on_potion_button_pressed()` 添加逆境翻盘血瓶增效：`if BuffSystem.is_buff_registered("comeback_king") and Current.player_hp == 1: heal_amount = 2`
- [x] 2.3 重写 `scripts/buff/comeback_king_buff.gd` 效果为血瓶增效

## 3. 以战养战(sustain)修改

- [x] 3.1 修改 `_check_stage_clear()` 中以战养战回血公式：`sustain_heal = floori(sustain_slime_count / 3.0)` 替代 `sustain_heal = sustain_slime_count`
- [x] 3.2 删除以战养战回血中的生机霸主max_hp+2逻辑

## 4. 生机霸主(vitality_overlord)修改

- [x] 4.1 修改 `_check_stage_clear()` 在以战养战回血后添加霸主过关回血逻辑：`if hp < max_hp: hp += 1; else: max_hp += 1`
- [x] 4.2 删除 `_on_potion_button_pressed()` 中霸主max_hp+2逻辑
- [x] 4.3 重写 `scripts/buff/vitality_overlord_buff.gd` 效果为过关回血+满血成长
- [x] 4.4 确认删除所有"回血时max_hp+2"和"霸主×1.5增幅"的残留代码

## 5. 新增屠戮盛宴(mass_kill_heal)

- [x] 5.1 在 `config/buff.json` 新增mass_kill_heal条目：buff_id="mass_kill_heal", buff_name="屠戮盛宴", family="vitality", buff_type="post_attack_buff", buff_price=5, rarity="common", tags=["on_attack", "hp", "aggression"]
- [x] 5.2 创建 `scripts/buff/mass_kill_heal_buff.gd`：process_buff()中检查击杀数>3则回1HP
- [x] 5.3 确认mass_kill_heal在post_attack时序中正确触发

## 6. 文档更新

- [x] 6.1 更新 `all_buffs_doc.md` 中生机系BUFF表格：嗜血战意效果和价格、逆境翻盘效果、以战养战效果、生机霸主效果、新增屠戮盛宴
- [x] 6.2 更新 `openspec/specs/` 下对应的spec文件
- [x] 6.3 更新 `scripts/tooltip_formatter.gd` 中的BUFF名称映射（如需要）

## 7. 测试验证

- [x] 7.1 验证嗜血战意溢出保留(封顶)正确：阈值50累计60→获血瓶累计10；血瓶满时累计封顶50
- [x] 7.2 验证逆境翻盘HP=1时血瓶+2HP，HP>1时+1HP
- [x] 7.3 验证以战养战阶梯回血：3只→1HP，6只→2HP，9只→3HP，2只→0HP
- [x] 7.4 验证生机霸主过关hp+1/满血max_hp+1；确认无残留max_hp+2逻辑
- [x] 7.5 验证屠戮盛宴击杀>3回1HP，击杀≤3不回血，满血不回血
- [x] 7.6 运行现有buff测试确保无回归
