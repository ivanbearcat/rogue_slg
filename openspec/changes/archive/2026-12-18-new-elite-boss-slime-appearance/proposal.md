# Proposal

## Why

精英/BOSS 史莱姆目前与普通史莱姆共用同一套身体贴图，仅靠红/紫描边区分，辨识度低，且描边通道同时承载能量（青）/精英（红）/BOSS（紫）三种语义。美术已产出 8 张独立形象精灵表（精英/BOSS × 四族色，帧布局与现有 Slime.png 一致），借此落地新形象，并顺带收敛重掷会把精英/BOSS 替换回普通史莱姆的行为漏洞。

## What Changes

- 精英/BOSS 史莱姆启用独立新形象：精英/BOSS 各四族色共 8 张 480×32 精灵表（idle 6 帧 + die 5 帧，切帧矩形与现有 Slime.png 完全一致），替换红/紫描边成为 tier 视觉标识
- 移除精英（红）/BOSS（紫）描边：生成路径与读档恢复路径不再设置对应 shader 参数（能量史莱姆青色描边保持不变）
- 重掷豁免：金币技能重掷类（单体重掷/重掷所有/重掷颜色）与史莱姆混沌 debuff 均不再以精英/BOSS 史莱姆为目标——不可选中、不生效、不消耗技能（杜绝重掷把精英/BOSS 替换回普通史莱姆）
- 重掷单体瞄准模式下，精英/BOSS 所在格不再显示红框（不可作为目标）

## Capabilities

### New Capabilities

（无）

### Modified Capabilities

- `slimes-and-bosses`: 精英/BOSS 史莱姆的视觉标识由红/紫描边改为独立形象（四族色保持）；新增精英/BOSS 重掷豁免规则（一切重掷途径不可以其为目标）
- `platform-meta`: 悬停系统红框分派——重掷单体模式悬停精英/BOSS 所在格不显示红框

## Impact

- 代码：`scripts/slime_small.gd`（is_elite/is_boss 转 setter + 按 tier/颜色切换 SpriteFrames）、`scripts/game_manager.gd`（生成/读档移除描边参数、`slime_reroll` 入口豁免）、`scripts/coin_skill_system.gd`（重掷目标与技能消耗收口）
- 资产：`images/character/elite_Slime*.png`、`boss_Slime*.png`（已就绪；boss 4 张尚未生成 .import，需编辑器导入一次）
- 存量存档：兼容——存档已含 elite/boss 标志，读档重建后按标志换装，无存档格式变更
- 不变：能量史莱姆青色描边、交换技能（精英/BOSS 仍可为交换目标）、骰子调整、精英/BOSS tooltip 文字色与内容、精英/BOSS 动态切曲
