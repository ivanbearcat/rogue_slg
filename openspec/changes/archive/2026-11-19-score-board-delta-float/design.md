## Context

见 proposal.md 的动机部分。与本设计直接相关的现状约束：

- 基础分与倍率共 11 个属性挂在 `Current` autoload 上，各自带 setter：label 文本直写 + `EffectManager.big_flow_effect()` 缩放脉冲。倍率 setter 无 game_manager 空判（与基础分 setter 不同），关卡装配时序假设现状已存在。
- 读档恢复走"label 直写、零 setter 触发"路径（`current.gd` 恢复刷新），天然不触发 setter。
- 关卡开始重置链经 setter 装配：`_randomize_base_scores()` 随机分 + 按骰子数量表重置五个倍率。
- 飘字基础设施：`float_number.tscn`（Label 字号 36 × 节点缩放 0.25 ≈ 9px 有效字高，z_index 195，`resource_local_to_scene` 的 LabelSettings）；`EffectManager.float_number_effect()` 内置 `float_context_buff` 图标注入；约 30 个既有调用点全部 `Current.hero.add_child(...)`，无人释放节点（随场景销毁回收）。`slime_small.gd` 有直接改 Label.text 显示文案的先例。
- `float_context_buff` 窗口写入方已覆盖全部 buff/debuff 执行时机（buff_system 四条管线、game_manager._trigger_drop_bonus()、skill_system._apply_drop_bonus()）。
- 计分板行节点（`one_score_frame` ~ `six_score_frame`、`duizi_percent_frame` ~ `tongshun_percent_frame`）整局存活；label 字号 16px（pixel_num.tres 默认）。
- `evolution_overlord_buff` 现状：英雄头顶弹 "+1" 飘字 + `flash_icon()`。

## Goals / Non-Goals

**Goals:**

- 数值变更层统一拦截产生增减飘字，渠道无关，未来新修改路径自动覆盖
- 倍率飘字带 `%` 后缀；计分板飘字用小字号档
- 复用 `float_context_buff` 图标归属，写入方零改动
- 新局装配/关卡重置静音；读档保持零飘字
- 进化霸主反馈迁移到计分板两处飘字，移除英雄头顶重复反馈

**Non-Goals:**

- 不改任何既有飘字场景的字号、颜色、生命周期（`buff-float-icon` 规格约束"淡出与生命周期不变"）
- 不覆盖"以这次得分为基础额外增加 X% 倍率"类一次性得分 BUFF——它们不修改计分板属性
- 不做飘字合并、错峰队列、防重叠管理（6.3 目测定稿为固定垂直上飘、无随机横漂）
- 不做字号可配置化（固定一个新小档，数值进游戏微调）
- 不为绕过 setter 直改私有变量的未来代码兜底（现状同样会漏 label 刷新）

## Decisions

### D1: 触发层放在 11 个属性的 setter 内

setter 里记录旧值、计算 delta（经钳制与四舍五入后的实际增量），非静音且 delta ≠ 0 时弹飘字。倍率带 `%` 后缀。

- 理由：渠道无关——卡牌（含 mul/全体/随机/交换等一切目标形式）、buff、debuff、封印恢复全部自动覆盖，未来新路径零接入成本；mul 的实际增量天然可得；delta=0 自然静默。
- 替代方案（被否）：在 `_apply_card_effect()` + 各 buff 脚本 7+ 处分别调用飘字——重复代码多、新 buff 易漏、mul 需各自算 delta。
- 已知成本：关卡开始装配会触发 setter，需要静音窗口（见 D2）。

### D2: 静音窗口用布尔开关，game_manager 重置链包裹

`Current` 提供静音开关，`game_manager` 关卡开始重置链（随机装配 + 倍率重置）前后 set/clear，惯例对齐 `float_context_buff` 的 set/clear 模式。读档直写路径天然免疫，无需处理。

### D3: float_number 扩展后缀与字号两个可选能力

`float_number.gd` 增加可选的文本后缀与字号属性；`float_number_effect()` 增加对应可选参数，默认值与现状完全一致（旧调用点零改动、零行为变化）。小档字号建议 36 → 24（≈6px 有效字高），具体进游戏目测微调。倍率 delta 均为 int（+1%/+3%/+6%），无需浮点格式化。

- 替代方案（被否）：新建独立小飘字场景——两套场景两套维护，图标注入逻辑要复制。

