# fx-effect-catalog Specification

## Purpose
TBD - created by archiving change add-fx-library. Update Purpose after archive.
## Requirements
### Requirement: 6 个核心特效实现

系统 SHALL 实现以下 6 个核心特效作为免费开源包的基础，每个特效对应一个 `Fx*Effect` Spec 类 + 一个默认 `.tres` 配方：

| Spec 类 | 类型 | 对应原库函数 | 默认 .tres 路径 |
|---------|------|-------------|----------------|
| `FxShakeEffect` | Tween | (新) | `res://addons/fx/resources/tween/shake.tres` |
| `FxFloatTextEffect` | Tween | `VFX.spawn_damage_number` / `EffectManager.float_number_effect` | `res://addons/fx/resources/tween/float_text.tres` |
| `FxScreenShakeEffect` | Tween | `VFX.screen_shake` | `res://addons/fx/resources/tween/screen_shake.tres` |
| `FxBurnEffect` | Shader | `shaders/burning.gdshader` | `res://addons/fx/resources/shader/burn.tres` |
| `FxOutlineEffect` | Shader | `shaders/outline_glow.gdshader` | `res://addons/fx/resources/shader/outline.tres` |
| `FxBlinkEffect` | Shader | `shaders/blink.gdshader` | `res://addons/fx/resources/shader/blink.tres` |

#### Scenario: FxShakeEffect 实现

- **WHEN** 调用 `Fx.shake(node, intensity=10.0, duration=0.2)`
- **THEN** node 在 0.2 秒内随机抖动，幅度为 10.0 像素，抖动结束后 position 恢复原值

#### Scenario: FxFloatTextEffect 实现

- **WHEN** 调用 `Fx.float_text(node, "+5")`
- **THEN** node 的位置出现 "+5" 文字，向上飘动 50 像素，0.5 秒后淡出并 queue_free

#### Scenario: FxScreenShakeEffect 实现

- **WHEN** 调用 `Fx.screen_shake(intensity=10.0, duration=0.2)`
- **THEN** 当前视口的 Camera2D 在 0.2 秒内随机偏移 offset，幅度为 10.0 像素，结束后 offset 恢复

#### Scenario: FxBurnEffect 实现

- **WHEN** 调用 `Fx.burn(node, duration=2.0)`
- **THEN** node 挂载 burning.gdshader 的 ShaderMaterial，呈现燃烧效果，2.0 秒后 material 恢复

#### Scenario: FxOutlineEffect 实现

- **WHEN** 调用 `Fx.outline(node, color=Color.WHITE, width=2.0)`
- **THEN** node 挂载 outline_glow.gdshader 的 ShaderMaterial，呈现白色描边，width=2.0

#### Scenario: FxBlinkEffect 实现

- **WHEN** 调用 `Fx.blink(node, color=Color.WHITE, frequency=10.0)`
- **THEN** node 挂载 blink.gdshader 的 ShaderMaterial，呈现白色闪烁，频率 10 Hz

### Requirement: 12 个补充特效实现

系统 SHALL 实现以下 12 个补充特效（仍属免费开源包），每个特效对应一个 `Fx*Effect` Spec 类 + 一个默认 `.tres` 配方：

| Spec 类 | 类型 | 说明 |
|---------|------|------|
| `FxFlashEffect` | Tween | 闪白（受击通用），原 `VFX.flash_white` |
| `FxFreezeFrameEffect` | Engine | 时间冻结帧，原 `VFX.freeze_frame` |
| `FxDissolveEffect` | Shader | 溶解（死亡/消失），`shaders/dissolve.gdshader` |
| `FxPopEffect` | Tween | 弹跳缩放（UI 强调），原 `EffectManager.big_flow_effect` |
| `FxFadeEffect` | Tween | 淡入淡出，原 `EffectManager.fade_in_effect` |
| `FxTypewriterEffect` | Tween | 打字机，原 `EffectManager.typewriter_effect` |
| `FxNumberRollEffect` | Tween | 数字滚动，原 `EffectManager.label_num_rolling_effect` |
| `FxHurtEffect` | Shader | 受击闪红（敌人通用），`shaders/flash_white.gdshader` 或 `shaders/enemy.gdshader` |
| `FxHealEffect` | Shader | 治疗发光（绿色脉冲），可基于 `shaders/color_change.gdshader` |
| `FxPoisonEffect` | Shader | 中毒（绿色波纹），`shaders/poison.gdshader` |
| `FxFrozenEffect` | Shader | 冰冻（覆盖蓝色+晶体），`shaders/frozen.gdshader` |
| `FxPetrifyEffect` | Shader | 石化（灰化），`shaders/petrify.gdshader` |

