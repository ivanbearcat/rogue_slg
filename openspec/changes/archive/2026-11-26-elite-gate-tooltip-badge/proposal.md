## Why

精英/BOSS 史莱姆的击杀条件文案（如"单次攻击中打出含 5 点的 2 连同色顺子"）中的"N 连"极易被玩家误读为"需要另外 N 个史莱姆"，而实际判定是"包含目标自身在内的骰型长度 ≥ N"——自己 + 1 个相邻同色史莱姆即满足，误读直接导致错误的攻击决策。同时 tooltip 完全缺失目标颜色信息，且数量/骰型关键词与普通文字无视觉层级，不够显眼。

## What Changes

- 击杀条件文案改为统一句式：`击杀条件：由 [N] 个或以上的史莱姆组成 [骰型] 骰型（骰型定义，需包含自身）`，五种门槛（对子/顺子/同色/同对/同顺）全部套用，括号内带各自骰型定义
- 数字 N 与骰型词做金底徽章展示（`bgcolor` 暗金底 + 金色，与正文同字号不加粗；手测后取消初版粗体/放大），形成"标签 < 关键词徽章"的视觉层级
- 括号澄清行用琥珀色区分
- 新增"自身骰子"行：用 `images/ui_icon/dice_{颜色}_{点数}.tres`（24×24）骰面图标一张图展示目标颜色 + 点数，补齐缺失的颜色锚点
- `TooltipFormatter.format_elite_slime` 签名扩展：增加骰子颜色参数（骰面图标需要）
- 翻译键同步：文案模板变更需检查 `locale/mt` 的键覆盖

## Capabilities

### New Capabilities

（无）

### Modified Capabilities

- `elite-boss-tooltip`: 「精英/Boss史莱姆tooltip格式化」需求的文案、展示样式与场景描述变更（统一句式 + 徽章 + 骰面行 + 颜色参数）

## Impact

- `scripts/tooltip_formatter.gd`：`GATE_KILL_HINTS` 重写、`format_elite_slime` 签名与装配逻辑
- tooltip 调用处（精英/BOSS 悬停路径，`slime_small.gd` / `game_manager.gd`）：传入颜色参数
- `locale/mt`：源文本即 KEY 的翻译键变更
- 无存档/数值影响，纯展示层
