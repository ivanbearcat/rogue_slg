# Design: fix-settlement-run-totals

## Context

结算画面与存档现状（动机见 proposal.md）：

- 结算画面取数点在 `end_settlement_ui.gd` `_on_run_end`：`coins ← Current.total_coins`、`total_score ← Current.total_score`。
- `Current.total_coins` 是可花余额（`game_manager.gd` 内 8 处 `-=` 花销）；收入散布在关卡奖励（`:2223`）与 5 个金币 buff（`coin_storm`/`mint_press`/`stand_guard`/`triple_round_toll`/`golden_touch`），起始 15 金币在 `game_manager.gd:353`。
- `Current.total_score` 是关内分：过关时 `_on_stage_clear_button_pressed` 清零（`:2231`）；加分散布在 `skill_system.gd:145` 与约 25 个 buff 脚本；减分在 4 个 debuff 脚本；胜利路径先清零（`:2231`）后 emit `run_end`（`:2246`），故胜利结算总得分恒为 0。
- 全部分数/金币变化都流经 `current.gd` 的两个属性 setter——这是全项目唯一的单点收口。
- 撤回移动的分数回滚是唯一"已计入正增量后又合法回退"的路径：快照点 `game_manager.gd:1359`（`pre_move_total_score` 赋值），回滚点 `:1595`，全项目仅此一对。
- 存档纪律：run 级字段增删必须同步 `current.gd` 的 `reset_run_state()` / `export_run_state()` / `apply_run_state()` 三处（成对修改纪律注释见 `current.gd:133` 与 `save_manager.gd:16`）。当前 `export_run_state()` 缺 `total_coins`——读档后 autoload 默认 0 直接上 HUD（现行 `save-system` 规格本已要求"金币"与保存点一致，属实现违规）。

## Goals / Non-Goals

**Goals:**

- 结算画面"总金币/总得分"反映本局全程毛收入（口径已确认：本局，非跨局；起始 15 金币算入）。
- 存读等价：累计器与金币余额随 run 存档走，旧档平滑兼容。
- 撤回移动不虚增毛收入。

**Non-Goals:**

- 跨局生涯统计与 splash"历史"按钮（将来独立 change；本 change 落地后遥测可按需加字段，但不改）。
- 结算画面展示结构变化（行数、文案、动效均不动）。
- 毛收入按"结算前原始攻击得分"口径统计（debuff 减分视为"涨了又扣"，毛收入不减——见决策 D1）。

## Decisions

### D1: 累计收口放在 setter，不在各收入点

`total_score` / `total_coins` 的 setter 是全项目唯一收口：约 25 个加分点 + 4 个减分点 + 8 个花销点 + 5 个获币 buff 若逐点插桩必然漂移漏改。setter 内判 `v > 内部值` 记正增量即可：

- 花销/减分 debuff（负增量）天然不吃毛收入——符合"获得过"语义。
- `total_coins = total_coins` 自刷新惯用法（如 `current.gd:261`、`game_manager.gd:2083`）增量为 0，无副作用。
- 分数 setter 现有负值 clamp（`v < 0 → 0`）先于增量判定，不影响毛收入。

替代方案（弃）：在结算点/遥测点插桩——覆盖不全（buff 加分不在结算点）；给每个 buff 改收口调用——改动面大且新增 buff 容易漏。

### D2: 撤回回滚用配对快照，不做"增量反推"

`_on_undo_move_button_pressed` 用 `pre_move_total_score` 回滚总分（`:1595`），等价于把一段正增量变成负增量——毛收入会虚高。方案：新增 `pre_move_score_earned`，在 `:1359` 与 `pre_move_total_score` 同点赋值快照，在 `:1595` 同点直写回滚（沿用 `_` 前缀直写惯例避免 setter 副作用）。理由：全项目唯一回滚点已收口，配对快照语义精确（"撤回 = 从未发生"）；反推（`earned -= |delta|`）在多次部分扣减场景下会算错。

### D3: 存档补键 + 版本策略

`export_run_state()` 增 4 键：`total_coins`、`run_coins_earned`、`run_score_earned`、`pre_move_score_earned`；`apply_run_state()` 对应灌入（`int(data.get(key, 默认))`）；`reset_run_state()` 四字段清零（含 `pre_move_score_earned` 归零，与 `pre_move_total_score:222` 同点）。

- **不 bump `SAVE_VERSION`**：加键走默认值兜底，旧档读入不失效，只是累计器从 0 续计（见 save-system delta 的"旧档无累计器字段"场景）。bump 版本会把玩家现有档全部判坏档，代价不成比例。
- **灌入不触发累计**：`apply_run_state` 全程直写 `_` 前缀内部变量（现状纪律），绕过 setter，天然不会把灌入值当"收入"二次累计。累计器同样直写 `_run_coins_earned` / `_run_score_earned`。

### D4: 结算取数只改快照字典

`_on_run_end` 的 `_stats` 中 `coins` / `total_score` 两个键改读累计器；节点名、动效序列、`max_once_score` 行均不动。胜利/失败两条 `run_end` 路径（`game_manager.gd:1696/:2246`）无需改动——快照在 emit 时点取值，毛收入累计器在两条路径下都未被清零逻辑触碰。

## Risks / Trade-offs

- [setter 成为隐性业务逻辑承载点，后续维护者不清楚正增量会被记录] → 在两个 setter 与累计器声明处补"成对修改纪律"式注释，指向本 change 的规格（save-system 毛收入需求）。
- [`pre_move_score_earned` 漏改（如未来新增回滚路径未配对）] → 与 `pre_move_total_score` 同行赋值/回滚，物理上难拆散；`undo-move` 规格场景作为 review 清单。
- [毛收入与余额在结算画面并排出现可能让玩家混淆"获得 vs 剩余"] → 本次不改 UI 文案与行结构（Non-Goal）；若后续反馈混淆，可在文案层区分（如"总获得"），属独立改动。
- [旧档累计器从 0 起算，读档后玩到结束的结算数字偏小] → 可接受的兼容代价；旧档只有读档前的那段历史不可补，无数据可恢复。
