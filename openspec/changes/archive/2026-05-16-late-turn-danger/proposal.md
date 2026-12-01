## Why

游戏后期回合（8-10回合）缺乏紧迫感和压力变化。当前10回合内每回合体验完全相同——3只史莱姆、同样的节奏。玩家没有"时间快到了，需要加速"的感觉，导致后期回合缺乏策略紧迫感。

## What Changes

- 第8、9、10回合史莱姆生成数量翻倍（从3变为6）
- 第8回合开始显示"危险⚠️"提示效果，使用与关卡提示相同的UI机制（`stage_effect_label`）
- 提示在第8回合开始时触发，持续显示到回合结束

## Capabilities

### New Capabilities
- `late-turn-danger`: 后期回合（8-10回合）的史莱姆翻倍生成和危险提示显示

### Modified Capabilities
（无现有spec需要修改）

## Impact

- `scripts/autoload/current.gd`：`slime_create_num` 需要在8-10回合时动态翻倍
- `scripts/game_manager.gd`：回合开始逻辑中增加危险提示显示，史莱姆生成数量根据回合数调整
- `config/stage_info.json`：无需修改（翻倍逻辑由回合数驱动，非关卡配置）