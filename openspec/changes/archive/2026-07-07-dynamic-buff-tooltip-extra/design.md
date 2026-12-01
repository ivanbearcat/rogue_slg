## Context

`color_brand` buff 在 `color_brand_buff.gd` 中已实现 `_update_tooltip()`,通过 `set_rich_tooltip(format_buff(buff_meta, extra))` 注入带 BBCode 着色的"当前烙印:{颜色}"行。但 `rich_tooltip._on_mouse_entered()` 在检测到节点持有 `buff_meta` meta 时,走 `dynamic-buff-tooltip` spec 规定的**动态重生成**分支(为使 family count / overlord 进度实时),调用 `format_buff(meta)` **不传 extra_text**,导致 color_brand 注入的烙印颜色行被覆盖丢弃,功能实际不工作。

现状调用链:

```
game_manager._set_buff():
  ① buff.set_buff() → color_brand._update_tooltip()
       └─ set_rich_tooltip(format_buff(meta, extra))  ← extra 存入 _rich_tooltip_text
  ② buff_texture.set_meta("buff_meta", buff.buff_meta)  ← 节点拿到静态 meta

hover:
  rich_tooltip._on_mouse_entered():
    if has_meta("buff_meta"):
      format_buff(meta)  ← 不传 extra,_rich_tooltip_text 被忽略 → 烙印颜色丢失
```

`format_buff(meta, extra_text)` 的 extra 通道已存在(`buff-tooltip-rendering` spec 第 122–124 行规定,供特殊 buff 追加动态文本),但 hover 重生成路径没用上它。全项目 52 个 buff 中仅 color_brand 传了 extra,故为孤例被共性机制误伤。

## Goals / Non-Goals

**Goals:**
- 打通 hover 动态重生成路径的 extra 通道,使 buff 实例能在 hover 时提供动态追加文本
- 让 color_brand 的"tooltip 显示当前烙印颜色(着色)"真正生效
- 保留 family count / overlord 进度的实时性(不回退到纯缓存 tooltip)
- 以通用虚方法形式提供能力,后续其它 buff 可零成本复用

