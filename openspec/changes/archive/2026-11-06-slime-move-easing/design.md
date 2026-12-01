## Context

现状(见 proposal.md 的 Why):
- `scripts/slime_small.gd` 的 `_process` 用 `move_toward(target, 15 * delta)` 恒速线性移动,起停硬切;到达时置空 `target_position` 并调用 `reset_astar_solid()`
- 四种颜色史莱姆场景(`slime_small*.tscn`)共用此脚本
- 外部对 `target_position` 的赋值共 8 处(`game_manager.gd:860/974`、`coin_skill_system.gd:195/210/225/240`、`skill_system.gd:303`),`Current.has_move_slime` getter 以 `target_position != Vector2.ZERO` 判定"是否有史莱姆在移动"
- 渲染栈:NEAREST 过滤 + 相机 zoom=4 + 精灵 scale 0.6 + 视口 1280x720 —— 亚像素位移的颗粒感根源,本提案不处理(见 Non-Goals)

## Goals / Non-Goals

**Goals:**
- 移动观感:起步快、落格柔,单格耗时从 ~1.07s 降到 ~0.4s
- 保持全部既有契约:`target_position` 赋值即移动、到达即置空并重置寻路障碍、移动中可被重定向
- 单文件改动,不触碰任何调用点

**Non-Goals:**
- 方案 B(像素对齐/纹理缩放修正):颗粒感的渲染根源仍在,由后续提案处理
- 方案 D(跳跃动画、落地挤压):视觉包装后续提案
- 不改造 `has_move_slime` 轮询结构
- 不修复 `openspec/specs/simultaneous-slime-movement/spec.md` 的既有格式问题(delta 格式缺 Purpose),仅在归档时注意

## Decisions

1. **速度 40 px/s(常量 `MOVE_SPEED`)** —— 已确认。
   - 备选:30 px/s(提速一倍但仍偏慢)、直接对齐英雄的 100 px/s(一群史莱姆齐动会显得躁)。
   - 40 px/s 配 ease-out 观感快于实际速度,且与英雄 0.16s/格保持明显的节奏差。

2. **缓动曲线 `TRANS_SINE` + `EASE_OUT`(起步快、落格柔)** —— 已确认。
   - 备选:`TRANS_QUAD`/`TRANS_CUBIC` + OUT 更"弹",但那接近方案 D 的效果,本阶段先用温和曲线;线性(现状)即"又僵"的直接原因。
   - 史莱姆每次只走一格,没有路径中段,ease-out 是最合适的单段曲线。

3. **实现形态:`target_position` 改为带 setter 的属性,内部启动 Tween** —— 已确认。
   - 备选:留在 `_process` 手写缓动公式(归一化进度 + lerp)。diff 虽相近,但需要自管进度/起止状态,到达判断逻辑要重写,容易引入边界错误;tween 由引擎管理时序,`finished` 回调天然对应"到达"事件。
   - setter 内显式 `target_position = value` 存回 backing 字段(Godot 4 属性 setter 不会自动赋值)。

4. **移动中重定向 = kill 旧 Tween + 从当前位置重启**。
   - 被 kill 的 Tween 不触发 `finished`,因此旧目标不会误触发"到达处理",与原 `move_toward` 中途改道语义一致。
   - 时长按 `position.distance_to(to) / MOVE_SPEED` 实时计算,改道后速度恒定。

5. **到达逻辑迁入 `finished` 回调;时长下限 `maxf(dur, 0.001)`**。
   - 置空 `target_position` + `reset_astar_solid()` 原样搬入回调,逐次到达的语义不变。
   - 下限防止"目标即当前位置"时 0 时长 Tween 的边界行为。

## Risks / Trade-offs

- [节点在移动中死亡(queue_free)] → Tween 绑定在发起节点上,随节点失效,无悬挂回调;无需额外清理。
- [颗粒感不会完全消失] → 纹理游动的根源是 NEAREST + zoom=4 + scale 0.6 的非整数纹素映射(2.4 屏幕px/纹素),A 阶段只治"慢/僵"。预期 A 落地后仍有残余颗粒感 → 由后续 B/D 提案处理,验收时以"不卡不僵"为准,不以"完全平滑"为准。
- [提速缩短回合等待] → 回合流程轮询 `has_move_slime` 的等待随移动结束而提前结束,是纯收益;确认无任何逻辑依赖移动时长(回合节奏由动画 await 驱动,非移动时长)。
- [主 spec 文件既有格式问题] → `openspec/specs/simultaneous-slime-movement/spec.md` 为 delta 格式且缺 Purpose,`openspec show` 已报错;归档/同步本提案的 delta 前需先处理该文件结构,否则可能合并异常。

## Migration Plan

单文件手动修改,无数据/存档迁移。回滚即 git revert 该文件。验收两条:
1. 敌人回合观感:缓出、约 0.4s/格
2. 移动途中击退:平滑改道,不残留半路状态

## Open Questions

(无 —— 三个关键决策均已确认;速度与曲线留一个常量/枚举的调参空间即可)