#### Scenario: FxFlashEffect 实现

- **WHEN** 调用 `Fx.flash(node, color=Color.WHITE, duration=0.1)`
- **THEN** node.modulate 闪白 0.1 秒后恢复原 modulate

#### Scenario: FxFreezeFrameEffect 实现

- **WHEN** 调用 `Fx.freeze_frame(duration=0.1, time_scale=0.05)`
- **THEN** `Engine.time_scale` 设为 0.05，0.1 秒后恢复为 1.0

#### Scenario: FxDissolveEffect 实现

- **WHEN** 调用 `Fx.dissolve(node, duration=1.0)`
- **THEN** node 挂载 dissolve.gdshader，1.0 秒内逐渐溶解消失

#### Scenario: FxPopEffect 实现

- **WHEN** 调用 `Fx.pop(node, scale_size=1.5, duration=0.07)`
- **THEN** node.scale 放大到 1.5 倍后恢复 1.0，总时长 0.07*2.5 秒，不修改 pivot_offset（避免容器布局 BUG）

#### Scenario: FxFadeEffect 实现

- **WHEN** 调用 `Fx.fade_in(node, duration=0.5)`
- **THEN** node.modulate.a 从 0 渐变到 1，时长 0.5 秒

#### Scenario: FxTypewriterEffect 实现

- **WHEN** 调用 `Fx.typewriter(label_node, content="Hello", duration=1.0)`
- **THEN** label_node.text 在 1.0 秒内逐字显示 "Hello"

#### Scenario: FxNumberRollEffect 实现

- **WHEN** 调用 `Fx.number_roll(label_node, value=999, duration=0.5)`
- **THEN** label_node.text 在 0.5 秒内从当前值滚动到 999

#### Scenario: FxHurtEffect 实现

- **WHEN** 调用 `Fx.hurt(node, color=Color.RED, duration=0.1)`
- **THEN** node 挂载 flash_white 或 enemy shader，闪红 0.1 秒后恢复

#### Scenario: FxHealEffect 实现

- **WHEN** 调用 `Fx.heal(node, duration=0.5)`
- **THEN** node 挂载绿色脉冲 shader，0.5 秒后恢复

#### Scenario: FxPoisonEffect 实现

- **WHEN** 调用 `Fx.poison(node, duration=3.0)`
- **THEN** node 挂载 poison.gdshader，呈现绿色波纹，3.0 秒后恢复

#### Scenario: FxFrozenEffect 实现

- **WHEN** 调用 `Fx.frozen(node, duration=5.0)`
- **THEN** node 挂载 frozen.gdshader，呈现蓝色冰冻覆盖，5.0 秒后恢复

#### Scenario: FxPetrifyEffect 实现

- **WHEN** 调用 `Fx.petrify(node, duration=10.0)`
- **THEN** node 挂载 petrify.gdshader，呈现灰化石化效果，10.0 秒后恢复

### Requirement: 每个 Spec 类的参数 @export

每个 `Fx*Effect` Spec 类 SHALL 通过 `@export` 暴露所有可配置参数，参数默认值 SHALL 与原 `addons/vfx_library/` 对应函数的默认参数一致（若原库无对应函数，则采用合理默认值）。Spec 类 SHALL 标注 `@tool` 以支持编辑器内 Inspector 预览。

#### Scenario: FxShakeEffect 参数

- **WHEN** 在 Inspector 中展开 `FxShakeEffect` 资源
- **THEN** 可见以下 `@export` 参数：
  - `intensity: float = 10.0`
  - `duration: float = 0.2`
  - `axes: Vector2 = Vector2(1, 1)`（可只震 X 或 Y 轴）

#### Scenario: FxBurnEffect 参数

- **WHEN** 在 Inspector 中展开 `FxBurnEffect` 资源
- **THEN** 可见以下 `@export` 参数：
  - `shader: Shader = preload("res://addons/fx/shaders/burning.gdshader")`
  - `duration: float = 2.0`
  - `intensity: float = 1.0`（控制燃烧速度）
  - `color: Color = Color(1.0, 0.6, 0.2)`（火焰颜色）

