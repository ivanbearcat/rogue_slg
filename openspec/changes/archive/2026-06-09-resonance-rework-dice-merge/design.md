## Context

共鸣系当前有16个BUFF，其中10个是锁定系（4色锁定+6点数锁定），均为纯被动保证效果，无取舍决策。锁定系的实际逻辑在 `game_manager.gd` 的 `_apply_spawn_lock()` 和 `_apply_point_lock()` 中，buff脚本本身（`color_lock_buff.gd`、`point_lock_buff.gd`）的 `process_buff()` 为空操作。

金币技能 dice_add_1 和 dice_sub_1 功能高度重复：共享相同的目标选择逻辑（`reroll_dice()`），仅在点击时点数变化方向不同。

项目存在22个 .bak 文件、1个 .TMP 文件和1个死代码变量 `coin_skill_row_2`。

## Goals / Non-Goals

**Goals:**
- 用4个有取舍的共鸣系BUFF替换10个无聊的锁定BUFF
- 合并 dice_add_1 + dice_sub_1 为单一技能 dice_adjust，通过弹出↑/↓选择方向
- 清理项目中的残留文件和死代码
- 新BUFF的图标背景色动态反映当前状态（预言色/献祭色）

**Non-Goals:**
- 不改动禁用系列诅咒（disable_one~six, disable_duizi等）
- 不做卡牌修改方案（暂缓）
- 不改动共鸣系保留的6个BUFF（color_resonance, rainbow_surge, dice_master, dice_harmony, resonance_chain, resonance_overlord）
- 不改动 point_guard / type_guard 免疫机制

## Decisions

### D1: 删除锁定机制而非保留框架

**选择**: 完全删除 `_apply_spawn_lock()`、`_apply_point_lock()`、`_pending_point_locks`、`color_map`、`point_map` 及所有调用点。

**替代方案**: 保留框架供新BUFF使用 → 新BUFF不需要出生锁定机制，保留只会增加死代码。

**理由**: 新增的4个BUFF都不需要出生阶段干预。色彩预言和色彩狂热在 `process_buff()` 中处理，共鸣回声在回合结束时处理，色彩献祭在购买时一次性设定。

### D2: 色彩预言的祝福色选择时机

**选择**: 在 `process_buff()` 中每回合随机选择祝福色，存入 `data["blessed_color"]`，同时更新图标背景色。

**理由**: `process_buff()` 在 `pre_enemy_turn` 时序触发，此时选择祝福色，在后续攻击中生效。图标背景色通过修改 `buff_texture.self_modulate` 实现。

### D3: 色彩献祭的献祭色选择

**选择**: 在 `set_buff()` 中随机选择献祭色，存入 `data["sacrifice_color"]`，图标背景色固定为献祭色。

**替代方案**: 弹出UI让玩家选择 → 增加UI复杂度，且当前购买BUFF无选择UI的先例。

**理由**: 随机选择增加不可控性（取舍），且实现简单。如果后续需要玩家选择，可以扩展。

### D4: dice_adjust 弹出UI设计

**选择**: 复用 direction_ui 的 CanvasLayer 模式，创建 dice_adjust_ui，包含2个 TextureButton（▲+1 和 ▼-1），位于选中史莱姆位置附近。

**交互流程**:
1. 点击技能按钮 → EventBus.emit("dice_adjust") → 光标变准星
2. 点击有骰子的格子 → EventBus.emit("dice_adjust_clicked") → 弹出↑/↓面板
3. 点击▲ → 点数+1（6→1循环），技能消耗，面板关闭
4. 点击▼ → 点数-1（1→6循环），技能消耗，面板关闭
5. 右键空白/ESC → 取消，技能不消耗

**理由**: 与吹风技能的 direction_ui 模式一致，玩家已熟悉。

### D5: 色彩狂热的变色实现

**选择**: 在 `process_buff()` 中随机选1个史莱姆，随机改变其颜色（替换为不同颜色的场景）。

**理由**: 直接替换场景节点是最简单可靠的方式，与现有史莱姆颜色系统一致。变色的史莱姆不影响点数，只改变颜色。

### D6: 共鸣回声的金币增减

**选择**: 在 `process_buff()` 中通过 `Current.coin` 直接增减金币。

**理由**: 金币系统已有 `Current.coin` 变量，直接操作即可。负数时金币下限为0。

## Risks / Trade-offs

- **[共鸣系族主激活]** 删除10个锁定后共鸣系从16→10个BUFF，仍满足≥4激活条件 → 无风险
- **[色彩献祭随机选色]** 玩家可能获得不想要的献祭色 → 取舍本身就是设计意图，增加不可控性
- **[色彩狂热变色]** 可能破坏玩家精心布置的场面 → 正是设计意图，替代锁定的"保证"感
- **[共鸣回声扣币]** ≤1色时-2币可能导致金币变负 → 需要金币下限为0的保护
- **[dice_adjust UI]** 新增弹出UI增加场景复杂度 → 复用direction_ui模式，实现成本低
- **[point_guard/type_guard交互]** 删除锁定不影响免疫机制，免疫机制只与disable系列交互 → 无风险
