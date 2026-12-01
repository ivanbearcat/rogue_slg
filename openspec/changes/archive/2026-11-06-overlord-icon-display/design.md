# Design: overlord-icon-display

## Context

现状与关键约束（动机见 proposal）：

- 8 个霸主 `set_buff()` 均为 `pass`，不产生任何图标； Buff 图标素材与 `buff.json` 的 `buff_icon` 配置齐备（`gold_empire` 对应素材文件名为 `gold_overlord.png`，现有差异直接沿用）。
- 霸主图标要覆盖**两条创建路径**：商店第 4 购买时的自动注册，与读档 `BuffSystem.rebuild_from_save` → `set_buff()` 重建。两条路径都收敛在 `set_buff()` 调用上。
- `game_manager._set_buff()` 的 meta 盖章块（`buff_meta`/`buff_instance`）执行于霸主自动注册块**之前**，不会覆盖到霸主 → 霸主的图标 meta 必须由 `set_buff()` 自己盖章。
- `rich_tooltip.gd` 中 `_start_pulse_border()`/`_stop_pulse_border()` 已实现家族色 alpha 0.3↔1.0 边框脉冲（周期 1.5s）但**无任何调用点**（孤儿代码），且其家族色表 `TooltipFormatter.FAMILY_COLORS` 覆盖全部家族。（实施追加：据用户反馈，2px 硬边框以 content margin 形式使面板 +4px 且观感突兀，方形淡染底板也不理想——常驻视觉最终改为轮廓描边光 shader，详见 D4。）
- 同族联动闪烁分散在 5 个霸主脚本 + `game_manager._check_stage_clear`（生机）共 6 处，`gold_overlord` 无闪烁、`desperation_overlord` 免死救场仅 `print`。
- headless 集成测试已给 mock game_manager 挂好 `buff_container`/`enemys` 等命名节点（`_add_named_container_if_missing`），且 runner 刻意不调用 `process_buff` 避免 tween 崩溃；`openspec/` 在 .gitignore 中（rg 默认搜不到 spec，需 `--no-ignore`）。

## Goals / Non-Goals

**Goals:**

- 霸主图标随凑齐自动注册出现，购买与读档重建两条路径一致
- 图标常驻家族色轮廓呼吸光（shader 驱动：沿 sprite alpha 轮廓的细描边，`_start_outline_glow`；据用户反馈弃用硬边框与方形底板）
- 触发闪烁统一为"闪自身"：消灭 6 处同族联动循环，金元帝国补上首次触发闪光
- 绝境免死救场时刻闪绝境霸主图标
- 一次性入场庆祝（浮现时 `buff_pop_effect` 一次），不阻塞购买流程

**Non-Goals:**

- 不做 BUFF 栏家族重排/分组（保持按获得顺序流式追加）
- 不改霸主效果数值、注册逻辑、×1.5 机制与存档格式
- 不做全局横幅/飘字类激活提示
- 结算界面（end_settlement）图标样式不动（霸主本就随快照出现在结算列表）
- 不删除 `BuffSystem.get_family_buffs` API（保留查询用途与测试断言）

## Decisions

**D1 图标创建放霸主 `set_buff()`，helper 收敛在 Buff 基类**
在 `buff.gd` 新增共享 helper（暂名 `_setup_overlord_icon()`）：创建 `buff_texture` 场景实例 → 设置纹理（`buff_meta["buff_icon"]`）→ `game_manager.buff_container.add_child` → 自盖 `buff_meta`/`buff_instance` meta → `set_rich_tooltip(TooltipFormatter.format_buff(buff_meta))` → 对自身启动 `_start_outline_glow(FAMILY_COLORS[family])`。
理由：购买与 `rebuild_from_save` 都经由 `set_buff()`，一处实现两路自动生效；_manager 盖章块时序在霸主注册之前，只能自盖。
备选：(a) 8 个脚本各写一遍——重复 8 份；(b) 两处创建点都挂在 `game_manager`（自动注册块 + rebuild 收尾）——分散且 rebuild 路径要加代码，放弃。
幂等防御：helper 开头检查 `buff_texture` 已有效则直接返回（防 `set_buff` 未来被重复触发）。

