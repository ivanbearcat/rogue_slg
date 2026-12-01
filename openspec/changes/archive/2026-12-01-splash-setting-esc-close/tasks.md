## 1. 面板 ESC 自关（方案 A 核心）

- [x] 1.1 在 `scripts/setting_ui.gd` 新增 `_unhandled_input(event)`：仅当面板可见且 `event.is_action_pressed("esc")` 时，经 `EventBus.event_emit('setting_ui', ['hide'])` 关闭并 `get_viewport().set_input_as_handled()`；面板不可见时直接放行（不标记 handled）。验证：运行游戏，初始场景点"设置"打开面板后按 ESC 能关闭；战局中面板隐藏时按 ESC 仍能进入暂停。

## 2. X 按钮统一事件出口

- [x] 2.1 将 `scripts/setting_ui.gd` 的 `_on_texture_button_pressed` 由直接 `hide()` 改为 `EventBus.event_emit('setting_ui', ['hide'])`（面板自身订阅该事件，回调执行隐藏，行为等价）。验证：初始场景打开设置后点右上角 X，面板关闭且运行日志无报错。

## 3. 守护测试与回归

- [x] 3.1 新增 `test/check_setting_esc_close.gd`（extends SceneTree，headless，沿用 `test/check_*.gd` 惯例）：实例化 `res://scenes/splash.tscn`，模拟"设置"打开面板，注入物理 ESC 码 `InputEventKey` 断言面板由可见变隐藏，并监听 EventBus 断言 `setting_ui` 的 `hide` 事件发出；再断言面板不可见时注入 ESC 无任何状态变化。验证：Godot 4.7 headless 运行该脚本输出 `RESULT: PASS`。
- [x] 3.2 同一脚本补 main 场景共存回归：实例化 `res://scenes/main.tscn`，未暂停且面板可见按 ESC → 面板关闭且 `get_tree().paused` 保持 false；已暂停（树 paused、面板可见）按 ESC → 面板关闭且保持 paused。验证：headless 运行输出 `RESULT: PASS`，两个场景断言全绿。
- [x] 3.3 手动冒烟：完整跑一遍初始场景（打开设置 → ESC 关 → 再打开 → X 关）与战局（暂停面板 → 设置 → ESC 关 → 暂停菜单仍在）。验证：无脚本报错，行为与 specs/setting-ui/spec.md 各 scenario 一致。（按用户"测试通过"确认归档时勾选）
