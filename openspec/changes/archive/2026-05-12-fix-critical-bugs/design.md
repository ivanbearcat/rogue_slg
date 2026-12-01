## Context

Godot 4.x roguelike SLG项目，核心游戏状态在 `scripts/autoload/current.gd`（Current autoload），主逻辑在 `scripts/game_manager.gd`。当前问题：

1. `move_state_hero` getter 第53行 `return hero` 应为 `return _hero`——简单typo
2. 所有 score/percent 变量用 Label.text 做数据存储，getter 从文本解析——动画期间读到中间值
3. `turn_button.disabled = true` 后恢复逻辑被注释掉（第805行 `#turn_button.disabled = false`）——软锁

## Goals / Non-Goals

**Goals:**
- 修复3个关键bug，使游戏可正常游玩
- 数据与视图分离，消除动画期间读到错误值的风险
- 确保回合按钮不会永久禁用

**Non-Goals:**
- 不重构整个 Current autoload 的架构（只修复涉及的变量）
- 不修改 score/percent 以外的其他变量（如 `total_coins` 也用 Label 存储，但当前未出问题，不在本次修复范围）
- 不修改游戏平衡性
- 不添加新手引导

## Decisions

### 1. score/percent 变量：添加内部存储变量

**Decision**: 为每个 score/percent 变量添加 `_` 前缀的内部变量存储实际值，setter 同时更新内部变量和 Label，getter 从内部变量读取。

**Rationale**: 最小改动方案。保持外部接口不变（`Current.one_score = 10` 仍然有效），但数据不再依赖 Label 文本。Label 动画期间内部值始终正确。

**Pattern**:
```gdscript
# Before:
var one_score: int:
    set(v):
        game_manager.one_score.text = str(v)
        EffectManager.big_flow_effect(game_manager.one_score)
    get:
        return int(game_manager.one_score.text)

# After:
var _one_score: int = 0
var one_score: int:
    set(v):
        _one_score = v
        game_manager.one_score.text = str(v)
        EffectManager.big_flow_effect(game_manager.one_score)
    get:
        return _one_score
```

**Alternative considered**: 完全移除 setter/getter，用独立变量 + 手动更新 Label——rejected 因为改动量太大，所有调用点都要改。

### 2. percent 变量：内部存整数，显示时加 `%`

**Decision**: `_none_percent` 等内部变量存纯整数值（如 50），getter 返回整数，setter 设置时更新 Label 为 `str(v) + "%"`。

**Rationale**: 消除 `int("50%")` 的不可靠解析。内部值始终是正确的整数。

### 3. turn_button 安全恢复：deferred call + 兜底恢复

**Decision**: 在 `_on_turn_button_pressed` 末尾用 `call_deferred("set", "turn_button.disabled", false)` 确保恢复。同时在 `_pre_hero_turn_begin` 中也恢复按钮作为兜底。

**Rationale**: `call_deferred` 确保即使 await 链中出现异常，按钮也会在下一帧恢复。`_pre_hero_turn_begin` 中的兜底确保即使整个流程中断，下回合开始时按钮也能恢复。

**Alternative considered**: 用 try-catch 模式包裹整个函数——GDScript 没有 try-catch，不适用。

## Risks / Trade-offs

- **[Risk] score/percent 重构可能遗漏调用点** → Mitigation: 外部接口完全不变（`Current.one_score` 仍然可读写），只是内部实现改变。grep 确认所有 `.text` 直接访问点。
- **[Risk] `_score` 初始值为0，但游戏启动时从 `_randomize_base_scores()` 设置** → Mitigation: 初始值0是正确的，因为 `_ready` 中会立即设置。
- **[Risk] `call_deferred` 可能在暂停状态下不执行** → Mitigation: `_pre_hero_turn_begin` 中的兜底恢复不依赖 `call_deferred`。
