## Why

BUFF 栏中的连线效果（同族白色连线、依赖金色连线）视觉噪音大，干扰玩家对 Buff 图标的辨识。连线本身不承载任何游戏逻辑——family 关系和 requires 依赖在代码层面已经生效，连线只是视觉装饰。去除连线后，所有 BUFF 机制（家族分组、依赖激活、族主乘法、沉睡/唤醒）完整保留。

## What Changes

- **移除** `buff_system.gd` 中所有连线绘制相关代码：
  - `synergy_overlay` 变量声明及 `_setup_synergy_overlay()` 创建逻辑
  - `_update_synergy_lines()` 函数（同族连线 + 依赖连线）
  - `_draw_synergy_line()` 函数（Line2D 绘制）
  - `_find_buff_by_id()` 函数（仅被连线逻辑使用）
  - 7 处 `set_*_buff()` 和 2 处 `clear_*_buff()` 中对 `_update_synergy_lines()` 的调用
- **移除** `_apply_overlord_glow()` 族主光环脉冲动画（属于 synergy visual 层的一部分，且当前未被任何代码调用）
- **修改** `buff-synergy-visual` 规范：删除连线渲染和 overlay 节点相关需求，仅保留族主飘字反馈
- **保留** 所有 BUFF 核心机制不变：family/tags/requires 数据模型、沉睡/唤醒逻辑、族主 ×1.5 乘法、家族计数 API

## Capabilities

### New Capabilities

（无新增能力）

### Modified Capabilities

- `buff-synergy-visual`: 移除连线渲染、overlay 节点、族主光环动画需求；保留族主激活飘字反馈需求

## Impact

- **代码**: `scripts/autoload/buff_system.gd` — 移除约 50 行连线相关代码（含变量、函数、调用点）
- **规范**: `openspec/specs/buff-synergy-visual/spec.md` — 大幅缩减，仅保留飘字相关需求
- **无破坏性变更**: family、requires、dormant、overlord 逻辑全部保留，仅移除视觉装饰层
- **无外部依赖影响**: 连线使用 Line2D 内置节点，无自定义 shader 或外部资源依赖