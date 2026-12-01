## Why

点数锁定buff（one_lock~six_lock）和颜色锁定buff（green_lock~yellow_lock）在购买多个后，只有最后获得的buff生效，其余buff不生效。根本原因是`_apply_point_lock()`使用`Current.last_slime_create_array`来查找要修改的史莱姆，但该数组跨回合累积，导致锁定帧被应用到旧回合的史莱姆而非当前回合新生成的史莱姆。

## What Changes

- **修复`_apply_point_lock()`**：改为使用当前回合实际生成的史莱姆列表（`_create_slime()`中的`spawned_enemies`局部变量），而非跨回合累积的`Current.last_slime_create_array`
- **修复`Current.last_slime_create_array`累积问题**：在每回合`_create_slime()`开始时清空该数组，确保它只包含当前回合生成的史莱姆

## Capabilities

### New Capabilities
（无新增能力）

### Modified Capabilities
- `point-lock-buff`: 修复点数锁定buff在多个同时激活时只有最后一个生效的bug，改为正确应用到当前回合新生成的史莱姆

## Impact

- `scripts/game_manager.gd`: 修改`_apply_point_lock()`函数，改为接收当前回合生成的史莱姆列表参数；修改`_create_slime()`函数，在生成史莱姆前清空`Current.last_slime_create_array`并将`spawned_enemies`传递给`_apply_point_lock()`
- `scripts/autoload/current.gd`: `last_slime_create_array`的使用方式不变，但语义从"所有回合累积"变为"仅当前回合"
