## Why

英雄移动交互存在两个BUG：(1) 鼠标快速移动时，格子的 `mouse_entered` 信号漏触发，导致目标位置框不显示且点击无效；(2) 点击移动时 `Current.grid_index` 可能是旧值或 `Vector2.ZERO`，导致英雄移动到错误位置。根本原因：点击时依赖由 `mouse_entered/exited` 信号异步维护的全局变量 `Current.grid_index`，信号是离散逐帧检测的，与 `_input` 点击事件不同步。

## What Changes

- `hero_state/move.gd` 的 `input()` 方法：将点击事件对象传递给 `hero_move` 信号，使移动逻辑能获取鼠标实际位置
- `hero.gd` 的 `hero_move` 信号：增加参数以透传事件对象
- `game_manager.gd` 的 `hero_move()` 方法：优先使用鼠标实际位置反算 `grid_index`，而非依赖 `Current.grid_index` 全局变量
- `skills_state/coin_skill_move.gd`：同步修改 `hero_move` 信号签名，保持一致

## Capabilities

### New Capabilities
- `click-position-grid-resolve`: 点击时通过鼠标全局位置直接计算目标格子索引，不依赖 mouse_entered/exited 信号维护的 Current.grid_index

### Modified Capabilities

## Impact

- `scripts/hero_state/move.gd` — input() 方法修改信号传参
- `scripts/hero.gd` — hero_move 信号签名变更
- `scripts/game_manager.gd` — hero_move() 方法用鼠标位置计算 grid_index
- `scripts/skills_state/coin_skill_move.gd` — hero_move 信号签名对齐
- `Current.grid_index` 仍保留，UI 显示等非关键路径继续使用信号维护的值
