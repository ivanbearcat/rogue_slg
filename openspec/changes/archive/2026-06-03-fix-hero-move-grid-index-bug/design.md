## Context

英雄移动交互流程：玩家单击英雄 → 进入move状态 → 显示移动范围(range) → 鼠标悬停到目标格子 → `mouse_entered`信号设置`Current.grid_index` → 点击左键 → `hero_move()`读取`Current.grid_index`作为目标 → A*寻路 → 英雄移动。

格子碰撞体为13x13px（格子实际16x16px），刻意留3px间隙以触发`mouse_exited`做UI清理（隐藏攻击框、cursor等）。`Current.grid_index`由多个grid节点的`mouse_entered/exited`信号异步维护，是一个共享全局状态。

## Goals / Non-Goals

**Goals:**
- 点击移动时，目标格子索引永远准确反映鼠标实际位置，不受信号延迟/漏检影响
- 保留格子的`mouse_entered/exited`信号机制，UI显示(cursor、attack框等)继续正常工作
- 保留3px间隙的碰撞体设计不变

**Non-Goals:**
- 不修复`mouse_entered`信号漏检本身（这是Godot引擎的物理帧检测机制，无法从应用层根治）
- 不重构`Current.grid_index`为非全局变量（改动范围过大）
- 不修改`mouse_exited`的任何处理逻辑

## Decisions

### Decision 1: 点击时用鼠标位置反算grid_index，而非依赖信号

**选择**: 在`hero_move()`中，从点击事件的`global_position`直接计算grid_index

**理由**:
- `_input`事件自带精确的鼠标坐标，无需异步等待信号
- `game_manager`已有`position_to_grid_index()`转换函数，直接复用
- 对现有`mouse_entered/exited`机制零侵入

**替代方案A**: 增大碰撞体消除间隙 → 破坏了刻意的`mouse_exited`间隙设计，用户明确要求保留
**替代方案B**: 在`mouse_entered`中缓存grid_index并在`mouse_exited`中不重置 → 会导致grid_index永远不归零，其他依赖ZERO的逻辑（如idle.gd中判断不在格子范围）会出错
**替代方案C**: 每帧用`get_global_mouse_position()`实时更新grid_index → 每帧遍历所有grid做碰撞检测，性能差且与现有信号机制冲突

### Decision 2: 信号传递改为带event参数

**选择**: `hero_move`信号从无参数改为带`InputEvent`参数

**理由**:
- `move.gd`的`input()`方法已持有event对象，直接传递即可
- `hero.gd`作为中转节点只需透传，改动最小
- `game_manager.gd`的`hero_move()`需要event.global_position来计算位置

**替代方案**: 在`hero_move()`中用`get_global_mouse_position()`而非event → `_input`先于`_process`执行，`get_global_mouse_position()`在`_input`回调中返回的是当前帧位置而非点击帧位置，理论上可能有一帧差异。使用event对象更精确。

### Decision 3: game_manager的grid坐标系转换

**选择**: 使用已有的`position_to_grid_index()`函数，但需要先将鼠标全局坐标转换为game_manager本地坐标

**理由**: 网格坐标系统相对于game_manager节点，event.global_position是屏幕坐标，需要通过`game_manager`的`to_local()`转换后再计算grid_index。

## Risks / Trade-offs

- **[风险] hero_move信号签名变更** → coin_skill_move.gd也使用hero_move信号，必须同步修改，否则信号连接失败
- **[风险] 坐标转换精度** → event.global_position需要正确转换为grid本地坐标 → 使用`game_manager.to_local()`确保精度
- **[风险] 鼠标点击在网格外** → 反算出的grid_index可能超出地图范围 → hero_move()中已有movable_grid_index_array范围检查，天然防御