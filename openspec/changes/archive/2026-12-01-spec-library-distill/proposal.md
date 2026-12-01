# spec-library-distill

## Why

spec 库已不可信也无法维护：128 个主 spec 中 **73 个（57%）是 delta 残片**（`## ADDED/MODIFIED Requirements` 头原样入库，CLI 解析需求为零，`validate --specs` 失败 75 项）；118 个归档变更（751 个文件）占全库 84% 但契约价值为零。能力清单失真导致新变更的"已有能力盘点"失效，已经出现同物多名（bbcode-tooltip 与 bbcode-tooltip-system 并存）。且全库直到今日才纳入版本控制（此前 `openspec/` 与 `*.md` 双重忽略）。

决策前提（用户已拍板）：**只需当前正确，不需过程历史**——代码变更史由 git 承载；历史文档可能包含已过时的错误描述，不作为真值来源。

## What Changes

- **蒸馏重建**：将 128 个主 spec（55 个格式健康 + 73 个残片）**归纳合并为约 11 个按系统域组织的主 spec**。方法论：旧 spec 文本当**原料**、当前代码当**裁判**，产出只描述"现在行为"的干净契约（Purpose + Requirements + Scenario 标准格式，validate 全绿）。残片缺基线不再考古——目标是重述现在，不是修复历史。
- **内容归纳合并（双重压缩）**：① 同系统多角度重复合并（如 buff 家族 15 个旧 spec 归一）；② **数据目录收口**——逐条描述每个 buff/debuff/fx 的需求改为一条目录契约（`buff.json`/`debuff.json`/fx 配置为唯一真值源，仅特殊机制个例单独立需求）。目标体量：~900 需求 → 约 250~300 需求，每份 spec 200~400 行单次可读。
- **删除归档**：`openspec/changes/archive/` 全部删除（751 个文件）。历史已由 git 基线快照（本变更前置 commit）永久承载。
- **删除旧 specs**：蒸馏全部完成后删除旧 `openspec/specs/` 全部内容，新库就位（顺序保证：蒸馏期间旧料只读不动）。
- **重 init**：`openspec init` 重建干净结构；`config.yaml` 写入 context（项目背景）与 rules（固化防复发纪律：变更归档必须先 sync 主 spec；bug 修复写进既有能力 spec 不新建能力；流程/工程规范不进 specs/）。
- **域划分草案**（design 期定终表）：scoring-and-dice / buffs / debuffs / slimes-and-bosses / drops-and-levelup / tooltips / fx-library / hero-and-select / combat-and-turns / economy-and-shop / platform-meta。
- **不做**：不改任何游戏代码与行为（蒸馏只读代码校准）；不重写游戏历史；不动进行中的 `splash-setting-esc-close` 变更。

## Capabilities

### New Capabilities

（无——本变更为文档资产重构与库治理，零游戏行为变化，已设 `skip_specs: true`。产出物就是重写后的主 spec 库本身。）

### Modified Capabilities

（无——同上；主 spec 直接重写，不走 delta 归档路径。）

## Impact

- **文档资产**：openspec/ 由 886 文件收缩至约 30 文件（~11 个主 spec + config + 活跃变更）；validate 目标 128 spec / 75 失败 → ~11 spec / 0 失败；~900 需求 → ~250~300 需求。
- **游戏代码**：零改动。蒸馏校准阶段只读源码（scripts/、config/、scenes/）。
- **git**：每完成一个域即一次 commit，任何域可单独回滚；蒸馏完成后的删库动作一次性 commit。
- **工作流**：config.yaml rules 对后续所有变更生效，防止残片与重复能力复发。
