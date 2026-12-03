## Why

获得血瓶的反馈链路里,视觉信号只有一行小字计数 +1 和进度条清空:计数变化静默无感,进度条"填满→瞬间清空"反而像丢了东西;唯一强信号是音效,但单波多瓶经去重窗只响一声,视觉上无法区分这波拿到了几个。玩家无法醒目地感知"凑齐→兑换成功"的时刻。

## What Changes

- EffectManager 新增 `potion_gain_effect(count)` 统一收口获得反馈,同帧组合三个既有特效通道(fire-and-forget,不阻塞攻击结算演出):
  1. HUD 血瓶图标 pop(big_flow_effect,scale ≈2 弹跳回 1)
  2. 血瓶进度条 modulate 白闪(buff_pop_effect,把"清空"读成"兑换成功")
  3. 图标飘字(float_number_effect + 血瓶图标注入,绿色 "+N",固定垂直上飘,淡出后自毁;无文字后缀)
- game_manager 两处发放点显式接线并携带波形数量:得分累计回血 `_apply_score_heal()` 循环结束后按本波发放数 N 调用;战场补给 `_apply_war_supply_heal()` 以 N=1 调用
- 触发收口选发放点而非 potion_count setter:与音效"发放点 + 去重窗"既有先例同构,且天然避免单波多瓶时同帧对同一图标叠加多个 scale tween
- 边界行为零额外代码:血瓶已满、嗜血战意封顶、读档恢复(`_potion_count` 直写)、开局赠瓶、上限收缩 clamp 均天然不触发
- 音效与计数/按钮既有联动不变,无数据/存档结构变更

## Capabilities

### New Capabilities

(无)

### Modified Capabilities

- `economy-and-shop`: 血瓶系统 requirement 扩展获得反馈契约——发放时 SHALL 播放获得特效(图标 pop + 进度条白闪 + 数量飘字),覆盖得分发放与战场补给两条路径,并约束满瓶/读档/开局赠瓶 SHALL NOT 触发

## Impact

- `scripts/autoload/effect_manager.gd`: 新增 `potion_gain_effect(count)` 方法(复用 big_flow_effect / buff_pop_effect / float_number_effect,新增偏移与字号常量,遵循"试听后回写定稿值"校准惯例)
- `scripts/game_manager.gd`: 两处发放点各加一行接线(记本波发放数)
- `test/scripts/buff/mock_effect_manager.gd`: 仿 `big_flow_effect` 记录模式增加 `potion_gain_effect` 记录器
- 流程测试:基于 `test/scripts/effect/window_shake_flow_test.gd` 既有血瓶发放用例扩展特效触发断言
- 不触碰 addons/fx(治理纪律:仅经 EffectManager 收口)、不改存档结构与 config JSON
