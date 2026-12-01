## Why

当前颜色锁定buff（color_lock_buff.gd）在 process_buff() 中独立生成史莱姆，绕过了正常的 _pre_create_slime() 出生流程。这导致：额外增加场上史莱姆数量、不受距离约束、不显示warning动画、杀了立刻补导致策略感弱。点数锁定buff（point_lock_buff.gd）的实现则比较合理——修改现有骰子而非额外生成。需要将颜色锁定改为"保证下次出生一定有"，融入出生系统。

## What Changes

- **BREAKING** 颜色锁定buff（green_lock/red_lock/blue_lock/yellow_lock）：从"保证场上一定有（额外生成）"改为"保证下次出生一定有（在出生列表中替换）"
- 点数锁定buff（one_lock~six_lock）：保持当前实现（修改现有骰子），不变
- 修改 _pre_create_slime()：在生成史莱姆列表后，检查颜色锁定buff，将其中一个史莱姆场景替换为目标颜色

## Capabilities

### New Capabilities
- `color-lock-spawn`: 颜色锁定buff改为在出生时保证，而非场上强制生成

### Modified Capabilities
- `lock-mechanism`: 颜色锁定的触发时机和实现方式改变

## Impact

- `scripts/buff/color_lock_buff.gd`: 重写 process_buff()，不再独立生成史莱姆
- `scripts/game_manager.gd`: _pre_create_slime() 中增加颜色锁定检查逻辑
- `config/buff.json`: 颜色锁定buff的tooltip需要更新
