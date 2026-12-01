# slime-count-eat-heart-hud — 技术设计

## Context

- 结算公式现状（`game_manager.gd:_apply_hp_damage`，本次不动）：`effective = 场上数 − player_defense`，`damage = ceili(effective / 3.0)`，铁胃减伤最终 −1（下限 0）；经核全项目其他"每 3 只"机制均为整除，唯此行 ceil——用户已确认**保持 ceil 现状**。
- 数据源分工：预告史莱姆是**未入树**的预生成实例（`_slime_create_array`，占位以 `grid.warning` 告警标记展示），入场时才 `add_child` 进 `enemys`；结算数的就是 `enemys` 子节点。所以"场上数量"与"预告排除"由现有结构天然保证，UI 直接复用即可。
- HUD 现状：`round_process_bar`（约 78×12 的紧凑角）下已有 `defense_bar`（0.35 缩放 HBox）与 `hp_bar`（8×8 心 ×5，`HBoxContainer`，只有满心 `heart2` / 空心 `empty_heart2` 两种贴图，由 `Current.hp_changed` 事件驱动 `update_hearts` 重建）；上方同类数字计数行（TextureRect3/TextureRect2 + 0.25 缩放 Label）提供了数字徽章的现成视觉模板。
- 素材已就位（未提交）：`images/ui_icon/eat_heart.png`（红心+绿史莱姆咬心合成图，与 `heart2.png` 同规格使用）。`little_slime.png`、`sword.png` 为徽章可选图标。

## Goals / Non-Goals

**Goals:**

- `slime_count` 数字徽章与预告心共用结算同款预览计算，任意时刻 HUD 与结算结果一致。
- 场上数量、防御值、减伤、血量任一变化后，HUD 及时反映（回合开始必刷新，回合内变化也刷新）。
- 爆破半径最小：不改结算逻辑、不改 `hp_bar` 对外方法签名兼容性（`play_damage_effect` / `play_heal_effect` / 现有 `update_hearts` 调用方不受破坏）。

**Non-Goals:**

- 不改扣血公式、时序、数值（ceil 保持，用户确认）。
- 不做"还需击杀多少只"徽章（用户明确放弃）。
- 不做设计稿 `tmp.html` 中的击杀清单、下回合沙漏、金勾等扩展件（远景，不在本期）。
- 不为预告心加独立动效（沿用既有扣血 `play_damage_effect` 抗性反馈即可）。

## Decisions

**D1. 单一预览计算入口，UI 与结算共用**
在 `game_manager.gd` 新增 `_get_pending_hp_damage() -> int`，内部即 `_apply_hp_damage` 的公式段（统计有效子节点 → ceil 阶梯 → 铁胃下限），`_apply_hp_damage` 也改为调用它后扣血。UI（徽章、预告心）只读这个函数的结果。
理由：预告与实扣永不漂移的唯一办法是同一份代码。备选"UI 侧自行复写公式"被否——公式改一处 UI 忘改的漂移风险正是本次要消灭的。

**D2. 刷新策略：低开销轮询 + 变化才重建**
`hp_bar` 与 `slime_count` 脚本在 `_process` 中比较缓存（场上子节点数、`player_defense`、`iron_stomach_reduction`、`player_hp`、`max_hp`），任一变化才重建贴图/文本。回合开始再由入场流程完成后的时序保证触发一轮（轮询兜底，不依赖后者）。
理由：击杀入口极度分散（攻击、技能、金币技能、精英/Boss 机制、分裂引连锁），逐一枚举"击杀后刷新"事件极易漏；轮询把遗漏风险归零，代价是每帧几次 int 比较。备选"EventBus 逐点挂钩"被否——挂漏一处 UI 就说谎，且不可测试。轮询同时天然覆盖 queue_free 延迟一帧的死亡时序（下一帧数量即对）。

**D3. 预告心 = 满心区最右侧替换，锚定"预告位置即掉血位置"**
`update_hearts(hp, max_hp, pending)` 增加可选参数 `pending`（默认 0，保持现有 `hp_changed` 事件调用兼容）：建心循环里，满心区间 `i >= hp - pending` 的贴图用 EAT。掉血结算后原位显示空心——预告的实际掉血与预览位置逐像素对应，无位移无跳变。
理由：满足"从右侧向左侧"的要求外，附赠语义连续性（预告的空间位置 = 结算后的空洞位置）。备选"预告心加在血条两端/独立行"被否——破坏"5 颗心 = 5 血"的既有读法。

**D4. 数值收敛与边界**
`pending_display = min(preview_damage, player_hp)`：临近死亡时不假装咬第 6 颗；`preview_damage = 0` 时贴图全为满心（无 EAT）。预告血量口径写死为"若当前时刻立即结算"——回合内分裂/召唤增多导致预告回升是正确行为，不是 bug。
理由：hp/max_hp 在局内会变（血瓶机制），收敛到满心数避免渲染越界；"立即结算"口径让 spec 场景可测（见 delta spec）。

**D5. 徽章视觉与摆放**
`slime_count` 作为 `HpBar` 同级的 Label/图标组合置于 hp_bar 同排左侧（参考设计稿 A 的 heart-notify 位置），图标用 `little_slime.png`，数字沿用计数行同款 LabelSettings（0.25 缩放体系）；锚定坐标实现时在 `main.tscn` 微调对齐 `defense_bar` 基线。
理由：与现有 HUD 语言零新词；同排从左到右读作"怪 → 后果（心）"的因果链。备选独立浮窗被否——空间与视觉噪音双输。

## Risks / Trade-offs

- [D2 轮询有最多一帧的视觉迟滞] → 心条元素仅 8px，迟滞不可感；换事件钩的漏挂风险远大于一帧延迟。
- [预告"若立即结算"与最终结算的场况差（回合内分裂/召唤增多/玩家击杀）] → 行为即设计：显示的是当前危险度读数而非预知未来；D1 保证口径恒等使两者最多差场况、不差公式。
- [预告心提高"快死了"的紧张感可能与血瓶提示叠加] → 本期不加动效/音效，观察反馈再议（Non-Goal 已列）。
- [slime_count 与预告心每帧重建的 GC 抖动] → 仅变化才重建（D2 缓存比较），重建频率 = 实际数量变化频率。
- [eat_heart 与 heart2 尺寸若不一致] → 建循环沿用 `STRETCH_KEEP_ASPECT_CENTERED` + 统一 `custom_minimum_size`（8×8），实现任务含尺寸比对检查。

## Migration Plan

纯新增 HUD 行为，无存档格式、无数据迁移、无 API 变更；回滚即移除 `slime_count` 节点与预告心逻辑（`hp_bar.gd` 恢复双贴图版）。素材文件未提交，随实现一并入库。

## Open Questions

无。公式口径（ceil 保持）、更新时机（实时刷新）、放弃击杀数徽章均已在探索阶段与用户敲定。
