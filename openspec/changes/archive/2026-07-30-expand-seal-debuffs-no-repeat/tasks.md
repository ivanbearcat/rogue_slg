## 1. 配置文件改动（config/debuff.json）

- [x] 1.1 将 `point_seal` 单一条目展开为 6 个独立条目：`point_seal_1` ~ `point_seal_6`，每个条目 `data.disabled_points` 写死为 `[1]` ~ `[6]`，`debuff_icon` 统一为 `res://images/debuff_icon/point_seal.png`，`debuff_tooltip` 追加 `\n[color=#cc0808][b]⚠ 本次封印：N点[/b][/color]`（N=1~6）
- [x] 1.2 将 `type_seal` 单一条目展开为 5 个独立条目：`type_seal_duizi` / `type_seal_shunzi` / `type_seal_tongse` / `type_seal_tongdui` / `type_seal_tongshun`，每个条目 `data.disabled_types` 写死为对应单元素数组，`debuff_icon` 统一为 `res://images/debuff_icon/type_seal.png`，`debuff_tooltip` 追加 `\n[color=#cc0808][b]⚠ 本次封印：对子/顺子/同色/同对/同顺[/b][/color]`
- [x] 1.3 删除原 `point_seal` 和 `type_seal` 两个泛化条目
- [x] 1.4 将 `fragile` 条目的 `debuff_tooltip` 从"每回合防御-1（最低0）"改为"每2回合防御-1（最低0）"
- [x] 1.5 将 `attack_weaken` 条目的 `severity` 从 `"normal"` 改为 `"boss"`

## 2. 配置文件改动（config/stage_info.json）

- [x] 2.1 将第 12 关（stage_num=12）的 `boss_fixed_curses` 从 `["score_drain"]` 改为 `["attack_weaken"]`

## 3. 封印脚本改动

- [x] 3.1 在 `scripts/debuff/point_seal_buff.gd` 中删除 `POINT_ICON_MAP` 常量、`_randomize_point()` 方法，以及 `_init()` 中调用 `_randomize_point()` 的条件分支（保留 `_init()` 的 super 调用）
- [x] 3.2 在 `scripts/debuff/type_seal_buff.gd` 中删除 `TYPE_ICON_MAP` 常量、`_randomize_type()` 方法，以及 `_init()` 中调用 `_randomize_type()` 的条件分支（保留 `_init()` 的 super 调用）

## 4. 跨关卡不重复机制（scripts/game_manager.gd）

- [x] 4.1 在 `game_manager.gd` 中新增 `var _used_debuff_ids: Array` 成员变量
- [x] 4.2 新增辅助方法 `_pick_random_debuff() -> Dictionary`：从 `severity == "normal"` 的全量条目中排除 `_used_debuff_ids` 已含的 `debuff_id`，随机选 1 个，将选中条目的 `debuff_id` 追加到 `_used_debuff_ids`，返回选中的配置行；若池为空返回空 Dictionary
- [x] 4.3 在 `_spawn_elite_slime()` 中，将原 `curse_debuffs.pick_random()` 替换为调用 `_pick_random_debuff()`，返回空则跳过施加
- [x] 4.4 在 `_spawn_boss_slime()` 的随机抽取部分（boss_curse_count 循环），改为调用 `_pick_random_debuff()`，返回空则 break；移除原本地 `available_curses` 去重逻辑（由 `_used_debuff_ids` 统一管理）
- [x] 4.5 在第 1 关初始化流程（或 run 开始处）清空 `_used_debuff_ids = []`

## 5. BOSS 固定诅咒查找调整（scripts/game_manager.gd）

- [x] 5.1 在 `_spawn_boss_slime()` 中，将固定诅咒查找逻辑从"遍历 `severity == "normal"` 的 `curse_debuffs`"改为"遍历全量 `debuff_json_data` 按 `debuff_id` 查找"，使 `severity == "boss"` 的 `attack_weaken` 能被命中

## 6. 验证

- [x] 6.1 启动游戏，进入第 3 关精英史莱姆，确认 debuff 随机施加正常且 tooltip 显示具体封印内容（若抽到封印类）
- [x] 6.2 连续推进到第 7、8 关，确认不重复机制生效——前面关卡抽中的 debuff 不再出现
- [x] 6.3 进入第 12 关 BOSS，确认固定施加 `attack_weaken`（每次攻击得分-15%）
- [x] 6.4 hover 脆弱 debuff 图标，确认 tooltip 显示"每2回合防御-1（最低0）"
- [x] 6.5 hover 点数封印/骰型封印图标，确认 tooltip 红色加粗行显示具体封印点数/骰型，图标为固定 `point_seal.png` / `type_seal.png` 而非 `disable_xxx.png`
