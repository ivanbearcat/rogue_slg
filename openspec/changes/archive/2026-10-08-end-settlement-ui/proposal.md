# Proposal: end-settlement-ui

## Why

游戏结束（通关第 12 关胜利 / 玩家 HP 归零失败）目前没有任何结算画面：胜利分支发出 `run_end ["win"]` 后仍继续弹商店界面，失败则仅 `get_tree().paused = true` 后无任何 UI。玩家看不到本局战果。同时"单次最高得分"目前在 jsonl 遥测中没有任何事件或字段承载，结算画面与数据分析端都无法取到该统计。

## What Changes

- 在 `main.tscn` 的 `end_ui` 空节点（CanvasLayer，process_mode=2）下用节点方式搭建游戏结算画面，参考现有 `clear_stage_ui` 的视觉与交互模板（纸底图 + 标题条 + 逐行显示 + 数字滚动）。
- 结算画面支持胜利/失败两态：胜利标题"通关达成"，失败显示对应失败文案；复用同一场景，仅文案与展示细节不同。
- 结算画面展示四项统计：本局获得 buff 列表（图标 + tooltip）、总金币数、单次最高得分、总得分。
- 胜利流程收口：通关第 12 关后显示结算画面，不再进入商店流程。
- 失败流程补全：HP 归零暂停后显示失败结算画面。
- 新增"单次最高得分"运行时累积（`Current.max_once_score`），并在 `run_end` 遥测事件 payload 中记录，落盘到 jsonl。
- 架莱姆击杀数明确不统计、不记录（原需求项已删除）。

## Capabilities

### New Capabilities

- `end-settlement-ui`: 游戏结束结算画面——胜利与失败两态的展示、统计项内容、触发时机与流程收口、图标与动效规范。

### Modified Capabilities

- `telemetry-jsonl`: 新增 ADDED requirement——`run_end` 事件 MUST 记录本局单次最高得分（`max_once_score`），供结算画面与分析端取数。

## Impact

- `scenes/main.tscn`：`end_ui` 节点下新增结算 UI 子树（新场景文件，实例化挂载）。
- `scripts/game_manager.gd`：胜利分支（约 1974-1978 行）改为显示结算画面（移除胜利后进商店）；失败分支（约 1428-1432 行）暂停后显示失败结算。
- `scripts/autoload/current.gd`：新增 `max_once_score` 累积变量。
- `scripts/skill_system.gd`：单次得分产生处同步更新 `max_once_score`。
- `scripts/autoload/telemetry.gd`：`run_end` payload 增加字段。
- 依赖现有 EffectManager 动效库与 `images/ui_icon/coin.png`、`images/buff_icon/*` 图标资源，无新增外部依赖。
