## 1. float_number 能力扩展

- [x] 1.1 `scripts/ui/float_number.gd` 增加可选文本后缀与字号属性（默认值与现状完全一致），并实现淡出后 `queue_free()` 自毁的可选开关；验证：Godot 中运行任意既有飘字场景（攻击得分），字号、图标、运动、淡出观感与变更前一致，且既有挂 hero 的飘字生命周期不变
- [x] 1.2 `EffectManager.float_number_effect()` 增加可选后缀/字号/自毁参数（默认=现状），旧调用点零改动；验证：全量 grep 确认无调用点被强制传参，运行主流程飘字无回归

## 2. 静音窗口

- [x] 2.1 `Current` 增加飘字静音开关（set/clear 惯例对齐 `float_context_buff`）；验证：静音开关生效期间经 setter 修改基础分/倍率不弹飘字，开关解除后恢复
- [x] 2.2 `game_manager` 关卡开始重置链（`_randomize_base_scores()` + 五个倍率装配）前后包裹静音窗口；验证：新局开始与关卡切换时计分板零飘字（spec「初始化与读档静音」前两个场景）

## 3. 计分板增减飘字接入

- [x] 3.1 实现计分板飘字生成辅助：属性名 → 对应行 frame 映射（`one_score_frame` ~ `six_score_frame`、`duizi_percent_frame` ~ `tongshun_percent_frame`）、frame 挂载偏移、小字号档（36 → 24 起步）、走 `float_number_effect()` 创建以复用图标注入；验证：手动修改一次属性，飘字出现在对应行、带绿/红色、约 1s 后自毁
- [x] 3.2 基础分 6 个 setter（one_score ~ six_score）接入 delta 拦截：非静音且 delta≠0 时弹 `+x`/`-x`（绿增红减）；验证：spec「基础分值增减飘字」6 个场景逐条通过（卡牌增/减、mul 实际增量、mul 四舍五入 0 静默、钳制 -3、封印 -8）
- [x] 3.3 倍率 5 个 setter（duizi_percent ~ tongshun_percent）接入同款拦截并带 `%` 后缀；验证：spec「骰型倍率增减飘字」3 个场景通过（随机蜕变 +6%、卡牌增倍率、类型封印清零）
- [x] 3.4 验证渠道无关覆盖：all_score 全体卡 6 行同弹、击杀强化连续触发、封印过关恢复照弹绿色 `+x`；验证：spec「触发覆盖全部修改渠道」场景逐条通过

## 4. 图标归属验证

- [x] 4.1 验证 buff/debuff 执行窗口内的计分板飘字带来源图标、卡牌来源纯数字、相邻窗口不串图标、进化霸主占位图标照常使用；验证：扩展 `test/scripts/buff/float_icon_probe.gd` 或新增探针脚本覆盖 spec「来源图标归属」4 个场景

## 5. 进化霸主反馈迁移

- [x] 5.1 `scripts/buff/evolution_overlord_buff.gd` 移除英雄头顶 "+1" 飘字调用（保留 `flash_icon()`）；验证：进化系 ≥4 时回合结算，计分板两行弹出 `+1` 与 `+1%`（带霸主图标），英雄位置无飘字、霸主图标照常闪烁

## 6. 回归与整体验证

- [x] 6.1 读档零飘字回归：`test/scripts/save/save_flow_test.gd` 的"读档无飘字节点"断言通过；验证：运行该测试脚本
- [x] 6.2 主流程手动回归：攻击得分、击杀播报、技能得分、升级提示的字号与观感与变更前一致；验证：完整打一关（含升级选卡、购买 buff、boss debuff）目测确认
- [x] 6.3 小字号与上升/重力参数进游戏目测微调（紧凑面板内观感确认），最终数值回写进代码常量；验证：观感确认后定稿
