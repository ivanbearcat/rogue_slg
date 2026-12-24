# Tasks

## 1. BuffSystem 封印态查询/吸收入口

- [ ] 1.1 新增 `is_point_sealed(point)` / `is_type_sealed(type)` 查询：扫描 ELITE/STAGE 管线中封印类实例，按 `data.disabled_types`/封印列表匹配目标；多封印并存打印告警并取首条。验证：headless 单测（test/scripts/buff/）——施加 type_seal_tongshun 后 `is_type_sealed("tongshun")` 为 true、其余骰型为 false；清除后为 false
- [ ] 1.2 新增 `absorb_base_delta(point, delta)` / `absorb_type_delta(type, delta)`：封印态并入活动封印实例记账（点数记账值 / 倍率表记账整列逐档，沿用 `_modifiy_value` 取整口径）并返回 true；未封印返回 false 且不触碰任何状态。验证：单测——封印同顺时 `absorb_type_delta("tongshun", 6)` 返回 true 且 `Current.tongshun_percent` 保持 0、倍率表整列保持 0、封印 data 记账 +6；未封印时返回 false 且无写入

## 2. 骰型倍率写入者接入

- [ ] 2.1 random_type_boost：掷中目标先 `is_type_sealed` → `absorb_type_delta`，未封印保持原路径（Current 写 + `_update_multiplier_dict` 同步）。验证：单测——封印生效时掷点不改显示/表、记账入账；未封印时 +6 与倍率表同步行为与现版一致
- [ ] 2.2 drop_type_boost 同口径接入（drop_bonus_trigger 触发路径不改，只改写入分支）。验证：同 2.1 口径单测
- [ ] 2.3 kill_score_empower 同口径接入（post_attack 触发路径不改）。验证：同 2.1 口径单测
- [ ] 2.4 evolution_overlord 倍率掷点同口径接入。验证：同 2.1 口径单测

## 3. 点数基础分写入者接入

- [ ] 3.1 random_base_boost / drop_base_boost / kill_base_boost：`is_point_sealed` → `absorb_base_delta`，未封印保持原路径。验证：单测——封印 3 点时掷点不改显示、记账入账；未封印行为与现版一致
- [ ] 3.2 evolution_overlord 点数掷点同口径接入。验证：同 3.1 口径单测
- [ ] 3.3 dice_decay（负向全点数写入）：负 delta 同口径吸收。验证：单测——封印 3 点时 decay 不改显示、记账递减；未封印行为不变

## 4. 卡牌写入接入

- [ ] 4.1 `_apply_card_effect` 接入：add/sub/mul 按 delta 吸收（mul 的 delta = 记账值 × (k−1) 逐档计算）；set / swap / copy_from / set_to_max / set_to_avg 在封印态下跳过该条效果。验证：单测——封印同顺时抽到 mul 0.94 类效果：显示/表保持 0、记账按 delta 入账；设值族跳过不生效
- [ ] 4.2 清除归还回归：封印期间吸收的增量在 clear_buff 后随记账归还（显示值与倍率表整列恢复为记账值）。验证：单测——封印期间注入多次吸收，清除后两处 = 原值 + 吸收总量

## 5. 集成回归

- [ ] 5.1 「同边界掷点不穿透」headless 用例：pre_hero_turn 管线含 type_seal_tongshun（ELITE）+ random_type_boost（ALWAYS），强制掷中同顺 → 快照内 `tongshun_percent == 0` 且倍率表同顺整列 == 0、封印 data 含 +6。对齐 spec delta 场景「同边界掷点不穿透封印」
- [ ] 5.2 重置回合回归：封印生效期间重置 → 显示保持 0% 且无假性飘字（飘字节点计数为 0），重置后掷点仍被吸收。对齐「预览重置不破封印」与恢复无演出副作用规格
- [ ] 5.3 跑既有 headless 回归（reset_turn_test 及封印相关用例）确认无回归

## Workflow follow-up

- `openspec sync specs`：把 delta 并入 debuffs 主 spec 后再归档（项目规则：归档前必须先 sync）。
- 归档后验证主 spec 更新与 `openspec validate` 通过。
