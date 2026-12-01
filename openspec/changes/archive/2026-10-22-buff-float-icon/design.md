## Context

得分飘字链路（详见 proposal.md）：约 43 处 buff/debuff 脚本各自调用 `EffectManager.float_number_effect(value, color)` 后挂到 `Current.hero` 下，通过 `scenes/float_number.tscn`（`Node2D` + `Label`，像素字体 36px、节点缩放 0.25、水平居中、z_index 195）弹出纯数字。

关键约束：

- 所有 buff 的 `process_buff()` 只有 6 个调用点：`buff_system.gd do_buff()` 内 ONCE/STAGE/ELITE/ALWAYS 四条管线（67/78/85/92 行），以及 `game_manager.gd _trigger_drop_bonus()`（1448 行）、`skill_system.gd _apply_drop_bonus()`（240 行，后两处承载 `drop_bonus_trigger` 标签类，`do_buff` 会跳过它们）。
- `buff_system.gd` 已有同款"执行期上下文"先例：`_current_timing` 在 `do_buff` 开始/结束时 set/clear。
- 每条 buff/debuff 数据行（`config/buff.json` / `debuff.json`）都带 `buff_icon` 或 `debuff_icon` 路径，并随 `buff_meta` 达到 buff 实例。
- 测试侧 `mock_effect_manager.gd` 与 `buff_test_helper.gd` 以两参签名 mock `float_number_effect`；headless 集成 runner 不调用 `process_buff`。
- 8 个霸主 buff 的图标为占位符 `res://icon.svg`。

## Goals / Non-Goals

**Goals:**

- buff/debuff 执行窗口内弹出的飘字自动带来源图标，43 处调用点与全部 buff 脚本零改动。
- 非 buff 窗口的飘字（攻击得分、BOSS/精英击杀播报、技能得分、level_up）行为完全不变。
- 测试 mock 不需要改动。

**Non-Goals:**

- 不修改 `config/` 数据（霸主 `icon.svg` 占位照用，补图另行处理）。
- 不做多个飘字的水平散布或时序堆叠优化（现有 ±10 随机速度保持）。
- 不引入新字体/BBCode 渲染体系，不动 FX 插件（`addons/fx`）的 `Fx.float_text`。
- 不重构 `.bak` 文件（非编译对象）。

## Decisions

### D1. 归属机制：执行窗口上下文注入（而非逐调用点传参）

选项对比：

| 方案 | 改动面 | 结论 |
|---|---|---|
| 逐处显式传参与基类 helper（D 方案/E 方案） | 43 个 buff 脚本 + mock 补参 | 弃用：diff 噪音大，新 buff 有遗漏风险 |
| 上下文注入（采用） | 3 文件 6 处 set/clear | 采用：一次性根治，覆盖未来新 buff |

实现：6 个调用点统一为

```gdscript
EffectManager.float_context_buff = buff
var before := Current.total_score      # （仅 do_buff 管线中已有的语句，位置不变）
await buff.process_buff()
EffectManager.float_context_buff = null
```

`EffectManager` 新增 `var float_context_buff: Node = null`（鸭子类型，只读其 `buff_meta`）。归属语义正确性依据：`await buff.process_buff()` 会等到 buff 协程整体完成（含内部 `await Tools.time_sleep`）才继续，窗口内的延迟弹出全部落在窗口内；窗口由同步代码界定，无并发争抢。若 `process_buff` 无 await 则 set/clear 同帧相邻执行，同步构造的飘字已在其间捕获，无泄漏风险。

替代考虑：把上下文做成"解析好的图标路径"由 6 个调用点各自调用 helper 解析（`buff_icon` → `debuff_icon` 回退）。弃用：6 处重复回退逻辑；改为 EffectManager 侧一次性实现。

### D2. 图标解析与加载：EffectManager 构造瞬间完成

```
float_number_effect(value, color, gravity, velocity)   # 签名不变
  ├─ 现有 guard / 常量传递全部不变
  ├─ 若 float_context_buff 有效：
  │    meta = buff.buff_meta
  │    icon_path = meta.get("buff_icon", meta.get("debuff_icon", ""))
  │    icon_path 有效 → inst.icon_texture = load(icon_path)
  └─ 返回实例（调用方照旧 add_child）
```

- 构造瞬间捕获：即使 buff 内部延迟后 pop，资源已同步注入。
- `load()` 每次调用有引擎资源缓存兜底，不做额外预载；若后续实测出现热点再议缓存。
- `float_context_buff` 类型用 `Node` 而非 `Buff` 类：避免 autoload 依赖游戏脚本类的类型链，且 mock 环境不受影响。

### D3. 场景呈现：Icon 兄弟节点而非 RichTextLabel `[img]`

- `float_number.tscn` 增加名为 `Icon` 的 TextureRect（或 Sprite2D）：
  - `z_index = 195`（与 Label 一致）；
  - 高度按 Label 字号折算：本地 36px（节点缩放 0.25 屏上约 9px，与数字同高），宽度取图标原始比例或正方形，具体常量落在场景/脚本，便于调参；
  - 默认 `visible = false`。
- `float_number.gd` 增加 `icon_texture: Texture2D` 属性：
  - setter 中 `Icon.texture = v`、`Icon.visible = v != null`；
  - 有图标时把 Label 右移固定偏移（位移量 = 半个图标宽 + 间隙，常量），无图标时偏移为零，布局与现状一致；
  - 依赖 Label 水平居中对齐锚点（局部 rect 中心恒定），固定偏移即可对齐，无需动态测宽。
- 弃用 `[img]` RichTextLabel 方案：LabelSettings 阴影/字体配置需迁移重配，`slime_small.gd` 的 `get_node("Label")` 会失效，像素字体在 BBCode 下的渲染需额外调参。

### D4. 边界外提示：不做特殊化

`res://icon.svg` 占位、攻击分/击杀播报等无图标行为均由"上下文窗口"语义自然推导，不写特判。

## Risks / Trade-offs

- [注入的隐式性：新人可能不知道飘字图标来自窗口上下文] → 在 `EffectManager.float_context_buff` 与 `buff_system.do_buff` 处写注释互相指路；与 `_current_timing` 同款惯例可依赖项目记忆。
- [`process_buff` 若崩溃/极早 return，clear 语句不执行导致上下文残留] → GDScript await 无 finally；残留只在该信号触发链的极短窗口内生效，下一次 set 覆盖。接受该权衡（`_current_timing` 同样如此）。
- [`load` 静态路径失效（如图标缺资源）] → `load` 返回 null 时 setter 自然隐藏 Icon、退化为纯数字，不阻断。
- [图标与数字视觉重叠/字号不协调] → 偏移量与图标高度以常量形式落在场景/脚本，实机调参成本极低。
- [未来出现"非 buff 来源但在窗口内"的飘字会被误归属] → 当前无此形态（结算点全部分布在窗口之间）；若新增，调用点显式传空图标即可，机制上可覆盖。

## Migration Plan

单次落地，无需数据迁移：实现侧按 tasks.md 顺序（场景 → EffectManager → 三处注入调用点）完成后即为最终形态；回退即整组改动还原。霸主真实图标属数据侧独立工作。
