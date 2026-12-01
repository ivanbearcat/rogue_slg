## Why

共鸣系的10个锁定BUFF（4个颜色锁定 + 6个点数锁定）是纯被动保证型效果，没有取舍决策，玩法无聊。同时 dice_add_1 和 dice_sub_1 两个金币技能功能高度重复，占用2个技能槽位。项目存在大量 .bak/.TMP 残留文件和死代码需要清理。

## What Changes

- **BREAKING** 删除10个锁定BUFF：green_lock、red_lock、blue_lock、yellow_lock、one_lock、two_lock、three_lock、four_lock、five_lock、six_lock
- **BREAKING** 删除 game_manager.gd 中的 `_apply_spawn_lock()`、`_apply_point_lock()`、`_pending_point_locks`、`color_map`、`point_map` 及所有调用点
- 删除 `scripts/buff/color_lock_buff.gd` 和 `scripts/buff/point_lock_buff.gd`
- 新增4个有取舍的共鸣系BUFF：
  - `color_predictor`（色彩预言）：每回合随机祝福1种颜色，该色史莱姆攻击+20%，BUFF图标背景色=预言色
  - `chromatic_sacrifice`（色彩献祭）：购买时选1色献祭，该色+40%但基础分值变0，BUFF图标背景色=献祭色
  - `resonance_echo`（共鸣回声）：≥3色回合结束+3金币，≤1色-2金币
  - `chromatic_frenzy`（色彩狂热）：≥3色攻击+15%，但每回合1个随机史莱姆变色
- 合并 dice_add_1 + dice_sub_1 → dice_adjust：激活→选择骰子→弹出↑/↓按钮→左键+1/右键-1
- 删除 coin_skill_row_2 死代码变量
- 删除22个 .bak 文件和1个 .TMP 文件

## Capabilities

### New Capabilities
- `resonance-tradeoff-buffs`: 4个有取舍的新共鸣系BUFF（色彩预言、色彩献祭、共鸣回声、色彩狂热），含动态图标背景色机制
- `dice-adjust-skill`: 合并骰子点数+1/-1为单一技能，弹出↑/↓方向选择UI

### Modified Capabilities
- `point-lock-buff`: 删除整个锁定机制（color_lock + point_lock），移除 _apply_spawn_lock/_apply_point_lock
- `coin-skill-usage`: dice_add_1 + dice_sub_1 合并为 dice_adjust，技能交互流程变更

## Impact

- `config/buff.json`：删除10条锁定条目，新增4条共鸣BUFF条目
- `config/coin_skill.json`：2条→1条（dice_adjust）
- `scripts/game_manager.gd`：删除锁定相关函数和变量，删除 coin_skill_row_2
- `scripts/coin_skill_system.gd`：合并 dice_add_1/dice_sub_1 函数
- `scripts/buff/`：删除2个脚本，新增4个脚本
- `scripts/grid.gd`：合并 match case 分支
- `scripts/autoload/cursor_manager.gd`：合并光标条目
- `scenes/main.tscn`：新增骰子调整弹出UI
- `test/scripts/buff/test_resonance_buffs.gd`：删除锁定测试，新增4个BUFF测试
- `all_buffs_doc.md`：更新文档
- 22个 .bak 文件 + 1个 .TMP 文件：删除
