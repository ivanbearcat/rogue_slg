## Why

双倍攻击（`double_score_buff`）是 post_attack 管线内最后一个未接入申报制的 buff：它仍在英雄位置直接弹出旧式伤害飘字（无图标、与气球演出风格割裂），违反 `post-attack-score-balloon` 的「得分贡献即时申报」要求（管线内效果不得自行弹飘字、必须申报）。视觉上其他 buff 都是"图标 + 数字"token 飞入气球，唯独双倍攻击是异类。

## What Changes

- `process_buff()` 移除 `float_number_effect` 旧伤害字体，改为申报制：数值路径不变（`total_score += once_total_score`），新增 `declare_score_contribution(once_total_score)`
- 注册时传入 `buff_meta`（含 `buff_icon: double_score.png`），使申报 token 携带双倍攻击图标（与 BUFF token 同款"图标 + 数字"样式，含透明边裁剪）
- 编排器起飞点扩展：无 BUFF/DEBUFF 栏图标的 buff 以英雄头顶 `buff_icon` 全局中心为起飞点（双倍攻击图标在头顶，不在栏内）
- 双倍攻击 token 特有出生动画（方案 X）：在头顶图标处出生 → 弹起约 0.2s 上抛回落 → 接现有 `fly_to` 弧线飞入气球；起飞时头顶图标 `buff_pop_effect` 闪烁
- 气球吸收：token 到达即 `absorb(另一份得分)`，气球数字滚动累加（另一份得分 = `once_total_score` = 骰型得分，无其他贡献时气球定格 2× 骰型分）；其余 token 的错峰连发、音阶、入账时序全部不变

## Capabilities

### New Capabilities

（无）

### Modified Capabilities

- `post-attack-score-balloon`: 新增「双倍攻击得分 token 化」要求（申报制整改 + 弹起出生 + 气球吸收）；「token 错峰连发与来源归属」扩展起飞点规则（英雄头顶图标）并声明出生动画不影响其他 token

## Impact

- `scripts/buff/double_score_buff.gd`：process_buff 重写（删飘字、加申报）
- `scripts/coin_skill_system.gd`：`double_score_clicked` 注册传 meta
- `scripts/ui/score_balloon_orchestrator.gd`：起飞点分支（`_launch_position`）、弹起出生动画接线（可能触及 `score_token.gd` 增加出生动画参数）
- 测试：申报/演出 probe 需覆盖双倍攻击路径
- 无数值语义变化（加分路径保持），纯演出层 + 申报制补齐
