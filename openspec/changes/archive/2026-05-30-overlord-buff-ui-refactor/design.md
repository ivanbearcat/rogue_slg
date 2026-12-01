## Context

当前领主BUFF系统在激活时（同族≥4）会创建新的TextureRect图标并添加到overlord_container。这导致：
1. 领主信息与同族BUFF图标分离，用户无法直观看到哪些BUFF被增强
2. tooltip中的领主进度（如"3/4"）在创建时写死，购买新BUFF后不会更新
3. overlord_row占用UI空间但信息密度低

现有代码结构：
- 6个overlord_xxx_buff.gd在set_buff()中创建TextureRect加到overlord_container
- Buff对象持有buff_texture引用（单向），TextureRect不知道自己的buff_meta
- rich_tooltip.gd在set_rich_tooltip()时缓存BBCode文本，悬停时直接使用缓存
- tooltip_formatter.format_buff()中动态查询BuffSystem.get_family_count()，但只在创建时调用一次
- buff_texture.tscn是纯TextureRect，无边框子节点

## Goals / Non-Goals

**Goals:**
- 删除overlord_row/overlord_container，领主信息通过tooltip显示
- 同族BUFF≥4时，所有同族BUFF图标显示家族颜色脉冲边框
- 购买新BUFF后，已有同族BUFF的tooltip和边框状态自动同步更新
- 领主BUFF的逻辑（×1.5乘法）保持不变

**Non-Goals:**
- 不修改领主BUFF的战斗逻辑（_apply_overlord_multiplier等）
- 不修改buff.json配置
- 不修改BuffSystem的注册/查询API
- 不修改debuff系统

## Decisions

### Decision 1: buff_texture与buff_meta的关联方式

**选择**: 在TextureRect上通过Godot的`set_meta("buff_meta", buff_meta)`存储引用

**替代方案**:
- A) 修改rich_tooltip.gd增加buff_meta变量 → 需要修改所有使用buff_texture的地方
- B) 用Metadata节点 → 过于复杂

**理由**: `set_meta()`是Godot内置的元数据机制，不需要修改buff_texture.tscn或rich_tooltip.gd的脚本，侵入性最小。通过`get_meta("buff_meta")`即可在任意时刻获取buff_meta。

### Decision 2: 脉冲边框的实现方式

**选择**: 在buff_texture.tscn中添加一个PanelContainer作为父容器，使用StyleBoxFlat设置border_color，通过Tween驱动颜色alpha脉冲

**替代方案**:
- A) ShaderMaterial → 效果好但复杂度高，且与TextureRect的texture渲染可能有冲突
- B) 单独的ReferenceRect子节点 → 不能设置颜色和宽度
- C) 修改TextureRect自身的modulate → 会影响图标内容，不只是边框

**理由**: PanelContainer + StyleBoxFlat是Godot标准的边框方案，支持border_color/border_width，配合Tween做alpha脉冲即可。不需要shader，性能好。

**实现细节**:
- buff_texture.tscn结构改为：PanelContainer > TextureRect
- PanelContainer默认无边框（border_width=0）
- 同族≥4时设置border_width和border_color（家族颜色），启动alpha脉冲Tween
- 同族<4时恢复无边框，停止Tween

### Decision 3: tooltip动态刷新策略

**选择**: 修改rich_tooltip.gd，在_on_mouse_entered()时重新调用TooltipFormatter.format_buff()生成tooltip

**替代方案**:
- A) 在_set_buff()中遍历刷新所有同族tooltip → 需要额外遍历，且只能解决购买时刷新
- B) 用信号机制，buff变化时emit刷新 → 过度工程

**理由**: 悬停时动态生成最简单，保证tooltip始终是最新的。format_buff()内部已经调用BuffSystem.get_family_count()做实时查询，只是当前被缓存了。改为每次悬停重新生成即可。

**前提**: TextureRect需要能获取到自己的buff_meta（Decision 1解决）。

### Decision 4: 边框状态同步机制

**选择**: 在game_manager._set_buff()和_check_overlord_auto_activate()中，调用一个新增的`_refresh_family_buff_borders(family)`方法

**实现**:
```gdscript
func _refresh_family_buff_borders(family: String):
    var family_count = BuffSystem.get_family_count(family)
    for child in buff_container.get_children():
        if child.has_meta("buff_meta"):
            var meta = child.get_meta("buff_meta")
            if meta.get("family", "") == family:
                if family_count >= 4:
                    child.get_parent()._start_pulse_border(FAMILY_COLORS[family])
                else:
                    child.get_parent()._stop_pulse_border()
```

注意：由于Decision 2改了buff_texture.tscn结构（PanelContainer > TextureRect），遍历buff_container的子节点现在是PanelContainer，其子节点是TextureRect。

## Risks / Trade-offs

- **[buff_texture.tscn结构变更]** → 所有使用SceneManager.create_scene("buff_texture")的地方都会受影响。当前只有buff脚本使用，影响范围可控。但debuff_texture也用同样的场景，需要确认debuff不需要边框效果。
- **[game_manager.gd第1010行bug]** → 遍历buff_container.get_children()读取buff_meta的代码需要同步修改。当前代码用`"buff_meta" in buff`检查，改为用`has_meta("buff_meta")`。
- **[性能]** → 每次鼠标悬停重新生成tooltip，format_buff()中有正则替换操作。但频率极低（只在悬停时），无性能问题。
- **[6个overlord脚本的set_buff()简化]** → 不再创建UI后，这些脚本变得非常简单（只做逻辑注册）。process_buff()和clear_buff()已经是空操作。
