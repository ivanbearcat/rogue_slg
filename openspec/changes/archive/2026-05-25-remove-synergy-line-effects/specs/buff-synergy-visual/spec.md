## REMOVED Requirements

### Requirement: Synergy line rendering
**Reason**: 连线视觉效果被移除，family/requires 关系在逻辑层已生效，无需视觉连线表示
**Migration**: 如需恢复或替换联动视觉效果，创建新的 change 并重新定义 spec

### Requirement: Line appearance
**Reason**: Line2D 连线渲染已随连线系统整体移除
**Migration**: 同上

### Requirement: Overlord glow effect
**Reason**: 族主光环脉冲动画属于 synergy visual 层，且当前为死代码（无调用点）。族主激活反馈通过 `_apply_overlord_multiplier` 中的飘字效果实现
**Migration**: 如需族主视觉反馈，在新的 synergy visual change 中重新设计

### Requirement: Dynamic line update
**Reason**: 连线动态更新机制随连线系统整体移除
**Migration**: 同上

### Requirement: Synergy overlay node
**Reason**: `synergy_overlay` Control 节点专为承载 Line2D 连线而创建，连线移除后该节点无存在意义
**Migration**: 同上