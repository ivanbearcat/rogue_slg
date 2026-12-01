## Context

当前领主BUFF系统要求玩家在商店中花费9金币购买领主BUFF，购买后注册到BuffSystem。激活条件为双重检查：同族已激活BUFF数量≥4 AND 领主BUFF已注册。6个领主BUFF（潮涌霸主、金元帝国、共鸣霸主、连击霸主、绝境霸主、生机霸主）各对应一个家族。

当前架构关键点：
- 领主BUFF在`buff.json`中定义，`buff_price: 9`，标签含`legendary`和`multiplicative`
- 商店`_set_shop_buff()`从`buff_json_data`中随机抽取3个BUFF出售
- `_apply_overlord_multiplier()`在每次管线执行后检查`family_count >= 4` AND `_is_overlord_registered()`
- 领主BUFF的`process_buff()`为空，实际乘法逻辑在`buff_system._apply_overlord_multiplier()`中
- 领主图标加入`buff_container`（与普通BUFF混在一起）
- 已购买BUFF为ALWAYS类型，不会在关卡切换时清除

## Goals / Non-Goals

**Goals:**
- 领主BUFF条件满足时自动激活，无需购买
- 领主BUFF从商店池完全移除
- 领主BUFF在独立UI区域（金边框面板）显示
- 领主激活时有闪烁动画反馈
- 家族BUFF的tooltip显示领主激活进度
- `_apply_overlord_multiplier()`简化为仅检查`family_count >= 4`

**Non-Goals:**
- 不改变领主×1.5乘法效果本身
- 不改变激活阈值（保持≥4）
- 不改变家族BUFF的购买/商店机制
- 不新增领主BUFF种类
- 不处理领主失效场景（已购买BUFF不会消失，领主一旦激活不会失效）

## Decisions

### D1: 领主自动注册时机——在`_set_buff()`之后

**决策**: 在`game_manager._set_buff()`执行后，调用新方法`_check_overlord_auto_activate()`检查刚注册BUFF的家族是否达到阈值。

**理由**: `_set_buff()`是所有BUFF注册的唯一入口，在此处拦截可以保证任何BUFF注册后都触发检查，无需修改多个调用点。

**替代方案**: 在`buff_system`的`set_*_buff()`方法中检查——更内聚但需要修改5个set方法，且buff_system不应直接操作UI（创建领主图标需要game_manager的scene创建能力）。

### D2: 领主注册方式——通过`_set_buff()`复用现有注册流程

**决策**: `_check_overlord_auto_activate()`构造领主BUFF的buff_row Dictionary，调用`_set_buff(buff_row)`注册。

**理由**: 复用`_set_buff()`保证领主BUFF走完整的注册流程（创建实例、调用set_buff()、注册到BuffSystem），无需重复代码。领主的`set_buff()`会自行创建图标并加入overlord_container。

**注意**: `_set_buff()`内部调用`BuffSystem.callv("set_" + buff_type, [buff, ALWAYS])`，这对领主BUFF同样适用。

### D3: 商店过滤——`_set_shop_buff()`中排除`auto_activate`条目

**决策**: 在`_set_shop_buff()`的`pick_random()`前，过滤掉`buff_json_data`中`auto_activate == true`的条目。

**理由**: 最小改动，只在商店抽取逻辑中加一个过滤步骤。领主条目仍保留在`buff_json_data`中（供自动注册使用），只是不出现在商店中。

**替代方案**: 将领主条目从`buff_json_data`完全移到独立数组——更干净但需要额外数据加载逻辑，且`_check_overlord_auto_activate()`需要从独立数组查找领主定义。

### D4: overlord_container位置——buff_ui内部VBox下方

**决策**: 将`buff_ui`内部结构从`Panel + buff_container(HFlowContainer)`重构为`VBoxContainer → [原buff行(Panel+HFlowContainer), overlord行(Panel+HFlowContainer)]`。

**理由**: 领主在普通BUFF下方，视觉上有层级关系（普通BUFF→领主成就），且共享buff_ui的空间无需新增顶级节点。金边框Panel区分领主区域。

### D5: 领主闪烁动画——Tween缩放+modulate脉冲

**决策**: 领主图标首次出现时，用Tween播放：scale从0→1.2→1 + modulate.a从0→1脉冲，持续0.5秒。

**理由**: 简洁有效的"出现"动画，不需要额外的AnimationPlayer资源。Tween可在`set_buff()`中直接创建。

### D6: `_apply_overlord_multiplier()`简化

**决策**: 移除`_is_overlord_registered()`检查，仅保留`family_count >= 4`条件。移除`_is_overlord_registered()`方法。

**理由**: 领主不再需要"已注册"作为激活前提。当family_count≥4时，领主已自动注册，乘法效果自然生效。双重检查变为单条件检查，逻辑更清晰。

**注意**: `game_manager.gd`中两处直接调用`_is_overlord_registered()`的代码（vitality领主的回血×1.5检查，lines 1306和1781）也需要同步简化为仅检查`family_count >= 4`。

### D7: Tooltip进度提示格式

**决策**: 在`TooltipFormatter.format_buff()`中，对有family的BUFF追加一行领主进度提示：
- 未满：`💡 {家族中文名}系Buff≥4时激活[{领主名称}]：{领主效果}（当前：{count}/4）`——灰色
- 已满：同上但"（当前：4/4）"用绿色高亮，"已激活"标注

对领主BUFF自身tooltip追加：`（已激活 ✓）`——绿色

**理由**: 玩家在每个家族BUFF上都能看到领主进度，形成build目标引导。领主自身显示激活状态确认效果已生效。

## Risks / Trade-offs

- **[商店池缩小]**: 移除6个领主后，`buff_json_data`商店池减少6个条目，可能影响商店随机性 → 可接受，6/50+影响很小
- **[buff_ui布局重构]**: 重构buff_ui内部节点结构可能影响现有buff_container的引用和布局 → 通过VBoxContainer包裹保持buff_container引用不变，仅新增overlord行
- **[vitality领主回血逻辑]**: game_manager中两处直接调用`_is_overlord_registered("vitality")`的代码需要同步修改 → 改为`get_family_count("vitality") >= 4`，逻辑等价
- **[领主图标资源]**: 当前6个领主均使用占位符`res://icon.svg` → 不在本change范围内，可后续替换为专属图标