## Why

3个swarm族buff的命名存在风格不统一和语义混淆问题：
- `slime_plus_one` / "多生成1史莱姆" — 名称过于直白，缺乏游戏风味
- `slime_sum_score_increase` / "回合结束每个史莱姆加分" — 名称冗长如代码变量，不像技能名
- `slime_resonance` / "击杀增殖" — buff_id中包含"resonance"（共鸣），但该buff属于swarm族，与resonance家族产生命名冲突

需要统一重命名为更有游戏感、与swarm族"潮涌"主题一致的名称，同时更新所有相关引用位置。

## What Changes

**BREAKING** — 3个buff的ID、名称、文件名、图标文件名全面重命名：

| 旧buff_id | 旧中文名 | 新buff_id | 新中文名 |
|---|---|---|---|
| `slime_plus_one` | 多生成1史莱姆 | `slime_tide` | 史莱姆潮 |
| `slime_sum_score_increase` | 回合结束每个史莱姆加分 | `swarm_tithe` | 潮涌贡奉 |
| `slime_resonance` | 击杀增殖 | `slime_rebirth` | 史莱姆转生 |

涉及修改：
- `config/buff.json` — 更新 buff_id、buff_name、buff_icon、buff_res、buff_tooltip 字段
- `scripts/buff/` — 重命名3个buff脚本文件（`.gd`文件名），修改文件内 `public_lock_array` 引用和注释
- `images/buff_icon/` — 重命名2个图标文件（`slime_plus_one.png` → `slime_tide.png`，`slime_sum_score_increase.png` → `swarm_tithe.png`）；`slime_resonance` 当前使用默认图标 `res://icon.svg` 无需处理
- `scripts/game_manager.gd` — 更新 `buff_id` 引用字符串（第1003行）
- `test/scripts/buff/test_swarm_buffs.gd` — 更新测试中的buff_id、脚本路径、函数名、注释

## Capabilities

### New Capabilities

（无新能力引入，纯重命名变更）

### Modified Capabilities

- `swarm-buff-naming`: swarm族3个buff的ID和显示名称规范化，消除与resonance族的命名冲突

## Impact

- **配置文件**: `config/buff.json` 中3个条目的多个字段
- **脚本文件**: 3个buff脚本需重命名 + 内部字符串更新；`game_manager.gd` 中1处硬编码buff_id引用
- **测试文件**: `test_swarm_buffs.gd` 中3个测试函数需更新
- **资源文件**: 2个buff图标PNG需重命名（`slime_resonance`使用默认图标无需处理）
- **向后兼容**: 旧存档中引用旧buff_id的数据将失效，需注意存档兼容性
