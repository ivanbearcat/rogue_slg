## Why

金币史莱姆的生成逻辑 `_create_coin_slime()` 已被移除调用（game_manager.gd L1011 仅保留注释），金币史莱姆在游戏中不再生成。但其相关代码（状态变量、buff、击杀逻辑）仍然散布在代码库中，形成死代码。两个依赖金币史莱姆的buff（`coin_slime_plus_one` 和 `coin_resonance`）已失效——前者修改的 `coin_slime_num` 无消费者，后者读取的 `coin_slime_array` 永远为空。同时，过关结算UI第二行仍显示"剩余回合奖励"，与已改为按HP奖励的实际逻辑不符。

## What Changes

- **BREAKING** 删除金币史莱姆相关状态：`coin_slime_array`、`coin_slime_num`、`killed_coin_slime`
- **BREAKING** 删除 `_create_coin_slime()` 函数及其所有引用
- **BREAKING** 删除金币史莱姆击杀逻辑（slime_small.gd 中黄框判断+金币+1）
- **BREAKING** 删除 `coin_slime_plus_one` buff（文件+buff.json条目）
- **BREAKING** 删除 `coin_resonance` buff（文件+buff.json条目）
- **BREAKING** 删除残留的 `attack_coin_slime_score_increase_buff.gd.bak`
- 新增 `slime_resonance` buff：基于场上总史莱姆数（`all_enemy_array.size()`）× 3% 攻击分数，替代原金币共鸣
- 修复过关结算UI文字：`stage_clear_label_2` 从"剩余回合奖励"改为"剩余生命奖励"
- 更新 `GAMEPLAY_DESIGN_CURRENT.md` 中过时的金币来源描述

## Capabilities

### New Capabilities
- `slime-resonance-buff`: 史莱姆共鸣buff，攻击后基于场上总史莱姆数 × 3% 攻击分数加分

### Modified Capabilities
- `slime-reset-on-stage-start`: 移除 `killed_coin_slime` 的重置要求（该变量将被删除）
- `slime-spawn`: 移除"energy/coin as before"中对coin的引用

## Impact

- `scripts/autoload/current.gd`：删除3个变量（coin_slime_array、coin_slime_num、killed_coin_slime）
- `scripts/game_manager.gd`：删除 `_create_coin_slime()`、2处 `killed_coin_slime = false`、1处注释
- `scripts/slime_small.gd`：删除击杀金币史莱姆的if块（4行）
- `scripts/buff/coin_slime_plus_one_buff.gd`：整个文件删除
- `scripts/buff/coin_resonance_buff.gd`：整个文件删除，由新文件 `slime_resonance_buff.gd` 替代
- `scripts/buff/attack_coin_slime_score_increase_buff.gd.bak`：删除
- `config/buff.json`：删除2个条目、新增1个条目
- `scenes/main.tscn`：修改1处UI文字
- `GAMEPLAY_DESIGN_CURRENT.md`：更新3处描述
