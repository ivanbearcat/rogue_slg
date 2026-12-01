# slime-count-eat-heart-hud — 实施任务清单

## 1. 预览计算统一入口（D1）

- [x] 1.1 在 `scripts/game_manager.gd` 新增 `_get_pending_hp_damage() -> int`：迁移 `_apply_hp_damage` 的公式段（有效场上子节点统计 → `ceili(超标/3)` 阶梯 → 铁胃减伤下限 0），并让 `_apply_hp_damage` 改为调用该函数后扣血；验证：结算行为与改动前逐点一致（盾=2 时场上 2→0 伤、3→1、6→2、9→3），跑 `test/scripts/buff` 等既有测试无回归

## 2. hp_bar 掉血预告心（D3/D4/D2）

- [x] 2.1 在 `scripts/hp_bar.gd` 引入 EAT 贴图常量（`res://images/ui_icon/eat_heart.png`），扩展 `update_hearts(hp, max_hp, pending := 0)`：满心区最右侧 `min(pending, player_hp)` 颗从右向左替换为预告心图，其余满心保持 `heart2`、空位保持 `empty_heart2`；验证：临时调用 `update_hearts(5, 5, 2)` 呈现 3 满 + 2 预告，且 `pending=0`、`pending>hp` 边界正确
- [x] 2.2 在 `hp_bar.gd` 增加 `_process` 低开销轮询（缓存比较：场上有效子节点数、`player_defense`、`iron_stomach_reduction`、`player_hp`、`max_hp`），任一变化才重建贴图；保持 `hp_changed` 事件驱动的既有 `update_hearts` 调用兼容；验证：场上数量或防御值变化后对应帧刷新，预告心随之增减

## 3. slime_count 数字徽章（D5/D2）

- [x] 3.1 在 `scenes/main.tscn` `round_process_bar` 下新增 `slime_count` 节点（`little_slime.png` 图标 + 数字 Label，样式/缩放对齐 TextureRect3/TextureRect2 计数行，基线对齐 `defense_bar`），并绑定徽章脚本挂接为 `game_manager` 可引用节点；验证：编辑器中布局无遮挡、无错位
- [x] 3.2 徽章脚本同款轮询显示场上有效子节点数（与 `_get_pending_hp_damage` 同口径）；验证：预生成预告史莱姆（出生告警）时数字不变，入场完成后 +1，击杀后 -1

## 4. 回合开始刷新兜底

- [x] 4.1 回合开始（`_create_slime` 入场完成后）显式触发一轮 HUD 刷新，覆盖读档恢复（`_restore_run_from_save` / `stage_start`）与新一关首回合路径；验证：新关开局、中途读档后徽章与预告心均正确显示

## 5. 校验与验收

- [x] 5.1 运行 `openspec validate` 确认 delta spec 与变更元数据通过；验证：无格式错误输出
- [x] 5.2 手动验收走查 delta spec 全部场景（回合开始显示、击杀下降、预告不计入、就从右侧熄灭、防御变化重算、减伤归零、结算后原位变空心、死亡预告收敛到满心数）；验证：每个场景按 WHEN/THEN 一一对应通过
