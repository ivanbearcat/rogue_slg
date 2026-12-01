## Why

英雄沿路径行走时(`Current.id_path` 非空),自带技能的触发入口有 `id_path` 防护会被忽略,但金币技能按钮(点击和快捷键同收口于 `_on_coin_skill_X_pressed`)没有这道防护。触发时会先发出 `reset_all_hero_skills` 事件,把走路中的英雄强行从 `move` 状态切到 `idle`,`move.update()` 的走路循环随之停止——英雄卡在两格之间,`id_path` 残留,导致重新移动、自带技能、回合结束按钮(`while id_path.size() > 0: await`)全部被卡死。

## What Changes

- 在 `_on_coin_skill_1_pressed` / `_on_coin_skill_2_pressed` / `_on_coin_skill_3_pressed`(game_manager.gd)入口增加与自带技能同款的 `Current.id_path` 防护:英雄行走中时忽略本次触发。
- 防护命中时发出既有的 `reset_all_button` 事件,复位三个金币按钮的按下态(toggle 按钮在 handler 前已被自动按下,裸 return 会留下"按钮按下但技能未装填"的脏视觉)。
- 不修改 `reset_all_hero_skills` 的处理逻辑、不修改状态机;自带技能现有行为不变。
- 附带收益:堵住"行走中触发移动金币技能"导致 `coin_skill_move` 与 `move` 抢占 `id_path`、完成分支不置 `is_moved` 的二次移动漏洞路径。

## Capabilities

### New Capabilities

(无)

### Modified Capabilities

- `coin-skill-usage`: 新增需求——英雄行走中(`Current.id_path` 非空)时,金币技能(按钮点击或快捷键)不响应且不打断行走;按钮视觉被复位,行走正常继续直至走完。

## Impact

- 代码:仅 `scripts/game_manager.gd` 的三个金币技能按下处理函数,各加约 3 行防护。
- 行为:行走期间(约 1~2 秒)所有金币技能暂不可触发,与自带技能行为对齐;金币技能的一次性消耗、禁用、商店重置等既有规则不受影响。
- 涉及的既有防护依赖:`hero_move()` 的 `id_path` 防护、回合按钮的 `id_path` 等待循环、撤回移动按钮的 `is_moved` 防护均保持不变。
