## Context

当前 debuff 系统有 17 个配置条目。点数封印和骰型封印在获得时通过 `_init()` 内的 `_randomize_point()` / `_randomize_type()` 从候选池随机选一个具体点数/骰型，然后替换 `debuff_icon` 为对应的 `disable_N.png` 图标。tooltip 文案是通用的，不显示具体封印了什么。

debuff 施加有 3 个入口（均在 `game_manager.gd`）：
- 普通关卡：`_set_stage_debuff()`（当前被注释，实际不触发）
- 精英史莱姆：`_spawn_elite_slime()` → 从 `severity == "normal"` 的条目中 `pick_random`
- BOSS 史莱姆：`_spawn_boss_slime()` → 先施加 `boss_fixed_curses`，再从剩余 `severity == "normal"` 条目中随机抽取 `boss_curse_count` 个

抽取逻辑无去重，同一 debuff 可在一个 run 内多次出现。

`stage_info.json` 定义 12 关，其中精英关 4 个（3/7/10/11），BOSS 关 3 个（4/8/12）。第 12 关 BOSS 配置 `boss_fixed_curses: ["score_drain"]`。

脆弱 debuff（`fragile_buff.gd`）实际逻辑为每 2 回合防御 -1（`count_round % 2 == 0`），但 tooltip 写"每回合防御-1"，文案与代码不一致。

## Goals / Non-Goals

**Goals:**

- 点数封印/骰型封印使用固定图标，tooltip 红色加粗显示具体封印内容
- 配置展开：泛化条目展开为具体条目，消除运行时随机
- 跨关卡不重复：整个 run 内每种随机池 debuff 最多出现一次
- attack_weaken 作为第 12 关 BOSS 专属固定诅咒，不参与随机池
- 修复脆弱 tooltip 文案

**Non-Goals:**

- 不修改封印类 debuff 的效果逻辑（`set_buff` / `process_buff` / `clear_buff` 的分数归零/恢复逻辑不变）
- 不修改 buff 系统（buff 池不受此变更影响）
- 不给普通关增加 debuff 施加（`_set_stage_debuff` 保持注释状态）
- 不清理不再使用的 `disable_one.png` ~ `disable_six.png` 等图标资源（保留不删除）

## Decisions

### D1: 配置展开（方案 A）而非代码展开（方案 B）

**决策**：在 `config/debuff.json` 中将 `point_seal` 展开为 6 个独立条目、`type_seal` 展开为 5 个独立条目，每个条目的 `data.disabled_points` / `data.disabled_types` 在配置中写死。

**理由**：
- `pick_random` 的权重天然正确——每个展开条目是独立条目，权重 = 1/池大小，无需代码计算展开权重
- tooltip 可在配置中直接写好 BBCode，无需 formatter 认识封印数据结构
- 脚本退化成纯读取——`_init()` 不再需要随机化逻辑，`POINT_ICON_MAP` / `TYPE_ICON_MAP` 可删除
- "不重复"变为条目级排除，与去重机制天然兼容

**备选（方案 B）**：配置保持 2 条目，代码层在抽取时按 6/5 展开权重。被否决：权重计算复杂、去重需手写、tooltip 仍需代码生成。

### D2: run 级已用列表存储在 game_manager

**决策**：在 `game_manager.gd` 中维护 `var _used_debuff_ids: Array`，run 开始时清空，每次随机抽取后将选中条目的 `debuff_id` 追加。

**理由**：
- debuff 的 3 个施加入口全部在 `game_manager.gd` 内，去重逻辑就近放置最内聚
- `Current` autoload 持有 run 级状态（`slime_die_sum` 等），但 debuff 施加流程不经过 Current，放 game_manager 避免跨模块依赖
- `BuffSystem` 侧重管线调度与家族查询，去重属于"抽取策略"而非"管线执行"，职责不符

**备选**：放 `Current` autoload 或 `BuffSystem` autoload。被否决：前者需跨模块调用，后者职责不符。