### Requirement: 默认 .tres 配方文件

系统 SHALL 为每个特效提供默认 `.tres` 配方文件，位于 `addons/fx/resources/<type>/<name>.tres`，参数值等于 Spec 类的默认值。用户可通过 `load("res://addons/fx/resources/shader/burn.tres")` 直接使用，或在 Inspector 中作为 `FxProfile.effects` 数组元素添加。

#### Scenario: 加载默认 burn 配方

- **WHEN** 调用 `load("res://addons/fx/resources/shader/burn.tres")`
- **THEN** 返回 `FxBurnEffect` 资源实例，duration=2.0，intensity=1.0，color=Color(1.0, 0.6, 0.2)

#### Scenario: 在 Inspector 添加特效到 Profile

- **WHEN** 用户在 Inspector 中编辑 `FxProfile` 的 `effects` 数组，添加元素并选择类型为 `FxBurnEffect`
- **THEN** 默认参数与 `resources/shader/burn.tres` 一致（因为是同一个 Spec 类的默认值）

### Requirement: 方案 C 搬移约束

从 `addons/vfx_library/` 搬移资源到 `addons/fx/` 时 SHALL 遵循以下规则：
- `shaders/*.gdshader` 原样拷贝到 `addons/fx/shaders/`，内容不改
- `effects/*.tscn` 精简为纯模板后拷贝到 `addons/fx/effects/`，去除硬编码可配置参数，保留节点结构与 texture 引用
- `assets/effect/*.png` 原样拷贝到 `addons/fx/assets/effect/`
- 每个 `.tscn` / `.gdshader` 对应一个 `Fx*Effect` Spec 类与一个默认 `.tres` 配方

#### Scenario: shader 原样拷贝

- **WHEN** 比对 `addons/vfx_library/shaders/burning.gdshader` 与 `addons/fx/shaders/burning.gdshader`
- **THEN** 两文件内容完全一致（字节级相同）

#### Scenario: 粒子场景精简为模板

- **WHEN** 检查 `addons/fx/effects/blood_splash.tscn`
- **THEN** 节点结构与原 `addons/vfx_library/effects/blood_splash.tscn` 一致，但 `amount` / `initial_velocity_min` / `initial_velocity_max` / `color_ramp` 等参数恢复为默认值或留空，由 Spec 在 `_apply` 时注入

### Requirement: 命令式 API 覆盖所有特效

`Fx` autoload SHALL 为每个 `Fx*Effect` 提供对应的命令式方法（如 `Fx.shake(node, ...)` / `Fx.burn(node, ...)` / `Fx.float_text(node, ...)`），方法签名 SHALL 与 Spec 类的 `@export` 参数对应，默认值一致。命令式方法内部 SHALL 构造对应 Spec 实例并调用 `Fx.play`。

#### Scenario: Fx.burn 命令式 API

- **WHEN** 调用 `Fx.burn(node, duration=2.0)`
- **THEN** 内部构造 `FxBurnEffect`（duration=2.0，其他参数默认）放入临时 Profile，调用 `Fx.play(node, profile)`

#### Scenario: Fx.outline 命令式 API

- **WHEN** 调用 `Fx.outline(node, color=Color.RED, width=3.0)`
- **THEN** 内部构造 `FxOutlineEffect`（color=RED, width=3.0）放入临时 Profile，调用 `Fx.play(node, profile)`

### Requirement: demo/showcase.tscn 覆盖所有 18 个特效

`addons/fx/demo/showcase.tscn` SHALL 为所有 18 个免费核心特效提供独立的演示按钮，按 Tween / Shader / Particle 三区分类布局。每个按钮点击时调用对应的命令式 API 或加载对应 `.tres` 配方。

#### Scenario: Showcase 场景包含所有特效按钮

- **WHEN** 打开 `demo/showcase.tscn`
- **THEN** 界面上可见 18 个按钮：Shake / FloatText / ScreenShake / Flash / FreezeFrame / Pop / Fade / Typewriter / NumberRoll（Tween 区 9 个）+ Burn / Outline / Blink / Dissolve / Hurt / Heal / Poison / Frozen / Petrify（Shader 区 9 个），共 18 个按钮

#### Scenario: 点击每个按钮触发对应特效

- **WHEN** 依次点击 Showcase 场景中每个按钮
- **THEN** PreviewNode 节点呈现对应特效，无报错

