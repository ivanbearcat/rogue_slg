## 1. 信号签名变更

- [x] 1.1 修改 `hero_state/move.gd` 的 `hero_move` 信号声明，增加 `InputEvent` 参数
- [x] 1.2 修改 `hero_state/move.gd` 的 `input()` 方法，emit hero_move 时传递 event 对象
- [x] 1.3 修改 `hero.gd` 的 `_on_move_hero_move()` 方法，透传 event 参数到 hero_cmd 信号
- [x] 1.4 修改 `skills_state/coin_skill_move.gd` 的 `hero_move` 信号声明，增加 `InputEvent` 参数
- [x] 1.5 修改 `skills_state/coin_skill_move.gd` 的 `input()` 方法，emit hero_move 时传递 event 对象

## 2. hero_move 核心逻辑修改

- [x] 2.1 修改 `game_manager.gd` 的 `hero_move()` 方法签名，增加 `InputEvent` 参数
- [x] 2.2 在 `hero_move()` 中，用 event.global_position 通过 `to_local()` + `position_to_grid_index()` 计算目标 grid_index，替换原来直接读取 `Current.grid_index`
- [x] 2.3 修改 `game_manager.gd` 的 `_on_hero_cmd()` 信号处理，支持 hero_cmd 信号带参数传递

## 3. 验证

- [ ] 3.1 验证正常移动流程：单击英雄 → 悬停目标格子 → 点击 → 英雄移动到正确位置
- [ ] 3.2 验证快速移动：快速移动鼠标到目标格子并点击，英雄移动到鼠标实际所在格子
- [ ] 3.3 验证点击非移动范围格子：英雄不移动
- [ ] 3.4 验证金币技能移动(coin_skill_move)流程不受影响
- [ ] 3.5 验证mouse_entered/exited的UI效果(cursor显示、attack框)不受影响