### D3: 去重封装为 game_manager 内部辅助方法

**决策**：在 `game_manager.gd` 中新增辅助方法 `_pick_random_debuff() -> Dictionary`，内部完成"从 `severity == "normal"` 池中排除 `_used_debuff_ids` 后随机选一个，并追加到已用列表"。3 个施加入口（普通关/精英/BOSS 随机部分）统一调用此方法。

**理由**：
- 去重逻辑只写一处，3 个入口不重复实现
- 返回 Dictionary（debuff 配置行），调用方继续 `load(row["debuff_res"]).new(row, self)` 即可

**边界处理**：若排除后池为空（理论 25 种，实际 run 最多消耗 11 种，不会触发），返回空 Dictionary，调用方检查 `is_empty()` 后跳过施加。

### D4: BOSS 固定诅咒查找从全量数据中按 id 查找

**决策**：`_spawn_boss_slime()` 中查找 `boss_fixed_curses` 的逻辑，从"遍历 `severity == "normal"` 列表"改为"遍历全量 `debuff_json_data`"，使 `severity == "boss"` 的 `attack_weaken` 能被命中。

**理由**：固定诅咒是配置指定的，不受 severity 过滤约束。当前代码碰巧能工作是因为所有固定诅咒都是 normal，改 severity 后必须放宽查找范围。

### D5: attack_weaken 通过 severity="boss" 排除出随机池

**决策**：将 `attack_weaken` 的 `severity` 从 `"normal"` 改为 `"boss"`。随机池构建逻辑（`_pick_random_debuff` 及 BOSS 随机部分）继续只选 `severity == "normal"`，attack_weaken 自然被排除。

**理由**：severity 字段本就是区分 debuff 层级的机制，`"boss"` 语义清晰，无需引入新字段或新过滤逻辑。

### D6: tooltip 显眼显示采用方案 A（配置内直接写 BBCode）

**决策**：每个展开条目的 `debuff_tooltip` 字段直接包含红色加粗 BBCode 行，如：
```
随机1种点数的基础分数变为0\n[color=#cc0808][b]⚠ 本次封印：3点[/b][/color]
```

**理由**：
- 不改 `TooltipFormatter.format_debuff()`——它是通用方法，不应认识具体 debuff 数据结构
- BBCode 在 `format_debuff` → `_colorize_numbers` 流程中不会被破坏（正则只匹配 `+N`/`-N`/`变为N`/"减少N" 等模式，"3点"/"对子"不匹配）

**颜色选择**：`#cc0808`（DECREASE_COLOR），与现有 debuff 数值着色一致。

### D7: 脆弱仅修文案，不改代码

**决策**：将 `fragile` 的 `debuff_tooltip` 从"每回合防御-1（最低0）"改为"每2回合防御-1（最低0）"，代码逻辑不动。

**理由**：用户明确要求保留脆弱 buff，按代码逻辑修文案。

## Risks / Trade-offs

- **[配置膨胀]** debuff.json 从 17 条目增至 26 条目（+9 展开条目 + 1 attack_weaken 不增条目）。→ 可接受，JSON 配置本就是数据驱动的，展开条目结构高度相似，维护成本可控。

- **[run 级状态与重置]** `_used_debuff_ids` 需在 run 开始时正确清空。若漏清空，上一 run 的已用列表会残留导致池越来越小。→ 清空时机绑定到第 1 关初始化流程，与 `Current` 的 run 级状态重置同处。

- **[池耗尽边界]** 25 种随机池，run 最多消耗 11 种，余量 14。→ 不会触发。即便将来给普通关加 debuff（+5），总计 16 < 25。

- **[固定诅咒与去重的关系]** attack_weaken 不参与随机池，不进 `_used_debuff_ids`，BOSS 固定施加不受去重约束。→ 符合设计意图：固定诅咒是关卡设计的明确意图，不应被随机结果影响。