**D2 入场庆祝 = helper 末端一次未 await 的 `buff_pop_effect`**
`set_buff()` 为同步函数，闪烁走"调用不 await"（Godot 协程安全，现有闪同族代码同样不 await）。一次驱动、天然一次性（注册去重保证每局最多注册一次）。

**D3 触发闪改为 `Buff` 基类 `flash_icon()`；6 处循环删除**
新增 `flash_icon()`：`if buff_texture: EffectManager.buff_pop_effect(buff_texture)`。5 个霸主脚本的 `get_family_buffs` 循环替换为 `flash_icon()`；`gold_overlord` 的 `process_buff` 补一行（获得首次闪光）；`game_manager._check_stage_clear` 生机分支改用 `get_buff_instance("vitality_overlord")` → `flash_icon()`；`_pre_hero_turn_begin` 免死救场分支补 `get_buff_instance("desperation_overlord")` → `flash_icon()`（保留原 print）。
理由：单图标闪不需要家族遍历；把"闪自己"语义集中成一个可复用方法。
备选：闪自身的同时保留同族闪——用户已明确否决（只闪霸主）。

**D4 轮廓呼吸光只加不清（实施追加：三次迭代，由"脉冲边框→方形底板→轮廓描边光"）**
helper 只调 `_start_outline_glow()` 从不调 stop：图标随 run 生命周期同生共死，无失效场景。呼吸由 shader TIME 驱动（不依赖 tween），材质挂图标节点的 TextureRect、跟随节点销毁。
演变记录：
1. 原方案：2px 家族色脉冲边框（复用孤儿代码 `_start_pulse_border`）——实测边框以 content margin 参与 PanelContainer 布局，面板 11×11 被撑到 15×15；即使用户反馈仍嫌观感差。
2. 二轮：家族色淡染方形底板（`StyleBoxFlat.bg_color` 呼吸）——布局零占用，但用户反馈"方形底不好看"。
3. 终案（本条）：家族色轮廓呼吸光 shader `shaders/overlord_icon_glow.gdshader`——16 方向 × 半径采样 sprite alpha 判定轮廓带，在图形外侧描一条细光线（thickness≈2 源像素，11px 显示下约 0.7px），alpha 0.25↔0.80（周期 1.5s）随 TIME 呼吸。前置事实（已逐图核验）：全部 buff_icon png 画布边缘像素全透明 → 轮廓环始终落在画布内部，不会顶到面板边界。绘制零布局占用，面板恒为 11×11、sprite 满铺。（用户验收追加：亮色家族色描边在浅色 BUFF 栏底上辨识度不足 → shader 增加 `color_darken` 统一加深系数（默认 0.8）：传入原家族色、shader 内叠加 mix(color, black, darken)，视觉接近黑色且保留家族色调，八个家族共用一个可调参数。）

**D5 排序保持流式追加**
`HFlowContainer` 按加入顺序排列。第 5 个同族购买后普通图标会排在霸主图标后（分组被打断）——用户已确认接受。

## Risks / Trade-offs

- [headless 下 `set_buff` 创建真实 UI 节点] → 测试夹具已备 `buff_container`；`buff_texture.tscn`（PanelContainer+rich_tooltip）在其他 headless 用例已有创建先例；集成 runner 不跑闪烁路径
- [meta 自盖与 `_set_buff` 盖章块语义重叠] → 对霸主实例二者唯一（manager 块先于霸主注册执行、不会触碰霸主 texture），自盖是唯一路径；与普通 buff 行为不冲突
- [`get_family_buffs` 生产端调用归零] → 保留 API 与测试断言（spec 已将"霸主闪光"与之解耦），避免扩大改动面
- [`overlord-pulse-border` 主 spec 存在历史乱码字节] → 全部需求正文由本 change 的 MODIFIED/REMOVED delta 在归档时整体替换；Purpose 已直接修正为正规文本
- [轮廓呼吸光 shader 挂在图标的 TextureRect 上] → shader 仅采样自身纹理 alpha 在画布透明区绘制描边，不触碰布局与纹理数据；材质随节点销毁释放；headless dummy 渲染下编译期已验证无错误

## Migration Plan

无数据迁移（存档格式与快照条目不变）。实现按 tasks 顺序演进；回滚 = 还原提交（无一次性数据转换，回滚安全）。

## Open Questions

无。
