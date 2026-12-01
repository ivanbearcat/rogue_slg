## Why

计分板的基础分值（one_score ~ six_score）与骰型倍率（duizi_percent ~ tongshun_percent）被升级卡牌、BUFF、DEBUFF 修改时，UI 只做数字刷新和缩放脉冲（big_flow_effect），玩家无法直观看到"哪一行变了、变了多少"。随机目标类效果（随机点数基础分+2）和带负面部分的卡牌（一点+15%、二点-5）尤其容易被忽略；封印 DEBUFF 清零某一行时也缺少即时反馈。需要在计分板对应行弹出增减飘字，让数值变动可感知、可归属。

## What Changes

- 新增计分板增减飘字：基础分行显示 `+x` / `-x`，倍率行显示 `+x%` / `-x%`，x 为实际变化量（delta）；增加为绿色，减少为红色，delta=0 不弹。
- 触发采用值层统一拦截（Current 的 11 个属性 setter 内计算 delta），渠道无关地覆盖升级卡牌、BUFF、DEBUFF 的全部现有与未来修改路径，含 mul 卡牌按四舍五入后的实际增量显示、封印 DEBUFF 的获得清零（红 -x）与过关恢复（绿 +x，不静音）。
- 关卡开始的随机分装配与倍率重置走静音窗口，不产生飘字；读档直写路径保持零飘字现状。
- 飘字新增一个小字号档位供计分板飘字使用；所有既有飘字调用点（攻击得分、击杀播报、技能得分、升级提示等）的字号与观感不变。
- BUFF/DEBUFF 执行窗口内产生的计分板飘字复用既有 `float_context_buff` 图标归属机制，数字前显示来源效果图标；卡牌等非窗口来源保持纯数字。
- 移除进化霸主（evolution_overlord）在英雄头顶的旧 "+1" 飘字：其回合反馈改由计分板两处飘字（对应点数行 +1、对应骰型行 +1%）承接，霸主自身图标闪烁保留。

## Capabilities

### New Capabilities

- `score-board-delta-float`: 计分板基础分值与骰型倍率的增减飘字——触发规则（值层拦截、颜色、delta=0 静默、静音窗口、封印恢复照弹）、呈现规格（% 后缀、小字号档、图标归属）、进化霸主旧反馈迁移。

### Modified Capabilities

（无。`buff-float-icon` 的窗口归属机制被复用，但其需求文本管的是"得分飘字"，本变更新增的飘字类型在新能力中自行定义图标行为，既有需求不受影响；`buff-overlord` 只约束效果数值与图标闪烁，英雄头飘字不在其需求范围内，移除不构成规格变更。）

## Impact

- `scripts/autoload/current.gd`：one_score ~ six_score、duizi_percent ~ tongshun_percent 共 11 个 setter 增加 delta 拦截与飘字触发；新增静音窗口开关。
- `scripts/ui/float_number.gd` + `scenes/float_number.tscn`：支持 `%` 后缀显示与字号参数，默认字号不变（旧调用方零影响）。
- `scripts/autoload/effect_manager.gd`：`float_number_effect()` 增加字号/后缀参数，或新增计分板飘字专用辅助函数。
- `scripts/game_manager.gd`：关卡开始重置链（`_randomize_base_scores()`、倍率装配）包裹静音窗口。
- `scripts/buff/evolution_overlord_buff.gd`：移除英雄头顶 "+1" 飘字，保留 `flash_icon()`。
- 复用不动：`float_context_buff` 的窗口写入方（buff_system.gd 四条管线、game_manager._trigger_drop_bonus()、skill_system._apply_drop_bonus()）。
- 测试：`test/scripts/buff/float_icon_probe.gd` 的窗口归属规则延伸覆盖计分板飘字；`save_flow_test.gd` 的"读档无飘字节点"断言不受影响。
