## Why

史莱姆移动目前为 15 px/s 恒速线性 `move_toward`(一格 16px 需约 1.07 秒),且起停为硬切、无缓动。配合 NEAREST 纹理过滤 + 相机 4 倍缩放,亚像素位移产生明显的"颗粒感/卡顿"观感;英雄移动为 100 px/s,对比之下史莱姆"又慢又僵"(玩家反馈)。本提案只做移动手感的第一步改造(提速 + 缓动),视觉包装(跳跃/挤压)与像素对齐后续另行提案。

## What Changes

- 史莱姆移动速度由 15 px/s 提升到 40 px/s(一格 16px 约 0.4 秒;英雄为 100 px/s,一格 0.16 秒)
- 移动实现由 `_process` + `move_toward` 线性恒速改为 Tween 插值(`TRANS_SINE` + `EASE_OUT`:起步快、落格柔)
- `slime_small.gd` 中 `target_position` 由普通变量改为带 setter 的属性:赋值即启动/重启移动 Tween;移动中被重定向(如击退)时 kill 旧 Tween 并从当前位置重新插值
- 到达语义不变:到达目标格时置空 `target_position` 并调用 `reset_astar_solid()`,迁入 Tween `finished` 回调
- 8 处外部调用点(game_manager / coin_skill_system / skill_system)对 `target_position` 的赋值方式零改动,契约保留
- **显式排除**(后续另行提案):方案 B 像素对齐(纹理游动/颗粒感根源)、方案 D 跳跃动画与落地挤压、`has_move_slime` 轮询结构改造

## Capabilities

### New Capabilities

(无)

### Modified Capabilities

- `simultaneous-slime-movement`: 新增"史莱姆移动表现"要求——史莱姆向目标格移动 SHALL 采用缓出(ease-out)插值并受统一速度常量约束(默认约 40 px/s);原有"同时开始移动、统一等待全部到达、目标冲突检查"的要求保持不变

## Impact

- **代码**: 仅 `scripts/slime_small.gd` 一个文件(净增约 15 行);四种颜色史莱姆场景共用此脚本
- **调用点**: `game_manager.gd:860/974`、`coin_skill_system.gd:195/210/225/240`、`skill_system.gd:303` 零改动
- **时序**: 回合流程轮询 `has_move_slime` 等待所有史莱姆停止,提速只会让等待更短结束,无反向依赖;击退等位移效果随同一机制自动获得一致手感
- **遗留问题提示**(不在本提案内修复): `openspec/specs/simultaneous-slime-movement/spec.md` 为 delta 格式且缺 Purpose 段,`openspec show` 已报错;归档/同步本提案 delta 时需先注意该文件的结构
