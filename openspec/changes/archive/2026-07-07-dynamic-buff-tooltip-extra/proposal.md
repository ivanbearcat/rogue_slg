## Why

`color_brand` buff 已在 `color_brand_buff.gd` 的 `_update_tooltip()` 中实现了"tooltip 追加当前烙印颜色(文字使用对应颜色)"的逻辑,但该功能实际不工作:鼠标悬停时 `rich_tooltip._on_mouse_entered()` 会走 `dynamic-buff-tooltip` spec 规定的动态重生成路径,只调用 `TooltipFormatter.format_buff(meta)` 而**不传 extra_text**,导致 color_brand 通过 `set_rich_tooltip()` 注入的"当前烙印:绿"行被覆盖丢弃。

根因是 `dynamic-buff-tooltip` 的动态生成契约只携带静态 `buff_meta`,无法获取 buff 实例上的动态状态(如 `branded_color`)。需要为 hover 重生成路径打通"从 buff 实例获取动态 extra"的通道,使已着色的烙印颜色行能真正显示。

## What Changes

- 在 `Buff` 基类新增虚方法 `_get_tooltip_extra() -> String`,默认返回空字符串,供子类覆写以提供动态追加文本。
- `game_manager._set_buff()` 在 `set_meta("buff_meta", ...)` 之外,额外将 buff 实例引用存入 `buff_texture` 节点的 meta(键名 `buff_instance`),供 hover 时回查。
- `rich_tooltip._on_mouse_entered()` 的动态重生成分支在调用 `format_buff(meta)` 前,先通过 `buff_instance` meta 调用其 `_get_tooltip_extra()`,将返回值作为 `extra_text` 传入,使动态 extra 与 family count 实时性并存。
- `color_brand_buff` 覆写 `_get_tooltip_extra()`,返回带 BBCode 着色的"当前烙印:{颜色}"行(沿用现有 `COLOR_CN` / `COLOR_CODE` 映射:绿#4CAF50 / 红#F44336 / 蓝#2196F3 / 黄#FFD700,无烙印时显示灰色"当前烙印:无")。
- 保留 color_brand 现有在 `process_buff()` / `clear_buff()` 中调用 `_update_tooltip()` 的触发点(烙印变化瞬间即准备好),但 `_update_tooltip()` 的实现调整为通过 `_get_tooltip_extra()` 生成 extra,不再单独 `set_rich_tooltip` 注入(因 hover 时会重生成)。

## Capabilities

### New Capabilities
<!-- 无新增 capability,均为对现有 capability 的修改 -->

### Modified Capabilities
- `dynamic-buff-tooltip`: 扩展"hover 动态生成"要求 —— 重生成时除 `buff_meta` 外,SHALL 从 buff 实例调用 `_get_tooltip_extra()` 获取动态追加文本并传给 `format_buff()`;新增"buff 实例引用存储于节点 meta"要求
- `color-brand`: 新增要求 —— tooltip SHALL 动态显示当前烙印颜色(文字使用对应颜色),无烙印时显示灰色"无";触发点为 `process_buff()` / `clear_buff()` 中烙印状态变化时

## Impact

- **`scripts/buff/buff.gd`**: 新增 `_get_tooltip_extra()` 虚方法(默认返回 ""),基类改动需确认不影响其余 51 个 buff 子类(它们不覆写,行为不变)
- **`scripts/rich_tooltip.gd`**: `_on_mouse_entered()` 动态分支增加 `_get_tooltip_extra()` 调用与 `extra_text` 透传
- **`scripts/game_manager.gd`**: `_set_buff()`(第 745 行附近)增加 `buff_texture.set_meta("buff_instance", buff)`;`debuff` 路径(第 755 行)对称处理(存 debuff 实例,供 debuff 动态 extra 用,本次不实现 debuff 覆写但预留通道)
- **`scripts/buff/color_brand_buff.gd`**: 覆写 `_get_tooltip_extra()`,`_update_tooltip()` 改为基于 `_get_tooltip_extra()` 生成(或直接移除冗余的 `set_rich_tooltip` 调用,因 hover 会重生成)
- **`test/scripts/buff/test_resonance_buffs.gd`** 等:确认现有 color_brand 测试覆盖 tooltip 行为,必要时补充 hover 时 extra 生成的测试
- 不涉及 `TooltipFormatter` 签名变更(`format_buff(meta, extra_text)` 已存在),不涉及 `bbcode-tooltip` / `tooltip-color-rules` 等其它 tooltip spec