**Non-Goals:**
- 不改 `TooltipFormatter.format_buff()` 签名(extra_text 参数已存在)
- 不实现 debuff 侧的动态 extra(debuff 的 `format_debuff()` 无 extra 参数,本次仅预留 buff 实例 meta 通道,不实现 debuff 覆写)
- 不改 color_brand 的加成逻辑(`branded_color` 维护、25% 加成、平票规则均不变)
- 不调整烙印颜色映射(沿用 `COLOR_CODE`:绿#4CAF50 / 红#F44336 / 蓝#2196F3 / 黄#FFD700)

## Decisions

### 决策 1:基类虚方法 `_get_tooltip_extra()` 而非把状态写回 `buff_meta` 字典

**选择**:在 `Buff` 基类新增 `func _get_tooltip_extra() -> String:` 默认返回 `""`,子类覆写以提供动态 extra。

**理由**:`branded_color` 是 buff 实例的运行时状态,写回 `buff_meta` dict 会污染原始配置数据(该 dict 来源于 JSON 配置,被多处读取),且需在每次 `branded_color` 变化时同步维护 dict,引入额外一致性负担。虚方法让 buff 自治:状态归 buff 实例管理,tooltip 渲染时按需拉取。

**备选(否决)**:把 `branded_color` 直接写进 `buff_meta["current_brand"]`,让 `format_buff` 识别 —— 否决因污染通用格式化器,使 `format_buff` 需感知 color_brand 专有字段。

### 决策 2:节点 `set_meta("buff_instance", buff)` 存实例引用

**选择**:`game_manager._set_buff()` 在现有 `set_meta("buff_meta", ...)` 之外,额外 `buff_texture.set_meta("buff_instance", buff)`。hover 时 `rich_tooltip` 通过 `get_meta("buff_instance")` 拿到实例,调用其 `_get_tooltip_extra()`。

**理由**:与现有 `set_meta("buff_meta", ...)` 模式一致,最小改动;hover 时无需新建回查表或信号连接。

**备选(否决)**:
- 在 `rich_tooltip` 上挂信号/回调 → 改动面更大,且 buff_texture 由 `SceneManager.create_scene` 动态创建,挂信号繁琐
- 维护 `buff_id → buff 实例` 全局表 → 引入新全局状态,生命周期难管

### 决策 3:不翻转 `set_rich_tooltip` 优先级

**选择**:保留 `_on_mouse_entered()` 的 `if has_meta("buff_meta")` 优先走动态重生成。

**理由**:翻转优先级(让 `_rich_tooltip_text` 非空时直接用缓存)会破坏 family count / overlord 进度的实时性 —— 那些进度会变成 `set_buff()` 时的快照,与 `dynamic-buff-tooltip` spec 冲突。决策 2 已让动态重生成能拿到 extra,无需翻转。

### 决策 4:`_get_tooltip_extra()` 实时读 `branded_color`,触发点不变

**选择**:color_brand 覆写 `_get_tooltip_extra()` 实时读取当前 `branded_color` 生成着色行。`process_buff()` / `clear_buff()` 中更新 `branded_color` 的现有触发点保持不变(烙印变化瞬间 `branded_color` 即更新,hover 时 `_get_tooltip_extra()` 读到的就是最新值)。

**理由**:hover 重生成是事件驱动的,读的是当前实例状态,因此"准备好"= `branded_color` 已更新即可,无需预生成 tooltip 文本。保留 color_brand 现有 `_update_tooltip()` 调用以同步 `_rich_tooltip_text` fallback(若 `buff_meta` meta 丢失时仍可用),但主显示路径依赖 hover 重生成。

## Risks / Trade-offs

- **[buff 实例引用生命周期]** 节点 meta 持有 `Buff` 实例(`Node2D`)引用,若 buff 被 `free()` 但节点未清 meta → 悬空引用。→ **Mitigation**:hover 时 `is_instance_valid(instance)` 检查,无效则跳过 extra(退化为 `format_buff(meta)` 现状行为);`clear_buff` / buff 移除路径同步 `remove_meta("buff_instance")`(实现时确认清理点)
- **[基类虚方法影响 51 个子类]** 新增虚方法默认返回 `""`,子类不覆写则无 extra,等价现状。→ **Mitigation**:已确认其余 51 个 buff 均未覆写(当前 `set_rich_tooltip(format_buff(meta))` 不带 extra),行为不变;无需批量改动
- **[debuff 路径不对称]** debuff 实例也 `set_meta("buff_instance", ...)`,但 `format_debuff()` 无 extra 参数,debuff hover 不调用 extra。→ **Mitigation**:本次为预留通道,无副作用;debuff 侧 `_get_tooltip_extra()` 默认返回 `""` 不被调用。后续若 debuff 需动态 extra,需扩 `format_debuff` 签名(非本次范围)
- **[color_brand 既有 `_update_tooltip` 语义]** 改造后 `_rich_tooltip_text` 在 hover 时被重生成覆盖,`_update_tooltip` 的 `set_rich_tooltip` 调用看似冗余。→ **Mitigation**:保留作为 fallback(防御 `buff_meta` meta 丢失场景),不增加复杂度;亦可选择移除,但保留更稳健

## Migration Plan

无数据迁移,纯代码改动。回滚策略:还原 4 个文件(`buff.gd` / `rich_tooltip.gd` / `game_manager.gd` / `color_brand_buff.gd`)即可,无残留状态。

## Open Questions

无。方向(虚方法机制)、触发点(烙印变化瞬间通过 `process_buff`/`clear_buff` 准备好 `branded_color`)、色值(沿用 `COLOR_CODE`)均已确认。
