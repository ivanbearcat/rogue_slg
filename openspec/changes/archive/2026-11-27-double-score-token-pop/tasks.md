## 1. buff 申报制改造

- [x] 1.1 `double_score_buff.gd`：删除 `float_number_effect` 两行、新增 `BuffSystem.declare_score_contribution(Current.once_total_score)`、置 `token_birth_pop = true`；验证：改造后 `total_score` 照常累加（数值路径不变断言），申报列表出现一条 +once_total_score 记录
- [x] 1.2 `coin_skill_system.gd` `double_score_clicked`：注册改为 `DoubleScoreBuff.new({"buff_icon": "res://images/coin_skill_icon/double_score.png"})`；验证：申报记录 `icon_path` 为双倍攻击图标路径

## 2. 编排器与 token

- [x] 2.1 `hero.buff_icon` 写入方全库审计（grep），确认节点专属或按 design D3 风险项收紧起飞点条件为 `token_birth_pop` 声明；验证：审计结论记录在案，起飞点条件确定
- [x] 2.2 `score_balloon_orchestrator.gd` `_launch_position` 三级分支：栏图标优先 → 无栏图标时英雄头顶 `buff_icon` 节点全局中心（只判节点在树内，不判 texture）→ 气球位兜底；验证：双倍 token 从头顶图标位置起飞（clear_buff 置 null texture 后仍正确，spec「无栏图标效果从其实际图标位置起飞」场景）
- [x] 2.3 申报记录携带弹起标记：`declare_score_contribution` 读取 buff 的 `token_birth_pop` 写入申报条目；验证：申报列表含标记，普通 buff 申报不带标记
- [x] 2.4 `score_token.gd` 弹出生段（3.2 目测定稿改版）：上抛 40px 至顶点（越过气球，上段 EASE_OUT）→ 自顶点加速下落从气球文字上沿直接进入气球（下落段 EASE_IN，常量集中头部）；验证：顶点高度 == 出生位上方 40px、下落终点 == 气球中心（穿越文字上沿）、`token_arrived` 信号时序口径不变
- [x] 2.5 `perform` 按申报标记分支调用弹起段 + 头顶图标 `buff_pop_effect`（texture 有效时才闪）；验证：弹起期间其他 token 错峰发射时刻不变（spec「弹起不影响其他 token」场景）、闪烁不阻断演出

## 3. 验证与定稿

- [x] 3.1 probe 增补：双倍申报记录断言、气球吸收后 2× 骰型分滚动断言、英雄位置无旧式飘字断言、木琴音阶序号正常推进（对照 delta spec「双倍攻击得分 token 化」四场景）；验证：score_declaration_probe / score_show_probe 增补用例全过
- [x] 3.2 弹起观感目测定稿（编排器 5.3 观感校准惯例）：实机演示三轮迭代定稿——单驼峰动线（上抛 30px 越顶，自顶点从气球文字上沿直接落入气球）、图标等比 contain 不变形 + 渲染墨迹间隔 +2px 三素材统一；验证：owner 拍板定稿值
