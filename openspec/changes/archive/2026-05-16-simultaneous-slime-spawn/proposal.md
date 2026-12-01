## Why

每回合生成史莱姆时，`_create_slime()` 逐一遍历预生成列表，对每个史莱姆依次执行 `add_child` + `await _roll_dice()`，导致 N 个史莱姆需要 N 秒才能全部出现（每个骰子动画 1 秒）。玩家体验拖沓，应改为所有史莱姆同时入场、同时掷骰。

## What Changes

- `_create_slime()` 中史莱姆加入场景树和掷骰动画从串行改为并行：先批量 `add_child`，再并行触发所有骰子动画，统一等待一次动画时长后结算
- `_roll_dice()` 需支持批量并行调用模式，或在 `_create_slime` 中内联并行逻辑
- `_turn_process()` 中 `await _create_slime()` 的总耗时从 N 秒缩短为 1 秒
- `_create_slime_on_margin_grid()` 同理需改为并行生成

## Capabilities

### New Capabilities
- `simultaneous-slime-spawn`: 史莱姆同时生成与掷骰能力，替代原有的逐一生成流程

### Modified Capabilities

## Impact

- `scripts/game_manager.gd`：`_create_slime()`、`_roll_dice()`、`_create_slime_on_margin_grid()`、`_turn_process()` 的核心逻辑
- `scripts/autoload/current.gd`：`last_slime_create_array` 等追踪数组可能受时序影响
- 出生锁定（`_apply_spawn_lock`、`_apply_point_lock`）的调用时序需保持不变