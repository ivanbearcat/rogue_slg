## 1. 修复 move_state_hero getter

- [x] 1.1 在 `scripts/autoload/current.gd` 第53行，将 `return hero` 改为 `return _hero`

## 2. 重构 score/percent 变量存储方式

- [x] 2.1 为6个 score 变量添加内部存储：`var _one_score: int = 0` 等，修改 setter 写入内部变量+Label，getter 从内部变量读取
- [x] 2.2 为6个 percent 变量添加内部存储：`var _none_percent: int = 0` 等，修改 setter 写入内部变量+Label（带%），getter 从内部变量读取
- [x] 2.3 为 `total_score` 添加内部存储：`var _total_score: int = 0`，修改 setter/getter
- [x] 2.4 为 `base_score` 和 `percent_score` 添加内部存储，修改 setter/getter
- [x] 2.5 验证所有 score/percent 变量的外部调用点行为不变

## 3. 修复 turn_button 永久禁用

- [x] 3.1 在 `_on_turn_button_pressed` 函数末尾（第805行附近），取消注释或添加 `turn_button.disabled = false`
- [x] 3.2 在 `_pre_hero_turn_begin` 函数中添加 `turn_button.disabled = false` 作为兜底恢复
- [x] 3.3 验证回合按钮在正常回合流程结束后恢复可用

## 4. 验证

- [x] 4.1 启动游戏，确认无 Parser Error
- [x] 4.2 验证 `Current.move_state_hero` 在英雄移动时返回正确的英雄
- [x] 4.3 验证 score/percent 变量在动画期间读取值正确
- [x] 4.4 验证回合按钮在每回合结束后恢复可用
