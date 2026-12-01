## Context

项目中有3个swarm族buff使用了不一致且存在问题的命名：
- `slime_plus_one` — 过于直白的描述性命名，缺乏游戏风味
- `slime_sum_score_increase` — 冗长如代码变量名，不像技能名
- `slime_resonance` — ID中包含"resonance"但属于swarm族，与resonance家族概念冲突

swarm族的中文名为"潮涌"，族内其他buff（潮涌之心、狂潮碾压、潮涌霸主）均围绕潮水/增殖意象命名。新命名需与之统一。

当前引用关系：
- `config/buff.json` — 3个buff的id/name/icon/res/tooltip字段
- `scripts/buff/slime_plus_one_buff.gd` — 脚本文件名+内容
- `scripts/buff/slime_sum_score_increase_buff.gd` — 脚本文件名+内容（含public_lock_array引用）
- `scripts/buff/slime_resonance_buff.gd` — 脚本文件名+内容（含public_lock_array引用）
- `scripts/game_manager.gd:1003` — 硬编码的buff_id字符串匹配
- `test/scripts/buff/test_swarm_buffs.gd` — 3个测试函数名+buff_id+脚本路径+注释
- `images/buff_icon/slime_plus_one.png` — 图标文件名
- `images/buff_icon/slime_sum_score_increase.png` — 图标文件名
- `slime_resonance`使用默认`res://icon.svg`，无需处理图标

## Goals / Non-Goals

**Goals:**
- 将3个buff的ID、中文名、文件名统一重命名为与swarm族"潮涌"主题一致的游戏化名称
- 消除`slime_resonance`与resonance家族的命名混淆
- 更新所有硬编码引用（代码、配置、图标文件名）
- 保持buff功能逻辑完全不变

**Non-Goals:**
- 不修改任何buff的游戏效果/数值逻辑
- 不修改buff的家族归属（仍为swarm族）
- 不修改buff的时序类型、标签、价格
- 不处理存档兼容性问题（本次不引入迁移逻辑）
- 不修改其他swarm族buff的命名

## Decisions

### 1. 命名映射

| 旧 | 新 | 理由 |
|---|---|---|
| `slime_plus_one` → `slime_tide` | "史莱姆潮" — "潮"呼应swarm族"潮涌"主题，暗示数量如潮水般涌来 |
| `slime_sum_score_increase` → `swarm_tithe` | "潮涌贡奉" — 用族名前缀强调归属，"贡奉"=每只史莱姆向上缴纳分数，tithe=什一税 |
| `slime_resonance` → `slime_rebirth` | "史莱姆转生" — "转生"完美描述击杀→新生的循环，避开了"resonance"混淆词 |

**备选方案**：曾考虑`slime_breed`/`slime_harvest`/`slime_rebirth`组合（生物系意象），但`slime_tide`和`swarm_tithe`与族内已有命名（潮涌之心、狂潮碾压）更协调。

### 2. 文件重命名策略

先创建新文件（复制旧文件内容并修改），再删除旧文件。避免Godot编辑器找不到文件的中间状态。

执行顺序：
1. 修改 `config/buff.json` 中的字段
2. 重命名3个 `.gd` 脚本文件（含文件内容更新）
3. 重命名2个图标PNG文件
4. 更新 `game_manager.gd` 中的硬编码引用
5. 更新测试文件

### 3. public_lock_array引用

`slime_sum_score_increase_buff` 和 `slime_resonance_buff` 在 `Current.public_lock_array` 中使用字符串作为锁标识。重命名时需同步更新这些字符串，保持与新的buff脚本文件名一致：
- `slime_sum_score_increase_buff` → `swarm_tithe_buff`
- `slime_resonance_buff` → `slime_rebirth_buff`

### 4. 图标文件处理

- `slime_plus_one.png` → `slime_tide.png`（含 `.import` 文件）
- `slime_sum_score_increase.png` → `swarm_tithe.png`（含 `.import` 文件）
- `slime_resonance` 使用 `res://icon.svg` 通用图标，无需重命名图标文件

## Risks / Trade-offs

- **[存档兼容性]** → 旧存档中的buff_id字符串可能与新ID不匹配。当前不处理，因项目尚在开发期无正式存档。若有需要，可在game_manager加载存档时添加ID映射表。
- **[Godot .import缓存]** → 重命名PNG后Godot编辑器需要重新扫描文件系统。实施后需执行 `godot_rescan_filesystem`。
- **[遗漏引用]** → 若存在动态拼接buff_id的代码（如字符串拼接`"slime_" + "plus_one"`），grep可能遗漏。→ 实施后运行全局搜索验证。
