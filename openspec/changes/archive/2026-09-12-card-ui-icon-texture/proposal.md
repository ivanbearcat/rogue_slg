## Why

升级卡牌选择界面（level_up_ui）已完成 UI 改动：每张卡（card1/2/3）下新增了 `card1_texture/card2_texture/card3_texture` 子 TextureRect 作为卡牌 icon 图。但 `config/card_level_up.json` 仍只有单一 `card_textrue` 字段，无法区分"卡底图"与"卡内 icon"，游戏代码也没有填充 icon 节点——需要让数据结构与 UI 对齐。

## What Changes

- **BREAKING** `config/card_level_up.json` 结构变化（手工维护，不同步 Excel 源表）：
  - 新增 `icon_texture` 字段：按卡牌类型映射到 `res://images/ui_icon/<类型>.tres`（one/two/three/four/five/six/duizi/shunzi/tongse/tongdui/tongshun，共 11 种，资源已存在）
  - 重排 `card_textrue` 值，按 `card_id` 第一段（颜色）映射：
    - `white` -> `res://images/card/normal.png`
    - `blue` -> `res://images/card/blue.png`
    - `purple` -> `res://images/card/purple.png`
    - `orange` -> `res://images/card/orange.png`
  - 删除 3 张 none 类型的卡：`blue_all_add_risk`（孤注一掷·破釜沉舟）、`purple_frenzy`（走火入魔）、`orange_full_boost`（全面强化），其图标无对应资源
- `scripts/game_manager.gd` 的 `_set_level_up_card()`：加载 `icon_texture` 并设置 `%card1_texture` / `%card2_texture` / `%card3_texture` 节点

## Capabilities

### New Capabilities

（无）

### Modified Capabilities

- `level-up-cards`：升级卡牌的视觉结构从单图（底图即全卡图）变为"底图 + icon"双层结构；底图按稀有度颜色统一映射；移除 none 类型卡牌池条目

## Impact

- `config/card_level_up.json`：全量重写（41 条 -> 38 条，字段布局变化）——注意该文件由 `config/excel_to_json.py` 从 `config_table.xlsx` 生成，本次不经 Excel 重新生成，否则手改内容会被覆盖
- `scripts/game_manager.gd`：`_set_level_up_card()`（约 L902-940），注意局部变量 `card_1_texture` 与节点名 `%card1_texture` 仅差一个下划线
- 无外部依赖变化；`images/ui_icon/*.tres` 与 `images/card/*.png` 资源均已存在，无需新增资源
