# Tasks

## 1. 资产前置

- [x] 1.1 编辑器打开项目一次，让 `images/character/boss_Slime*.png` 生成 `.import`；验证 8 张新表（elite_Slime*/boss_Slime*）在 Godot 中均可加载（文件系统面板可见、无导入报错）

## 2. 形象切换核心（slime_small.gd，design D1/D2）

- [x] 2.1 实现 tier 精灵表映射与 SpriteFrames 运行时构建（elite/boss × 四族色，切帧矩形与 .tscn 一致：idle x=0..160 六帧、die x=288..416 五帧，动画名保持 `idle`/`die`），按 (tier, 颜色) 键懒建缓存；验证：临时代码取 "elite_red"/"boss_blue" 键，帧数、动画名、族色贴图正确
- [x] 2.2 `is_elite`/`is_boss` 改为带 setter 的属性并接入 `_apply_tier_visual()`：节点就绪时即时换装，未入树时只存标志，`_ready()` 按标志兜底刷一次；验证：a) 实例化→赋标志→入树显示新形象（读档路径时序）；b) 已入树实例直接赋标志即时换装；c) 普通史莱姆外观不变
- [x] 2.3 冒烟：击杀一只精英与一只 BOSS，die 动画完整播放且死亡音效触发（FRAME_SFX 按动画名工作）；验证：无脚本错误、音效可闻

## 3. 红/紫描边移除（game_manager.gd，design D4）

- [x] 3.1 `_spawn_elite_slime` 与 `_spawn_boss_slime` 删除描边 shader 参数设置；验证：精英关/BOSS 关开局生成的新形象不带红/紫描边
- [x] 3.2 `_rebuild_slimes_from_data` 删除 boss/elite 描边恢复分支（power 青色分支保留）；验证：存读档回归通过，读档后精英/BOSS 显示新形象且无描边，能量史莱姆读档后仍有青色描边

## 4. 重掷豁免（design D3）

- [x] 4.1 `slime_reroll` 入口拒绝精英/BOSS 并返回是否实际执行；验证：对精英/BOSS 调用返回"未执行"且其颜色、点数、形象不变
- [x] 4.2 调用方按返回值收口消耗：重掷点数/重掷颜色作用于精英/BOSS 时不进入 `_clicked_public_action`（技能不消耗、按钮仍可用）；重掷所有照常消耗并跳过精英/BOSS；史莱姆混沌跳过精英/BOSS；验证：三种途径各实测一次，使用状态与目标变化符合 specs 场景
- [x] 4.3 重掷单体模式悬停分派跳过精英/BOSS 所在格；验证：悬停精英/BOSS 格无红框、悬停普通史莱姆格有红框

## 5. 回归与视觉校验

- [x] 5.1 跑既有相关测试（save_flow_test、reset_turn_test、window_shake_flow_test、smoke_gate_tooltip 等）；验证：全部通过，无因换装引入的回归
- [x] 5.2 四族色同屏视觉校验：精英/BOSS 各四族色与普通史莱姆同屏，族色可读（同色门槛判定不歧义）；确认体型观感，必要时调整 tier scale 常量（design D5）；验证：截图留档、观感确认

## Workflow follow-up

- 归档前先 `openspec sync` 把两个 delta 并入主 spec（项目规则：归档不得跳过 sync）
- sync 后归档变更并验证归档结果
