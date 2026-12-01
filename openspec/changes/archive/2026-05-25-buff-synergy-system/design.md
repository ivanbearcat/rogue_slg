## Context

当前项目是一款 Godot 4 骰型策略 Roguelike 游戏（史莱姆骰战），核心玩法是在 7×7 网格上击杀史莱姆，通过骰型组合（对子/顺子/同色/同对/同顺）计算得分，达到目标分数过关。

现有 Buff 系统架构：
- **buff_system.gd**（Autoload）：5 个时序 × 4 个生命周期（once/stage/always/elite）= 20 个数组，顺序 await 执行每个 Buff 的 `process_buff()`
- **buff.gd**（基类）：`_init(meta, game_manager_node)` → `set_buff()` / `process_buff()` / `clear_buff()`
- **buff.json**：42 个 Buff 配置，每个有 `buff_id/buff_name/buff_icon/buff_tooltip/buff_res/buff_type/buff_price`
- **game_manager.gd**：`_set_buff(buff_row)` 通过 `load(buff_row["buff_res"]).new(buff_row, self)` 实例化，`BuffSystem.callv("set_" + buff_row["buff_type"], [buff, BuffSystem.buff_type.ALWAYS])` 注册
- **EventBus**（Autoload）：`subscribe(event_name, callback)` / `event_emit(event_name, param)` 事件总线

核心问题：所有 Buff 执行时只读 `Current.once_total_score` 加百分比，Buff 之间无法感知彼此，不存在乘法交互。

## Goals / Non-Goals

**Goals:**
- 为每个 Buff 声明家族（family）、标签（tags）、依赖（requires），支持 Buff 间显式联动
- 实现 5 大家族体系：潮涌(swarm)/铸币(coin)/共鸣(resonance)/连击(combo)/绝境(desperation)
- 实现 5 维标签体系：trigger/resource/scaling/defense/rarity
- 实现依赖链：5 条跨族飞轮依赖链
- 实现族主机制：同族 Buff≥4 激活 ×1.5 乘法奖励
- 新增 14 个 Buff（5 族主 + 9 常规）
- Buff 栏视觉反馈：同族连线、依赖连线、族主光环
- 保持现有 Buff 行为完全兼容（新增字段默认值确保不影响旧逻辑）

**Non-Goals:**
- 不重构计分公式（不引入 Balatro 式 chips×mult×Xmult 三层管线）
- 不修改 debuff 系统（curse_burner 检测的是现有 debuff 数量，不改 debuff 机制）
- 不做联网/多人功能
- 不做数值平衡的精细调优（先实现机制，后续根据测试调整）
- 不修改商店 UI 的购买逻辑（仍从 buff.json 随机抽取）

## Decisions

### D1: 联动字段存储在 buff_meta（JSON 配置）而非 Buff 子类

**选择**：在 `buff.json` / `buff.gd` 中通过 `buff_meta` 字典存储 `family`/`tags`/`requires`，而非在每个 Buff 子类中硬编码。

**理由**：
- 现有架构已经通过 JSON 配置驱动 Buff 实例化（`buff_row` → `buff_meta`），保持一致
- 配置驱动意味着策划可以不写代码就调整家族归属和标签
- 避免修改 42 个现有 Buff 脚本，只需更新 JSON

**替代方案**：在每个 Buff 子类中 override 新字段 → 修改量大，且与现有 buff_meta 模式不一致，否决。

### D2: 族主 ×1.5 乘法在 process_buff 管线末尾统一施加

**选择**：族主不是普通 Buff，而是在 `buff_system.gd` 的 `do_*_buff()` 方法中，遍历完所有 Buff 后，检查是否有族主激活，若有则对该族所有百分比加成统一乘以 1.5。

**理由**：
- 如果族主是普通 Buff，它需要在 process_buff 中读取"同族其他 Buff 贡献了多少百分比"，但当前架构中每个 Buff 是独立写 `Current.total_score += add_num`，没有中间变量记录每个 Buff 的贡献
- 在管线末尾统一乘法，只需要在 `do_*_buff()` 中记录"本族 Buff 累计贡献了多少百分比"，然后族主激活时追加 `once_total_score × 0.5 × 同族Buff数`

**替代方案**：让每个 Buff 记录自己的贡献值到 Current → 改动太大，且破坏现有 process_buff 接口，否决。

**实际实现策略**：
1. 在 `do_post_attack_buff()` 等方法中，遍历前先记录 `Current.total_score` 快照
2. 每个同族 Buff 执行后，计算差值记录到 `{family: accumulated_add}` 字典
3. 所有 Buff 执行完后，检查每族是否满足族主条件（同族≥4）
4. 若满足，追加 `accumulated_add[family] × 0.5`（即 ×1.5 效果）

### D3: 依赖检查在 set_buff 时执行

**选择**：`requires` 在 Buff 被注册到 buff_system 时检查。若 requires 不满足，Buff 仍然注册但不激活（set_buff 不执行），并在后续每回合重新检查。

**理由**：
- 玩家可能先买到依赖的 Buff，后买到 requires 的 Buff，需要运行时动态激活
- 若 requires 永远不满足，Buff 就是"沉睡"状态，占用槽位但不生效

**替代方案**：购买时就检查 requires，不满足不让买 → 限制太多，玩家无法"提前规划"，否决。

### D4: 联动视觉用 Line2D 绘制在 buff_container 上

**选择**：在 `buff_container`（HBoxContainer）上方叠加一个 Control 节点，用 Line2D 绘制同族/依赖连线。

**理由**：
- Line2D 支持 width/gradient/动画，适合发光效果
- 叠加层不影响现有 buff_container 布局
- 每帧根据 buff_texture 位置重新计算连线端点

### D5: 标签维度设计为 5 维，标签值在 JSON 中用字符串数组

**选择**：5 个标签维度（trigger/resource/scaling/defense/rarity），每个 Buff 的 tags 是一个字符串数组，如 `["on_kill", "slime_count", "linear"]`。

**理由**：
- 单一 tag 字符串数组比多个独立字段更灵活，未来可以轻松新增标签维度
- 字符串匹配简单，GDScript 中 `if "on_kill" in buff.buff_meta["tags"]` 即可
- 不需要枚举类，减少代码量

## Risks / Trade-offs

- [族主 ×1.5 数值可能过强] → 本次先实现机制，数值可配置在 buff_meta 中，后续通过 JSON 调整
- [requires 沉睡 Buff 占用商店位] → 商店抽取时仍然随机抽取所有 Buff，requires 不满足的 Buff 在商店中用灰色边框提示"需要: xxx"
- [连线性能] → Buff 数量有限（≤20 个），连线 ≤50 条，Line2D 性能无忧
- [buff.json 字段膨胀] → 每个条目新增 3 个字段（family/tags/requires），可接受
- [现有 Buff 行为回归] → 新增字段有默认值（family="" tags=[] requires=[]），未配置的 Buff 行为不变

## Open Questions

- 族主 ×1.5 是否应该叠加？（5 个族主全部激活 = ×1.5^5?）→ 暂定不叠加，每族独立
- requires 不满足时商店是否应该降价？→ 暂定不降，保持简单
- 新增 Buff 的图标资源如何获取？→ 暂用 `res://icon.svg` 占位，后续替换