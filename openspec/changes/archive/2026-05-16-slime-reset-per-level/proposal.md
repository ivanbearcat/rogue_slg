## Why

当前关卡切换时史莱姆不会清空，新关卡的史莱姆在旧史莱姆基础上继续生成，导致越往后史莱姆越多，游戏体验失衡。每关开始时应清空所有史莱姆并重新生成，保持每关的初始状态一致。

## What Changes

- 在每关开始时（商店关闭后、新回合开始前），清空 `enemys` 节点下所有史莱姆子节点
- 清空后重新调用 `_pre_create_slime()` 生成新一批史莱姆，此时 `all_enemy_array` 为空，走"无已有史莱姆"的分支逻辑
- 重置与史莱姆相关的追踪状态：`slime_die_sum`、`last_slime_create_array`、`killed_power_slime`、`killed_coin_slime`
- 关卡切换时清除所有网格的 warning 标记（因为旧史莱姆的预生成告警已失效）

## Capabilities

### New Capabilities
- `slime-reset-on-stage-start`: 每关开始时清空所有史莱姆并重新生成的能力

### Modified Capabilities
<!-- 无现有 spec 需要修改 -->

## Impact

- `scripts/game_manager.gd`：`_on_stage_clear_button_pressed` 中商店关闭后添加清空史莱姆逻辑
- `scripts/autoload/current.gd`：可能需要重置 `slime_die_sum`、`last_slime_create_array` 等状态
- 现有 buff 系统（如 `slime_plus_one_buff` 修改 `slime_create_num`）不受影响，因为 `_turn_process` 已在每回合重置 `slime_create_num`
