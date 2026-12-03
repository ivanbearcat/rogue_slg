## 1. EffectManager 获得特效方法

- [x] 1.1 新增 `potion_gain_effect(count: int)`(fire-and-forget,`count <= 0` 静默):内层 TextureRect 弹跳(注意:只弹 `round_process_bar/scale_wrapper` 内层默认 scale=1 的 TextureRect,不可弹 scale=0.27 的 wrapper,见 design D2)+ 进度条 `buff_pop_effect` 白闪 + `float_number_effect` 返回实例注入血瓶图标(`icon_texture`,无文字后缀,`auto_free = true`)挂到 `round_process_bar`;图标路径、飘字偏移、字号档、scale_size 全部常量化。验证:代码审读符合 design D2/D3/D4,后续 3.x 用例通过

## 2. 发放点接线

- [x] 2.1 `_apply_score_heal()`:while 循环内记本波发放数,循环后 `if N > 0` 调用 `EffectManager.potion_gain_effect(N)`。验证:3.2 用例断言单波多瓶只触发一次且 N 正确
- [x] 2.2 `_apply_war_supply_heal()`:发放分支调用 `EffectManager.potion_gain_effect(1)`。验证:3.3 用例断言战场补给触发特效

## 3. mock 与测试

- [x] 3.1 `test/scripts/buff/mock_effect_manager.gd` 仿 `big_flow_effect` 记录模式新增 `potion_gain_effect` 记录器。验证:现有 buff 测试套件全绿
- [x] 3.2 基于 `test/scripts/effect/window_shake_flow_test.gd` 既有血瓶发放用例扩展:得分发放断言特效触发恰一次、参数 N 等于本波发放数。验证:用例通过
- [x] 3.3 边界用例:血瓶已满不触发、读档恢复(`_potion_count` 直写)不触发、开局赠瓶不触发、战场补给触发一次(N=1)。验证:用例通过

## 4. 观感校准

- [x] 4.1 运行试听:确认三信号同刻不抢戏、单波多瓶飘字 "+N" 清晰可读,回写 scale_size / 字号档 / 偏移定稿值(项目"试听后回写定稿值"惯例)。验证:目测定稿,常量值不再变动（用户实机试听确认通过:三信号同刻不抢戏、"+N" 清晰可读、居中放大与满值冻结读感正确,`POTION_*` 常量初值即定稿值,无需回写）
- [x] 4.2 试听反馈修正两则:①图标放大以中心为基点(`_potion_icon_pop_centered`,弹跳前置 pivot=中心、归 1 后复原,D2 补记);②血瓶经验满值冻结到白闪结束再落定归零(`Current.score_heal_ui_muted` 抑制 setter 链即时刷新,`_potion_progress_flash_settle` 闪后解除并按真实值一次刷新,D3 补记)。验证:流程测试断言中心漂移<1px、冻结窗≥白闪时长、闪后落定真实值(38/38 全绿)
