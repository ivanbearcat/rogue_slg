## Why

领主BUFF（Overlord Buff）当前作为商店商品出售（价格9金币），玩家需要花费金币购买才能激活。这存在两个问题：
1. **概念不直觉**：领主是"同族专精成就奖励"——当玩家深度投入一个家族时获得×1.5乘法奖励。让玩家花钱购买这个奖励，把"成就"变成了"商品"，削弱了专精build的目标感和成就感。
2. **信息不透明**：玩家需要先花钱买领主BUFF才知道它能否生效（需要同族≥4），如果当前同族BUFF数量不足，买了等于白买。领主的tooltip虽有条件描述，但玩家在看普通家族BUFF时无法感知到领主的存在和进度。

改为条件满足即自动生效，让领主成为自然的build里程碑奖励，而非另一笔开支。同时在家族BUFF的tooltip中显示领主激活进度，让玩家在每个家族BUFF上都能看到"还差几个就能激活领主"的引导信息。

## What Changes

- **BREAKING** 领主BUFF从商店购买制改为条件自动激活制：同族已购买BUFF≥4时自动激活领主效果，不再需要购买
- 领主BUFF从商店池中移除，不再出现在商店随机选项中
- buff.json中6个领主条目移除buff_price字段，新增auto_activate字段标记
- buff_system.gd的_apply_overlord_multiplier()移除_is_overlord_registered()检查，仅依赖family_count≥4
- game_manager.gd新增_check_overlord_auto_activate()方法，在每次_set_buff()后检查并自动注册领主
- main.tscn中buff_ui内部重构为VBoxContainer：上方buff_container（普通增益），下方overlord_container（领主图标，金色边框面板）
- game_manager.gd新增@onready overlord_container引用
- 6个overlord_buff.gd的set_buff()改为add_child到overlord_container
- 领主激活时增加闪烁动画效果（scale 0→1.2→1 + modulate脉冲，0.5秒）
- TooltipFormatter.format_buff()为家族BUFF追加领主进度提示行
- 领主BUFF自身tooltip显示"已激活 ✓"

## Capabilities

### New Capabilities
- `overlord-auto-activate`: 领主BUFF条件自动激活机制——当同族已购买BUFF≥4时自动注册领主BUFF，无需购买
- `overlord-ui`: 领主独立显示区域——在buff_ui下方以金色边框面板独立显示领主图标
- `overlord-activation-animation`: 领主激活闪烁动画——领主图标首次出现时播放闪烁效果

### Modified Capabilities
- `buff-overlord`: 领主激活条件从"需购买+同族≥4"改为"仅同族≥4自动激活"，移除_is_overlord_registered()依赖
- `buff-tooltip-rendering`: 家族BUFFtooltip追加领主进度提示行（如"蜂群系Buff≥4时激活潮涌霸主（当前：2/4）"）
- `buff-family-tags`: buff.json条目新增auto_activate字段标识

## Impact

- **数据文件**: config/buff.json（6个领主条目结构变更）
- **核心逻辑**: scripts/autoload/buff_system.gd（_apply_overlord_multiplier逻辑简化）、scripts/game_manager.gd（新增自动注册逻辑、商店过滤、overlord_container引用）
- **UI场景**: scenes/main.tscn（buff_ui内部结构重构）
- **6个领主脚本**: swarm_overlord_buff.gd、gold_empire_buff.gd、resonance_overlord_buff.gd、combo_overlord_buff.gd、desperation_overlord_buff.gd、vitality_overlord_buff.gd（add_child目标改为overlord_container）
- **Tooltip系统**: scripts/tooltip_formatter.gd（format_buff追加领主进度行）
- **商店系统**: scripts/game_manager.gd（_set_shop_buff排除auto_activate条目）
- **测试文件**: test/scripts/buff/下所有领主相关测试需更新