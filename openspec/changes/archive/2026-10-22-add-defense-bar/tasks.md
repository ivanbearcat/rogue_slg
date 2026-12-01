## 1. 控件脚本

- [x] 1.1 新建 `scripts/defense_bar.gd`（仿 `hp_bar.gd`：`SHIELD_SIZE` 常量 + `preload shield.png`、`update_shields(defense: int)` 清空重建逐图标渲染、防御 0 时清空），用 Godot 编辑器或 ``godot --headless --check-only``/GUT 冒烟确认脚本无解析错误
- [x] 1.2 在 `main.tscn` 中为 `round_process_bar/defense_bar` 节点挂载 `res://scripts/defense_bar.gd`（`[ext_resource]` + script 属性，与 hp_bar 同款），打开场景确认编辑器无报错

## 2. 刷新封装与初始调用

- [x] 2.1 在 `scripts/autoload/current.gd` 新增 `_update_defense_ui()`（仿 `_update_hp_ui()`：查找 `round_process_bar/defense_bar` → 调 `update_shields(player_defense)`，防御式判空），并在 `player_defense` 初始化/重置为 2 的位置调用一次，运行游戏确认开局显示 2 个盾牌
- [x] 2.2 确认 `shield.png` 实际尺寸，校准 `SHIELD_SIZE`，与 hp_bar 在 HUD 中的间距/对齐一致（视觉比对 main 场景）

## 3. 变更点接入

- [x] 3.1 在修改 `player_defense` 的全部变更点之后追加 `Current._update_defense_ui()` 调用：`iron_wall_buff.gd`（+1，含 thorn_armor 同款路径）、`fragile_buff.gd`（-1/恢复两处）、`armor_break_buff.gd`（-2/+2 两处）、`life_barrier_buff.gd`（-2/+2/-2 三处）；每处修改后 grep `player_defense` 全量核对无遗漏
- [x] 3.2 用 GUT 复跑 buff 相关测试（`test/scripts/buff`），确认接入不破坏现有 buff/debuff 行为

## 4. 验收

- [x] 4.1 手动验收 spec 场景：开局 2 盾 → 买 iron_wall 变 3 → 买 armor_break 场景防御降 → 防御归零清空 → life_barrier 临时 +2 再移除，图标数量全程与 `player_defense` 一致