### D4: 飘字挂载到计分板对应行 frame

`add_child` 到对应行的 frame（PanelContainer），Node2D 局部 (0,0) 即 frame 左上角，加固定偏移让飘字从行内数字附近升起；z_index 沿用 195 保证盖在面板之上。

- 替代方案（被否）：挂 game_manager 根 + global 坐标换算——计分板容器嵌套深，坐标换算易碎，且随分辨率/布局调整易漂移。

### D5: 新计分板飘字淡出后自毁

计分板行节点整局存活，若沿用"随场景销毁"的既有生命周期，飘字节点会整局堆积。计分板飘字在淡出 tween 结束后 `queue_free()`。

- 边界：只作用于新飘字的创建路径；既有飘字（挂 hero）生命周期完全不动，避免触碰 `buff-float-icon` 的"生命周期不变"约束与 save_flow 测试语义。

### D6: 图标归属零改动复用

飘字创建走 `float_number_effect()` 现有注入逻辑（读 `float_context_buff`），写入方不动。buff/debuff 修改计分板属性发生在其执行窗口内 → 自动带来源图标；卡牌路径无窗口 → 纯数字；进化霸主的占位图标 `res://icon.svg` 按 `buff-float-icon` 既有规格照常使用。

### D7: 封印恢复路径不静音（已确认决策）

`clear_buff()` 恢复原值走 setter → 照常弹绿色 `+x`。过关时刻计分板多被结算 UI 遮挡，飘字自然消隐；不为大概率不可见的时机加特判逻辑。若日后实测造成干扰，再补静音。

### D8: evolution_overlord 移除英雄头顶飘字

删除 `EffectManager.float_number_effect(1)` + `Current.hero.add_child(...)` 两行，保留 `flash_icon()`。其 +1 / +1% 由 D1 的拦截自动产生计分板两处飘字（霸主窗口内 → 带图标），无需在 buff 脚本里写任何飘字代码。

## Risks / Trade-offs

- [全体/多行同弹的视觉噪音] all_score 卡一次 6 行、史莱姆群 debuff 全行 -1 → 缓解：小字号 + 固定垂直上飘短距离 + 0.8s 淡出（6.3 目测定稿：无随机横漂，同帧多飘字按行天然错开）；若仍重，后续可加每行微延迟错峰（不在本次范围）
- [同帧同点数多来源叠加] 一次攻击连续加成到同一点数 → 每次修改独立弹飘字，依赖 1s 自毁快速回收；不做合并。
- [静音窗口遗漏新初始化路径] 表现为开局误弹 → 测试覆盖新局/关卡/读档三个静音场景；未来新增初始化代码必须走 setter 且包静音。
- [倍率 setter 无空判的时序假设] `duizi_percent` 等 setter 直接访问 `game_manager.duizi_percent.text`，早于 game_manager 就绪会报错——现状已如此；本变更的飘字逻辑同样放在该访问之后，不新增更早的时序假设，静音窗口内跳过飘字。
- [setter 拦截的覆盖边界] 未来代码若直改 `_one_score` 私有变量会绕过飘字与 label 刷新——与现状同风险，不新增；代码评审把关。

## Migration Plan

纯增量接入，按以下顺序降低中间态风险：

1. float_number 扩展（后缀 + 字号参数）——不影响任何现有调用，可独立验证。
2. 静音开关 + game_manager 重置链包裹——先备好静音再接拦截。
3. setter 拦截接入（可按属性分批：先基础分 6 个，再倍率 5 个）。
4. evolution_overlord 移除英雄头顶飘字。

回滚策略：还原 setter 即停用全部飘字，其余扩展（D3/D5）无副作用可保留。

## Open Questions

- （已定稿，6.3 目测反馈）小档字号 24；运动参数：固定垂直匀速上飘无随机横漂，velocity (0, -4)、gravity (0, 0)（1s 生涯内上浮共 4px、末态驻留顶部淡出）；挂载偏移分档——基础分行 (12, 1)、倍率行 (22, 1)（倍率行左侧为名称列，飘字对齐右侧数值列）。常量位于 `EffectManager`（SCORE_BOARD_* 系列）。
- （已澄清）骰型等级切换（skill_system 骰型板预览/重置写回倍率）按渠道无关原则照常弹飘字，不做静音特判。
