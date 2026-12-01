## 1. 命中帧信号

- [x] 1.1 `scripts/autoload/current.gd`：在 `attack_animation_finished` 旁声明瞬态标志 `attack_hit_frame_reached = false`（不加入存档编解码）；验证：headless 跑 save 相关测试（save_codec_test 等）确认零影响
- [x] 1.2 `scripts/hero.gd`：`_on_animated_sprite_2d_frame_changed` 开头新增——当前动画在 `FRAME_SFX` 有 attack 音效帧且行进到该帧时置 `Current.attack_hit_frame_reached = true`（复用现有表，音效逻辑原样保留在后）；验证：目测攻击动画命中帧同刻 attack 音效照常播放，打点确认标志同帧为 true

## 2. 门闸与起播后移

- [x] 2.1 `scripts/skill_system.gd` `skill_attack()` 入口：`Current.action_lock = true` 旁复位 `Current.attack_hit_frame_reached = false`（每次点击=新时序窗口）；验证：连续两次攻击第二次门闸不误放行
- [x] 2.2 击杀循环（`play("die")` 行）：循环前声明 `death_slimes` 数组，循环内 `play("die")` 换成 `death_slimes.append(slime)`，其余数据计算（slime_die_sum/档位/消耗匹配）原地不动；验证：门闸前断点确认名单与档位数据在点击瞬间已齐
- [x] 2.3 `if Current.slime_die_sum > 0:` 块内、`await Tools.time_sleep(0.6)` 之前插入门闸：`while not 标志 and attack_animation_finished == 0 and 未超时(2.0s): await sleep(0.01)`，门闸后 `for slime in death_slimes: play("die")`；抖动调用保持在 0.6 等待之后原位不动；验证：目测点击→命中帧前史莱姆不死亡、命中帧统一起播、爆浆音效与抖动相对位置不变

## 3. 测试与回归

- [x] 3.1 `test/scripts/effect/window_shake_flow_test.gd` `_source_scan_hooks`：新增两条源码扫描——`play("die")` 必须位于门闸 `while` 之后、命中帧信号置位必须存在于 hero.gd；现有"击杀挂点在 0.6s 等待之后"等断言不改；验证：headless 运行该测试全部通过
- [x] 3.2 回归：headless 运行 impact-frame-sfx 相关测试与击杀链路相关测试（slime-kill-empower / full_range_assault 等 buff 测试），确认数据结算时序未受演出后移影响；验证：相关测试零失败

## 4. 实机目测验收

- [x] 4.1 Godot 实机目测：点击后攻击蓄力阶段史莱姆保持原状、命中帧瞬间齐播死亡且同刻抖动、爆浆音效档位与节奏经用户实机标定（die 帧1，起播后0.2s）、精英/BOSS 击杀抖重档不变；验证：用户目测定调并手动标定音效帧号（design.md Open Question 的验证路径收口）

## 5. 迭代修订：击杀抖动提前到命中帧（实机目测反馈：死亡起播领先抖动 0.6s 观感太靠前）

- [x] 5.1 规格修订：window-shake 击杀挂点从"die 高潮帧（与死亡音效同帧对齐）"改为"攻击命中帧（与 die 起播同刻）"（本变更 specs/window-shake 增量 REMOVED+ADDED，校验器对 MODIFIED 改名按未找到拒绝）；slime-death-timing 的"击杀演出链相对时序不变"需求改写（抖动与起播同刻、音效留高潮帧）；proposal/design（D5）同步更新；验证：openspec validate 通过
- [x] 5.2 `scripts/skill_system.gd`：击杀抖动调用上移到 die 起播 for 循环之后（与起播同刻），删除 `await Tools.time_sleep(0.6)` 高潮帧等待及其注释（得分气球出生时刻随流程前移，符合 post-attack-score-balloon"攻击骰型得分确定时出生"）；验证：目测命中帧三合一同刻
- [x] 5.3 `test/scripts/effect/window_shake_flow_test.gd`：击杀挂点断言改写——抖动必须位于门闸 while 与 die 起播之后、击杀链不再含 0.6s 等待；slime-death-timing 两条扫描（die 在门闸后、hero.gd 置位存在）保持；验证：headless 运行全部通过
- [x] 5.4 回归复跑：window_shake_flow_test + 击杀链路 buff 测试（slime-kill-empower / full_range_assault 等），确认零新增失败；验证：与基线一致

## 6. 迭代修订二：死亡起播与抖动同刻回到点击后 0.6s（实机目测反馈：命中帧≈0.4s 抖动过早）

- [x] 6.1 规格再修订：slime-death-timing 起播锚点从"攻击命中帧"改为"点击后 0.6s 节拍（命中帧门闸作下限）"；window-shake 增量需求改为"击杀抖动与死亡起播同步"（REMOVED+ADDED，抖动回 0.6s 节拍与起播同刻）；proposal/design（D4/D5/Context/Goals/Risks）同步更新；验证：openspec validate 通过
- [x] 6.2 `scripts/skill_system.gd`：门闸改为"命中帧 + 0.6s 节拍"双下限（`Time.get_ticks_msec()` 墙钟 deadline，兜底条件不变），门闸后 die 起播与抖动同刻不变；验证：目测死亡+抖动在点击后 0.6s 同刻、命中帧时刻只有 attack 音效
- [x] 6.3 `test/scripts/effect/window_shake_flow_test.gd`：击杀挂点断言更新——门闸含命中帧条件与 0.6s 节拍、die 起播在门闸后、抖动与起播同刻、无独立 0.6s 手调等待；验证：headless 运行全部通过
- [x] 6.4 回归复跑：window_shake_flow_test + 击杀链路 buff 测试，确认零新增失败；验证：与基线一致
