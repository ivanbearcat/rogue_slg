## Why

当前点数封印/骰型封印在获得时随机产生对应点数或骰型的图标，但 tooltip 文案是通用的、不显示具体封了什么，玩家只能靠图标辨认。同时 debuff 池中条目可重复出现，一个 run 内可能多次抽到同一 debuff，体验单调。此外脆弱 debuff 的 tooltip 文案与实际代码逻辑不一致（文案写"每回合"，代码是每2回合）。

## What Changes

- **配置展开封印条目**：将 `point_seal`（1条目）展开为 6 个独立条目（point_seal_1 ~ point_seal_6），将 `type_seal`（1条目）展开为 5 个独立条目（type_seal_duizi / shunzi / tongse / tongdui / tongshun）。每个展开条目的 `data.disabled_points` / `data.disabled_types` 在配置中写死，不再运行时随机。
- **固定图标**：封印类 debuff 统一使用配置默认图标（`point_seal.png` / `type_seal.png`），不再根据随机结果替换为 `disable_one.png` 等具体图标。脚本中删除 `POINT_ICON_MAP` / `TYPE_ICON_MAP` 及图标替换逻辑。
- **tooltip 显眼显示具体封印内容**：每个展开条目的 `debuff_tooltip` 在配置中直接追加红色加粗 BBCode 行，如 `\n[color=#cc0808][b]⚠ 本次封印：3点[/b][/color]`，显示该条目具体封印的点数或骰型。
- **跨关卡不重复 debuff 池**：引入 run 级别的"已用 debuff"追踪。随机抽取 debuff 时从池中排除已用条目，确保整个 run 内每种 debuff 最多出现一次。run 开始时清空已用列表。
- **attack_weaken 改为 BOSS 专属固定诅咒**：将 `attack_weaken` 的 `severity` 从 `"normal"` 改为 `"boss"`，使其不参与随机抽取。第12关 BOSS 的 `boss_fixed_curses` 从 `["score_drain"]` 改为 `["attack_weaken"]`。
- **修复脆弱 tooltip**：`fragile` 的 `debuff_tooltip` 从"每回合防御-1（最低0）"改为"每2回合防御-1（最低0）"，与代码逻辑一致。
- **BOSS 固定诅咒查找逻辑调整**：固定诅咒的查找不再限于 `severity == "normal"`，改为从全量 `debuff_json_data` 中按 `debuff_id` 查找，使 `severity == "boss"` 的 `attack_weaken` 能被正确命中。

## Capabilities

### New Capabilities

- `debuff-pool-no-repeat`: 跨关卡不重复的 debuff 随机抽取机制，包含 run 级已用列表追踪、抽取时排除已用条目、run 重置时清空
- `seal-debuff-expansion`: 点数封印和骰型封印的配置展开模型，将泛化条目展开为具体封印条目，固定图标 + tooltip 显眼显示封印内容
- `boss-fixed-curse`: attack_weaken 作为第12关 BOSS 专属固定诅咒，通过 severity 标记排除出随机池

### Modified Capabilities

（无既有 specs 需要修改）

## Impact

- **配置文件**：`config/debuff.json`（条目结构重构）、`config/stage_info.json`（第12关固定诅咒变更）
- **debuff 脚本**：`scripts/debuff/point_seal_buff.gd`（删除随机化逻辑）、`scripts/debuff/type_seal_buff.gd`（删除随机化逻辑）
- **游戏管理器**：`scripts/game_manager.gd`（随机抽取时排除已用条目、固定诅咒查找逻辑调整）
- **状态管理**：需确定 run 级"已用 debuff"列表的存储位置（Current autoload 或 BuffSystem）
- **随机池容量验证**：展开后随机池为 25 种（14 普通 + 6 点数封印 + 5 骰型封印），当前 run 流程消耗 11 个随机 debuff，余量 14，满足需求
- **不涉及 breaking change**：改动范围限于 debuff 配置与施加逻辑，不影响 buff 系统、战斗系统等其他模块
