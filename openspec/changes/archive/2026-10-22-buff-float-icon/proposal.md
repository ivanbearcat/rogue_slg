## Why

回合结算链中每个 buff/debuff 的加减分都通过同一个 `float_number` 场景弹出纯数字（"+N"/"-N"），样式与攻击得分飘字完全一致。当 buff 数量多、多段触发时，一串同色同形的数字无法分辨每段属于哪个效果，玩家无法核对各 buff 的实际贡献。

## What Changes

- `float_number` 场景支持可选的图标前缀：新增 `Icon` 兄弟节点（TextureRect，z_index 与 Label 对齐，与数字同高，默认隐藏），`icon_texture` 属性 setter 控制显示并右移 Label 固定偏移。
- `EffectManager.float_number_effect` **签名不变**，新增内部状态：构造飘字时读取"当前正在处理的 buff"上下文，自动从 `buff_meta` 取 `buff_icon`（回退 `debuff_icon`）加载为图标；无上下文时与现状完全一致（纯数字）。
- 上下文注入于 6 个 `await buff.process_buff()` 调用点（`buff_system.do_buff` 的 ONCE/STAGE/ELITE/ALWAYS 四条管线、`game_manager._trigger_drop_bonus`、`skill_system._apply_drop_bonus`），在调用前后 set/clear，与既有 `_current_timing` 模式同款。
- 43 处 buff/debuff 脚本内的 `float_number_effect` 调用零改动；攻击得分、BOSS/精英击杀、技能得分、level_up 等非 buff 窗口的飘字不受影响（保持纯数字）。
- 霸主系 buff 的 `buff_icon` 目前为占位符 `res://icon.svg`，本次照用该占位图，数据侧补图另行处理。

## Capabilities

### New Capabilities

- `buff-float-icon`: buff/debuff 效果引发的得分飘字在数字前显示来源效果的图标；非 buff 来源的飘字（攻击得分、击杀播报等）保持无图标。图标来源与回退顺序（buff_icon → debuff_icon）、尺寸（与数字同高）与注入边界（process_buff 执行窗口）在此定义。

### Modified Capabilities

## Impact

- `scripts/ui/float_number.gd`、`scenes/float_number.tscn`：Icon 节点与 `icon_texture` 属性、Label 偏移逻辑。
- `scripts/autoload/effect_manager.gd`：`float_context_buff` 状态、图标解析（`buff_icon` → `debuff_icon` 回退）。
- `scripts/autoload/buff_system.gd`（4 处）、`scripts/game_manager.gd`（1 处）、`scripts/skill_system.gd`（1 处）：上下文 set/clear。
- 测试面不受影响：`mock_effect_manager.gd`、`buff_test_helper.gd` 的 2 参 mock 签名不变；headless 集成 runner 本就不调用 `process_buff`。
- `.bak` 历史文件中的同类调用不参与编译，无需处理。
