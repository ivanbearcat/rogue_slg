## Why

骰子+1/-1技能按钮（BUG1）在点击后无法生效，因为弹出的UI面板导致鼠标离开史莱姆Area2D，`Current.slime`被置空，回调函数守卫条件失败。击杀倍率Buff（BUG3）完全未实现——现有`kill_combo_buff.gd`仅加分，未按骰子类型增加倍率。这两个问题直接影响核心战斗玩法，需立即修复。

## What Changes

- **BUG1修复**：骰子调整技能的+1/-1按钮点击时，不再依赖`Current.slime`全局状态，改为在`dice_adjust_clicked()`时保存目标史莱姆引用到实例变量，回调中使用该引用
- **BUG3修复**：新增`kill_multiplier_buff.gd`，实现击杀倍率机制：每个已激活的骰子类型，倍率 += `slime_die_sum * 2%`
- 在`config/buff.json`中添加击杀倍率Buff配置条目
- 在BuffSystem中注册新Buff的触发逻辑

## Capabilities

### New Capabilities
- `kill-multiplier-buff`: 击杀倍率Buff，根据累计击杀数和已激活骰子类型计算并应用骰子类型倍率加成

### Modified Capabilities
- `dice-adjust-skill`: 修复骰子+1/-1按钮因`Current.slime`为null而失效的问题，改用实例变量保存目标史莱姆引用

## Impact

- `scripts/coin_skill_system.gd`：修改`dice_adjust_clicked()`和`dice_adjust_apply()`，增加实例变量保存目标史莱姆
- `scripts/game_manager.gd`：修改`_on_dice_add_button_pressed()`和`_on_dice_sub_button_pressed()`，使用保存的引用而非`Current.slime`
- `scripts/buff/kill_multiplier_buff.gd`：新增文件，实现post_attack类型Buff
- `config/buff.json`：新增击杀倍率Buff配置
- `scripts/autoload/buff_system.gd`：可能需要注册新Buff触发点
