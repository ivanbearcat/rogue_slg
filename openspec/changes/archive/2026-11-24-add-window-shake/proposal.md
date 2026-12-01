## Why

游戏目前没有任何画面级抖动反馈：攻击史莱姆等关键战斗时刻只有局部 UI 动效（HP 条 ±2px 抖动、得分标签摆动），冲击力不足；音效层早已存在名为 `dice_shake` 的"抖动音"，画面却完全静止，音画脱节。两个外部特效库（`addons/vfx_library`、`addons/fx`）各自实现了 `screen_shake`，但游戏侧无人调用。按"特效统一收口 EffectManager（唯一特效库）"的项目原则，本变更把抖动手法移植进游戏自有入口，不新增对任何外部库的运行时引用，并接线到全部关键时刻（后经编辑器试听定稿收敛为击杀与得分爆档两处）。

## What Changes

- 新增公用窗口抖动入口 `EffectManager.window_shake()`（一次性）与 `EffectManager.window_shake_sustained()/stop()`（驻留型），强度收敛为轻/中/重三档，全游戏复用；机制为 tween `main.tscn` 既有活跃 Camera2D 的 `offset`，战场与计分板整体抖动，独立 CanvasLayer 弹窗（商店/升级/提示）天然保持稳定
- 击杀抖动挂接 die 动画**高潮帧**（与 `impact-frame-sfx` 规约中 `slime_die` 音效同帧事件对齐）：普通史莱姆中档、精英/BOSS 重档
- 得分爆档**驻留抖动**：单次攻击预览得分使计分板进入 1000+ 燃烧区段时起持续轻抖，**点击攻击同帧即停**（预览收起或离开爆档同样即停并复位）
- 其余时刻明确**不接线**（编辑器试听后定稿移除，观感验证为多余）：被扣血、掷骰波、精英/BOSS 落位、升级、过关、灼烧之地扣血、BOSS 出现、游戏结束、绝境免死；血瓶获得/使用、商店购买、技能替换维持不抖
- 特效插件零改动：`vfx_library` 与游戏的既有运行时耦合线（`EnvVFX` 升级萤火虫演出）保持现状不受影响，本变更不新增任何对 `VFX`/`Fx` 的运行时引用（`fx-addon-isolation` 约束继续成立）

## Capabilities

### New Capabilities

- `window-shake`: 公用画面抖动能力——EffectManager 提供三档强度的一次性与驻留型入口，通过 Camera2D offset 驱动战局画面整体抖动且保证弹窗层稳定与抖后零漂移；覆盖击杀高潮帧档位约定与得分爆档驻留抖动起止语义，其余时刻明确不抖。

### Modified Capabilities

（无——`impact-frame-sfx` 的音效行为不变，击杀抖动仅新增同帧视觉触发，属新能力；`post-attack-score-balloon` 的演出时序与计分板静默行为不受影响。）

## Impact

- `scripts/autoload/effect_manager.gd`：新增 `window_shake()` 一次性入口 + `window_shake_sustained()/stop()` 驻留入口（含 zoom=4 屏幕像素校准、重启覆盖并发策略与基准复位防漂移）
- `scripts/skill_system.gd`：击杀抖动挂接死亡动画高潮帧等待逻辑旁（既有 ~0.6s 高潮帧约定）；得分爆档驻留抖动的起（`_apply_score_visual` 进 zone3）止（`skill_attack` 入口 / `_reset_dice_panel` / 预览离开爆档）
- 场景零改动：`main.tscn` 既有 Camera2D（zoom=4）直接使用，不改场景结构
- 测试：headless 回归下相机 offset 复位断言、驻留起止断言、并发触发不漂移断言、九类移除时刻零抖动断言
