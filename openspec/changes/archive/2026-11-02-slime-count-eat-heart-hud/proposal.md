# slime-count-eat-heart-hud

## Why

扣血结算按 `damage = max(0, ceil((场上史莱姆数 - 盾) / 3))` 阶梯咬心，但玩家在结算前完全看不到这个数——场上堆了多少怪、本回合会掉几颗心，全靠心算，掉血经常显得"莫名其妙"。把这两个数搬上 HUD，能让"怪多会掉血"变成可读、可规划的信息，也顺带把结算公式初次可视化暴露出来。

## What Changes

- 新增 `round_process_bar/slime_count` 数字徽章：显示**场上**史莱姆数量（与 `_apply_hp_damage` 同口径，即 `enemys` 有效子节点数；预告史莱姆未入树、仅有 `grid.warning` 标记，天然排除）。回合开始后显示，场上数量变化时刷新。
- `hp_bar` 心形血条新增**掉血预告心**状态：按结算同款公式预览"若立即结算将掉的血量"，用 `images/ui_icon/eat_heart.png`（红心+绿史莱姆咬心图）从右向左替换满心区最右侧相应数量的贴图，其余满心保持 `heart2.png` 不变；结算掉血后这些位置原位变 `empty_heart2.png`（零位移、零跳变）。
- 公式、伤害数值、结算时序**完全不动**——纯 HUD 表现层。已明确放弃的方案：显示"还需击杀多少史莱姆才不掉血"的徽章。

## Capabilities

### New Capabilities

- `slime-hud-preview`: HUD 上场上史莱姆数量徽章与掉血预告心（eat_heart）的显示与刷新规则，保证预告与实扣结算永远同公式同口径。

### Modified Capabilities

<!-- 无：扣血公式、结算时序、defense_bar 均不变；本变更只新增 HUD 展示行为 -->

## Impact

- **代码**：`scripts/hp_bar.gd`（预告心贴图状态与刷新入口）；`scripts/game_manager.gd` / `scripts/autoload/current.gd`（slime_count 徽章引用与刷新钩子：回合开始、击杀、场上数量变化）；`scenes/main.tscn`（`round_process_bar` 下新增 slime_count 节点）
- **规格**：新增能力 `slime-hud-preview`
- **依赖**：素材 `images/ui_icon/eat_heart.png` 已就位（未提交）；`slime_count`/预告心共同复用 `_apply_hp_damage` 的数量口径，UI 不再引入第二套算法
- **风险**：`damage` 预览可能超过当前满心数（临近死亡），预告心数量需收敛到 `min(damage, 当前满心数)`；`player_defense`（铁壁/破甲/脆化/生命壁垒）与铁胃减伤在局内波动，预告必须跟随刷新否则会说谎
