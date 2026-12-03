## Context

获得血瓶现有反馈:计数 label 静默 +1、进度条瞬间清空、发放点播放 `potion_gain` 音效(带单波去重窗)。视觉上玩家无法醒目感知"凑齐→兑换成功"。本 change 在 EffectManager 内组合三个既有特效通道补齐获得反馈,不改数据与存档。动机与需求见 proposal.md 与 delta spec(economy-and-shop 血瓶系统)。

相关结构约束:

- 发放路径仅两条:`_apply_score_heal()`(while 循环,单波可多瓶)与 `_apply_war_supply_heal()`(恒 1 瓶);读档与开局赠瓶走 `_potion_count` 直写,不经过任何发放点
- HUD 血瓶簇:`round_process_bar` 下进度条 `blood_bottle_progress`、图标 `scale_wrapper`(scale 0.27)内层 `TextureRect`(默认 scale 1)、计数 label;全链路无祖先缩放
- 治理纪律:运行时特效仅经 EffectManager 收口;float_number 场景的 `icon_texture` 属性可独立注入并自带布局修正

## Goals / Non-Goals

**Goals:**

- 获得血瓶同刻三重视觉信号:进度条白闪、图标弹跳、血瓶图标 "+N" 绿色飘字;不阻塞结算演出
- 单波多瓶合并一次演出,数量与音效"单波一声"口径一致
- 非发放路径(满瓶/读档/开局/封顶/上限收缩)天然不触发,零额外防御代码

**Non-Goals:**

- 不改音效(既有 potion_gain 与去重窗原样保留)
- 不做"进度条凑齐过程"的阶段性演出,不做图标飞行演出(档位 5 已否决)
- 不动使用血瓶的回血特效(契约已有,现状不变)

## Decisions

**D1 触发收口:发放点显式调用,不进 potion_count setter。**
理由:发放点能拿到波形数量 N;单波多瓶时 while 循环逐次 `+= 1`,setter 方案会同帧对同一节点叠 N 个 scale tween 且拿不到 N,正确实现需延迟合并,复杂度不值;音效已确立"发放点 + 去重窗"先例,视觉同构最可读。备选(setter 净增检测,渠道无关惯例)被否。
形态:`_apply_score_heal()` 循环内记本波发放数,循环后 `if N > 0` 调一次;`_apply_war_supply_heal()` 发放分支调一次(N=1)。

**D2 图标弹跳目标:`scale_wrapper` 内层 TextureRect,不弹 wrapper。**
理由:`big_flow_effect` 结束时 scale 归 1 而非原值;wrapper 的 0.27 会被归 1 直接毁掉布局。内层 TextureRect 默认 scale 1,归 1 即复原,天然安全。图标实际仅 ~11px,`scale_size` 需给到约 2 才有观感(常量,试听定稿)。
**放大基点 = 图标中心**(试听反馈修正):`big_flow_effect` 的缩放基点是 pivot_offset 零点(左上角),且因 HFlowContainer 浮空 BUG 全局禁改 pivot;血瓶 icon 是 scale_wrapper(普通 Control,无自动布局)的手动偏移子节点,不在容器内,可安全置 pivot=中心弹跳,scale 归 1 后复原基点。实现见 EffectManager._potion_icon_pop_centered(弹跳前置 pivot,结束复原,fire-and-forget)。

**D3 进度条反馈:复用 `buff_pop_effect`(纯 modulate 白闪)。**
理由:零布局风险;不新写特效代码。
**满值冻结→白闪→再落定**(试听反馈修正):发放循环内 setter 链会把进度瞬间清空,白闪闪在空条上读感奇怪。改为发放前置 `Current.score_heal_ui_muted` 冻结进度 UI(进度条与数值 label 保持发放前满值,"凑齐过程"的填条仍实时),白闪(约 0.25s)结束后由 EffectManager._potion_progress_flash_settle 解除冻结并按真实值一次刷新落定;无发放分支(满瓶储备)立即解除。置位方 = game_manager._apply_score_heal,解除方 = EffectManager(白闪结束/gm 缺失/进度条缺失各路径均保证解除),reset_run_state 兜底清标志防跨战局残留。

**D4 飘字:`float_number_effect` 返回实例后直接注入 `icon_texture`,不经 `float_context_buff`。**
理由:`float_context_buff` 是 buff/debuff 执行窗口的共享上下文,血瓶飘字与之无关,直接赋值更干净且 setter 自带布局修正;无文字后缀(定稿),图标已语义化;`auto_free = true`(父节点整局存活,防堆积)。挂载到 `round_process_bar`(scale 1 链路,无需计分板式祖先缩放补偿),位置偏移与字号档集中为常量,按项目"试听后回写定稿值"惯例校准。

**D5 API 形状:`EffectManager.potion_gain_effect(count: int)`,fire-and-forget。**
理由:单入口承载三个子特效,调用方一行接线;`count <= 0` 静默守卫;不 await,不阻塞调用方结算流程。

## Risks / Trade-offs

- [big_flow_effect 结束归 scale 1 的特性] → 严格只作用于默认 scale=1 的内层 TextureRect(见 D2);任务清单显式标注,防实现时误弹 wrapper
- [同帧重复触发叠 tween] → 两发放路径时刻互斥(攻击结算 vs 商店购买),同帧不可能同时发放;N 守卫兜底
- [飘字字号/偏移/弹跳幅度观感] → 全部常量化集中定义,试听后回写定稿值(项目既有校准惯例),不改 API
- [mock 环境完整性] → buff 测试的 mock_effect_manager 须同步新增记录器,否则发放路径在测试环境调用会落空报错;随任务一并落地

## Migration Plan

纯增量:新增 EffectManager 方法、两处发放点各一行接线、mock 记录器与测试。无存档/配置/场景结构变更;回滚即移除接线与方法,无残留状态。
