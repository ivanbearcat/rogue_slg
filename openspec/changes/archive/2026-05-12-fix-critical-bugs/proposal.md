## Why

代码审查发现3个关键bug：`move_state_hero` getter返回错误变量导致移动逻辑异常；核心数值（total_score等）通过UI Label文本存取，动画期间会读到中间状态错误值；回合按钮禁用后恢复逻辑被注释掉，任何await异常都会导致永久软锁。

## What Changes

- 修复 `current.gd` 中 `move_state_hero` getter：`return hero` → `return _hero`
- **BREAKING** 重构 `current.gd` 中 `total_score` 和所有 `_score`/`_percent` 变量：用独立变量存储数据，Label仅做显示，getter不再从Label.text解析
- 修复 `turn_button` 永久禁用问题：在 `_on_turn_button_pressed` 末尾确保恢复按钮，并添加安全恢复机制

## Capabilities

### New Capabilities
- `turn-button-safety`: 回合按钮的安全恢复机制，防止永久禁用导致软锁

### Modified Capabilities
- `line-ending-normalization`: `current.gd` 中 score/percent 变量的数据存储方式从Label耦合改为独立变量

## Impact

- **`scripts/autoload/current.gd`**: 修改 `move_state_hero` getter、重构所有 score/percent 变量的存储方式
- **`scripts/game_manager.gd`**: 修复 turn_button 恢复、适配 current.gd 的变量重构
- **所有读取 `Current.total_score`、`Current.one_score` 等的代码**: 适配新的变量访问方式（行为不变，但内部实现改变）
