## Context

- `main.tscn` 的 `level_up_ui` 中，每张卡（`card1/2/3` TextureRect）下已有 `card1_texture/card2_texture/card3_texture` 子 TextureRect，UI 改动已落盘，无需改场景。
- `scripts/game_manager.gd` 的 `_set_level_up_card()`（L902-940）目前仅设置 `card_N.texture`、名称、描述。
- `config/card_level_up.json` 共 41 条，由 `config/excel_to_json.py` 从 `config/config_table.xlsx` 生成。
- `images/ui_icon/` 下 11 个 icon .tres（one~six、duizi、shunzi、tongse、tongdui、tongshun）与 `images/card/` 下 4 张底图 png（normal/blue/purple/orange）均已存在。

## Goals / Non-Goals

**Goals**
- JSON 双字段化（`card_textrue` 底图 + `icon_texture` icon），并删除 3 张 none 卡
- `_set_level_up_card()` 填充 icon 节点

**Non-Goals**
- 不改 `main.tscn`（UI 已就绪）
- 不同步 Excel 源表、不改 `excel_to_json.py`（用户决策：JSON 改为手工维护）
- 不处理命名拼写 `card_textrue`（与现网字段保持一致，避免多余 churn）
- 不产出"底图 tres"（底图继续用 png）

## Decisions

**D1: JSON 重写方式——用一次性脚本转换，人工复核结果，脚本不入库**
映射规则纯机械（card_id 第一段 -> 底图；旧 card_textrue 文件名类型段 -> icon），41 条手工改易出错且量大。做法：临时脚本读旧 JSON、按映射生成新 JSON（保留其余字段不动），跑完即删，产物人工抽查。旧 card_textrue 文件名解析规则：去 `card_` 前缀与 `_<颜色>` 后缀与 `.png` 后剩余段即类型段（如 `card_duizi_blue.png` -> `duizi`）。
*备选*：纯手改 41 条——易漏改、易引入拼写错误；改 excel_to_json.py——用户已排除。

**D2: icon 节点填充放在逐卡设置块内，与底图并排**
`_set_level_up_card()` 中为每张卡新增一行 `card_N_icon.texture = load(...)`，与现有 `card_N.texture = card_N_texture` 并排保持同一风格。
命名陷阱：现有局部变量叫 `card_1_texture`，与节点 `%card1_texture` 仅差下划线。icon 局部变量统一命名 `card_1_icon` / `card_2_icon` / `card_3_icon`，避免混淆；`@onready` 通过 unique name `%card1_texture` 等取节点。

**D3: none 卡直接从 JSON 删除**
3 张卡（blue_all_add_risk / purple_frenzy / orange_full_boost）删除后，抽卡权重循环（L906-921）自动跳过，无需改逻辑。且"增加权重"循环（L973-974）遍历 JSON 数据，删除条目即自动不再参与。

## Risks / Trade-offs

- [JSON 后续被 excel_to_json.py 重新生成而覆盖手改内容] -> 在 design/proposal 中显式声明 card_level_up.json 转为手工维护；如未来恢复 Excel 流程，需在 Excel 加列或在生成脚本中动态计算两字段
- [tres 路径写错导致运行时 load 失败（Godot 返回 null，icon 显示为空不报错，问题易被静默吞掉）] -> 验收时用 Godot 场景运行一次升级流程，肉眼确认 11 种 icon 均出现；蓝/紫/橙类卡的 tres 必须来自 ui_icon 目录
- [类型段解析对"无颜色后缀的白卡"（如 card_duizi.png）同样适用] -> 解析规则统一为"去 card_ 前缀、去 .png、去掉末尾颜色段（若为 blue/purple/orange）"，白卡文件名无颜色段，规则自然兼容
- [删除 purple_frenzy 与既有 spec 冲突] -> 已在 delta 中 MODIFIED "现有卡牌修复约束" 移除相关条目

## Migration Plan

1. 转换脚本生成新 card_level_up.json（41 -> 38 条）
2. 改 game_manager.gd 三处填充代码
3. Godot 内运行升级流程验证（先停止运行中的场景再改代码）
4. 回滚策略：git revert 单次提交即可（JSON 与 .gd 均为本地文件）

## Open Questions

（无——资源路径、删除范围、生成链路均已在探索阶段由用户拍板）
