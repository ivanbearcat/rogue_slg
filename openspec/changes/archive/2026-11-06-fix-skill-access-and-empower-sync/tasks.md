## 1. 赋能 UI 单点同步（BUG 2，设计 D2）

- [x] 1.1 在 `scripts/ui/skill_1_ui.gd` 新增 `_sync_power_ui()`：按 `Current.power_skill` 直写 hero_ui_1/2 发光、`mask4` 显隐（!= 3 显）、三个按钮按下态；验证：函数内对照设计 D2 表逐字段一致
- [x] 1.2 `_skill_power_up()` 收口改写：删除分支内 mask4.show()/hide() 与 material 散写、无能量分支改"按钮弹回 + 同步"，末尾统一调 `_sync_power_ui()`；验证：手工路径（新开局面板）赋能切换 4 组组合（1→3、3→1、2→3、3→熄灭）图标均即时一致
- [x] 1.3 `_on_skill_power_reset()` 改为先置 `power_skill = 0` 再调 `_sync_power_ui()`（保持 hero_ui_1/2 熄灭、mask4 显示、按钮弹起）；验证：新局面板手动触发后技能 3 图标回锁定、"需要能量"遮罩重开
- [x] 1.4 headless 回归（复用/扩展 `test/scripts/skill_hover_diag`）：实例化面板、直写 `Current.power`，断言 1）Alt+3 赋能后 mask4 隐藏；2）随后触发技能 1 赋能 → mask4 重新可见且 skill_3_button 未按下；3）无能量按压任何赋能按钮后各图标状态不变；验证：测试脚本经现有 headless runner 全绿

## 2. 读档恢复可操作（BUG 1，设计 D1/D3）

- [x] 2.1 `scripts/game_manager.gd` `_restore_run_from_save` 收口段（`CursorManager.reset_cursor()` 附近、`finish_restore()` 之前、节点引用已就绪处）补 `_pre_hero_turn_begin` 同款英雄 idle 重置循环，`idle.exit()` 顺带赋 `clicked_hero`；验证：读档后按 1/2/3 或点技能图标 → 技能进入选中态并显示范围
- [x] 2.2 同段调用 `_sync_power_ui()` 一次，消除 `power_skill` 与 UI 三方失步（保存点嘲讽已赋能的读取场景）；验证：构造 `power_skill=3`、`power=1` 的存档流程，读档后技能 3 图标解锁、hero_ui_1/2 熄灭、按钮状态一致
- [x] 2.3 headless 回归（扩展 `test/scripts/save_flow_test`）：断言恢复完成后 `Current.clicked_hero != null` 且技能 UI gate 不再拦截（等效断言：`transition_to("idle")` 后 hero 状态名仍为 "idle" 且 `clicked_hero` 指向该英雄）；验证：测试脚本经现有 headless runner 全绿

## 3. 全量回归与收口

- [x] 3.1 全部 headless 测试合跑（buff/integration/save/skill 系列）无回归；验证：runner 输出 0 fail
- [x] 3.2 手工验收两 BUG 原始复现路径：主菜单"继续"进入 → 未点英雄直接按 Alt+1 与点击技能 1 图标可用且能攻击结算；嘲讽（Alt+3）赋能后按 Alt+1/Alt+2 或点其能量按钮 → 嘲讽图标即时暗掉（mask 重开）；验证：录屏或操作记录确认
- [x] 3.3 确认无存档副作用：完整跑一次"开局→边界快照→退出→继续→再边界快照"链路，`save.bin` 编解码与既有字段不变（未新增/删除 run_state 字段）；验证：连玩两回合再读档与保存点一致
