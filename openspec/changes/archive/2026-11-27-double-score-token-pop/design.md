## Context

现状与约束（动机见 proposal.md - Why）：

- `double_score_buff.gd` 现状：`process_buff()` 里 `float_number_effect(once_total_score)` 旧伤害字体 + `total_score += once_total_score` 直接加分；post_attack 管线 ONCE 生命周期，管线内其余 buff 均已申报制。
- 申报基础设施已有：`BuffSystem.declare_score_contribution(delta)`（数值写入仍由效果自身负责，API 只做记录+归属）、`take_score_declarations()`、编排器 `perform(申报列表)`；`do_buff` 为每个 process_buff 提供 `_declare_context_buff` 归属窗口。
- `DoubleScoreBuff.new()` 空构造 → `buff_meta` 为空 → 申报 `icon_path` 为空 → token 无图标。唯一注册点：`coin_skill_system.double_score_clicked`。
- 编排器 `_launch_position(buff)` 只认 BUFF/DEBUFF 栏图标（`buff_texture`/`debuff_texture`），失效回退气球位起飞。双倍攻击图标在英雄头顶 `hero.buff_icon`（TextureRect），不在栏内。
- 静默窗口已存在：`Current.total_score_display_muted` 在演出期间兜住直加的 UI 跳变，数值路径无需任何改动。
- token 演出机制：错峰 0.35s 发射、飞行 0.6s 贝塞尔弧线、到达 `absorb` 滚动 + 弹跳脉冲 + 木琴音阶、连发窗口 9s。
- ⚠️ 关键时序：`do_buff` 内每个 ONCE buff `process_buff()` 后立即 `clear_buff()`（双倍的 clear 会把 `hero.buff_icon.texture` 置 null），而 token 发生在全部管线执行完之后的 `perform` 阶段——起飞点依据不能依赖 texture 存活。

## Goals / Non-Goals

**Goals:**

- 双倍攻击接入申报制，token 与 BUFF token 视觉同款（图标 + 数字，含透明边裁剪）
- 方案 X 弹起出生动画：头顶图标处上抛回落，再接现有弧线飞入气球
- 其他 token 的发射节奏、音阶、入账时序零变化

**Non-Goals:**

- 不改数值语义（`total_score += once_total_score` 路径原样保留）
- 不改其他 buff 的 token 行为、不改气球/入账机制
- 不给双倍攻击进 BUFF 栏图标（它是用完即删的 ONCE 技能 buff，头顶图标才是它的归属地）

## Decisions

**D1 process_buff 改造（删飘字 + 加申报）**

```gdscript
func process_buff():
    Current.public_lock_array.append("double_score")
    Current.total_score += Current.once_total_score
    BuffSystem.declare_score_contribution(Current.once_total_score)
    Current.public_lock_array.erase("double_score")
```

删除 `float_number_effect` 两行；申报值 = `once_total_score`（本次骰型得分）。数值路径零变化，与申报制惯例（"数值写入仍由效果自身负责"）一致，无双写风险。

**D2 注册时注入 meta（申报带图标）**

`double_score_clicked` 改为 `DoubleScoreBuff.new({"buff_icon": "res://images/coin_skill_icon/double_score.png"})`。申报记录的 `icon_path` 取 `buff_meta.buff_icon` → token 自动走现有 `_load_icon` 透明边裁剪，与 BUFF token 同款。仅此一处注册点，无其他构造方受影响。

**D3 起飞点分支：按节点有效性而非 texture（关键）**

`_launch_position(buff)` 扩展为三级：

1. 栏图标（`buff_texture`/`debuff_texture`，现状优先）
2. 来源无栏图标 → `hero.buff_icon` **节点的全局中心**（只判断节点在树内，不判断 texture）
3. 均失效 → 气球位起飞（mock/测试兜底，现状回退）

依据是 clear_buff 时序：双倍的 `clear_buff()` 在演出前把头顶 texture 置 null，若以 texture 为条件会在演出时错误回退到气球位；而头顶图标**节点位置**始终有效，token 起飞点不受清理影响。实现时需审计 `hero.buff_icon` 的全部写入方，确认该节点专属于技能 buff 图标位。

**D4 弹起出生动画（方案 X）与声明通道**

- `score_token.gd` 出生弹起段（任务 3.2 目测定稿改版，owner 拍板动线）：上抛 40px
  至顶点（越过气球，QUAD EASE_OUT 减速升顶）→ 自顶点加速下落直接进入气球中心
  （QUAD EASE_IN，近竖直下落自然穿越气球文字上沿）——单驼峰动线，无回落出生位
  的二次反弹（旧"回落出生位再接弧线"在头顶短弦上目测读作弹跳两下，已废弃）
- 弹起标记的声明：Buff 基类增加可选属性（如 `token_birth_pop`，默认 false），`DoubleScoreBuff` 置 true；`declare_score_contribution` 将其带入申报记录；`perform` 按记录分支调用弹起段
- 理由：来源效果自己声明出生动画，编排器不硬编码 buff 类型；未来其他头顶来源效果可复用
- 弹起为 token 自身动画，不阻塞发射循环（fire-and-forget），其他 token 错峰节奏零影响（spec「弹起不影响其他 token」场景）

**D5 头顶图标闪烁**

`perform` 中现对栏图标调 `buff_pop_effect(panel)`；双倍攻击无栏图标 → 对 `hero.buff_icon` 调用（TextureRect 为 Control，API 兼容）。texture 已被 clear 置 null 时跳过闪烁（仅视觉降级，不阻断）。

**D6 吸收/音阶/入账零改动**

token 到达走现有 `_on_token_arrived → absorb(delta)`：数字滚动 + 弹跳脉冲 + 木琴音阶（正 token 占第 n 阶）自动生效；气球种子 + 另一份得分累加语义由现有机制承载，无新代码。

## Risks / Trade-offs

- [`hero.buff_icon` 被其他系统写入导致起飞点误判] → 实现前审计全部写入方（现 grep 仅 `double_score_buff.gd` 与 `hero.gd` 定义）；若发现共用者，起飞点条件收紧为"申报 buff 声明了 token_birth_pop"（标记即权限）
- [弹起期间负向 token 先到达、气球数字先减后加的观感] → 属现有逐枚吸收机制的正常表现（顺序 = 发射序 = 管线序），不额外处理
- [弹起参数（0.2s/20px）观感未定稿] → 惯例同编排器 5.3 观感校准：常量集中头部，目测定稿后回写
- [测试环境 mock 无头顶图标节点] → D3 三级回退兜底（气球位起飞），probe 断言以"不阻断演出"为准

## Migration Plan

1. `double_score_buff.gd`：D1 改造 + `token_birth_pop = true`
2. `coin_skill_system.gd`：注册传 meta（D2）
3. `score_balloon_orchestrator.gd`：起飞点三级分支（D3）+ 闪烁分支（D5）
4. `score_token.gd`：弹起段（D4）
5. probe 增补：双倍申报记录、起飞点断言、气球 2× 骰型分场景、数值路径不变断言

回滚：移除申报调用即回旧路径（仅应急——旧路径违反 `post-attack-score-balloon` 申报规格）。

## Open Questions

- 弹起时长/高度：owner 已定稿动线（40px 上抛越顶 + 文字上沿直接落入）；上抛/落入时长（0.2s/0.15s）待复检微调，不阻塞实现
