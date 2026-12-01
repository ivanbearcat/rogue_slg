## Why

"ESC 关闭设置面板"的能力目前寄宿在 `pause_ui.gd`（战局场景专属），初始场景 `splash.tscn` 实例化了 `setting_ui.tscn` 却没有 pause_ui，导致开始画面打开设置后按 ESC 无响应，只能点右上角 X。行为不一致且易被当成 bug。

## What Changes

- `scripts/setting_ui.gd` 增加 `_unhandled_input`：面板可见时按自定义 action `"esc"` → 通过 `EventBus.event_emit('setting_ui', ['hide'])` 关闭，并 `set_input_as_handled()`；不可见时放行事件，不影响 main 场景的暂停切换。
- 右上角 X 按钮的关闭路径统一走 `EventBus 'setting_ui' ['hide']` 事件（原为直接 `hide()`），与 ESC、pause_ui 关闭路径收敛到同一事件出口。
- splash 场景由此自动获得 ESC 关闭能力，不改任何 `.tscn`。
- 新增一个 headless 守护测试（沿用 `test/check_*.gd` 惯例），覆盖 splash 场景 ESC 关闭与 X 按钮事件路径。

## Capabilities

### New Capabilities
- `setting-ui`: 设置面板的打开/关闭行为——打开入口（splash 设置按钮、pause_ui 设置按钮）、关闭路径（X 按钮、ESC 快捷键、pause_ui 事件）统一经 EventBus `setting_ui` 事件，行为在所有实例化该面板的场景一致。

### Modified Capabilities

（无——现有 spec 清单中没有覆盖设置面板行为的 capability。）

## Impact

- 代码：仅 `scripts/setting_ui.gd`（新增一个 `_unhandled_input` 方法、改写 X 按钮 handler）。
- 不修改：`scenes/pause_ui.gd`、任何 `.tscn`、InputMap。
- main 场景行为不变：未暂停时 setting_ui 实例为 `WHEN_PAUSED` 收不到输入，仍由 `PROCESS_MODE_ALWAYS` 的 pause_ui 负责关闭；暂停态下 setting_ui（此时可处理）先收到并吃掉 ESC 自关——两个状态的最终行为均与现状一致（仅触发路径可能不同）。
- 测试：新增守护测试；现有测试不受影响（无其他脚本监听 ESC 关闭路径）。
