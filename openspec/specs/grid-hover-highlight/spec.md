## ADDED Requirements

### Requirement: 悬停格子数学解析
系统 SHALL 在每个渲染帧将鼠标世界坐标通过 floori 数学换算解析为格子索引，并 SHALL 校验棋盘范围（0 ≤ x < 7, 0 ≤ y < 7）与窗口可见域；鼠标不在棋盘上或不在窗口内时解析结果 SHALL 为空。换算 SHALL 不依赖物理帧，SHALL 不存在格子间死区。

#### Scenario: 鼠标位于格子内部
- **WHEN** 鼠标位于某格 16×16 视觉范围内的任意像素（含边缘像素）
- **THEN** 解析结果 SHALL 为该格索引

#### Scenario: 鼠标位于两格交界
- **WHEN** 鼠标沿相邻两格交界线逐像素移动
- **THEN** 解析结果 SHALL 始终为两格之一，SHALL NOT 出现两格都无响应的死区

#### Scenario: 鼠标在棋盘外或窗口外
- **WHEN** 鼠标位于 7×7 棋盘范围之外，或鼠标离开游戏窗口可见区域
- **THEN** 解析结果 SHALL 为空

#### Scenario: 鼠标静止
- **WHEN** 鼠标静止悬停且格子索引未变化
- **THEN** 每帧 SHALL 仅执行一次坐标换算与一次索引比较，SHALL NOT 触发任何状态刷新

### Requirement: 白框渲染帧级跟随
系统 SHALL 在悬停格子解析结果变化时于同一渲染帧完成白框（cursor）切换：悬停合法格时显示该格白框，离开时隐藏。同一时刻 SHALL 至多只有一个格子显示白框。快速扫过多格时 SHALL 仅最终悬停格显示白框，SHALL NOT 残留中间格白框。

#### Scenario: 移动到新格子
- **WHEN** 鼠标从格子 A 移动到格子 B（A、B 相邻或跨格）
- **THEN** 同帧内 SHALL 隐藏 A 的白框并显示 B 的白框

#### Scenario: 离开棋盘
- **WHEN** 鼠标从任一格移动到棋盘外或窗口外
- **THEN** 该格白框 SHALL 隐藏

#### Scenario: 快速扫过多格
- **WHEN** 鼠标在一个渲染帧间隔内扫过多个格子
- **THEN** 白框 SHALL 出现在解析出的当前格上，SHALL NOT 因采样跳格而丢失

### Requirement: 悬停状态契约保持
悬停追踪器 SHALL 独家维护以下状态且语义与旧 Area2D 拾取实现一致：`Current.grid_index`（悬停合法格时为该格索引，否则为 `Vector2.ZERO`）、`Current.within_grid_area`（悬停合法格时为 true）、`Current.slime`（悬停格上存在史莱姆时为该实例，否则 null）。读取方（点击移动、技能瞄准、金币技能）SHALL 无需修改。

#### Scenario: 悬停合法格
- **WHEN** 鼠标悬停在格子 (x, y) 上
- **THEN** `Current.grid_index` SHALL 为 `(x, y)` 且 `Current.within_grid_area` SHALL 为 true

#### Scenario: 离开棋盘
- **WHEN** 鼠标离开棋盘范围
- **THEN** `Current.grid_index` SHALL 为 `Vector2.ZERO` 且 `Current.within_grid_area` SHALL 为 false

#### Scenario: 悬停有史莱姆的格子
- **WHEN** 鼠标悬停在存在史莱姆的格子上
- **THEN** `Current.slime` SHALL 指向该史莱姆实例

#### Scenario: 悬停史莱姆死亡
- **WHEN** `Current.slime` 指向的史莱姆被击杀移除
- **THEN** 悬停状态 SHALL 校验实例有效性并自动清理（`Current.slime` 置 null，关联 tooltip 隐藏），SHALL NOT 产生悬挂引用

### Requirement: 模式化红框行为矩阵
系统 SHALL 按 `Current.mouse_status` 在悬停迁移时分派红框（attack）行为，与旧实现一致：default 模式下悬停格 target 可见且攻击动画已结束时通过 EventBus `show_skill_attack` 显示攻击预览并在结算锁（`action_lock`）存在时延迟隐藏；reroll_dice / reroll_color / dice_adjust / swap 模式下仅悬停有史莱姆的格显示红框、离开该格清除全部红框；reroll_all / mouse_up / mouse_down / mouse_left / mouse_right 模式下悬停棋盘期间全部格子显示红框、离开棋盘全部清除；add_power 模式下仅悬停英雄所在格显示红框。

#### Scenario: default 模式攻击预览
- **WHEN** default 模式下悬停格的 target 框可见且 `attack_animation_finished == 1`
- **THEN** 系统 SHALL 通过 EventBus `show_skill_attack` 显示攻击范围红框并置 `Current.has_attack_grid = true`

#### Scenario: default 模式结算期间切换格子
- **WHEN** `action_lock` 为 true 时悬停从格 A 切换到格 B（B 满足预览条件）
- **THEN** 待执行的隐藏操作 SHALL 通过代数守卫检测到悬停已变化而放弃，SHALL NOT 隐藏格 B 的新预览；结算锁释放后由格 B 的生命周期接管

#### Scenario: reroll 单体重掷模式红框
- **WHEN** reroll_dice / reroll_color / dice_adjust / swap 模式下悬停在有史莱姆的格子上
- **THEN** 该格红框 SHALL 同步显示（SHALL NOT 依赖延迟等待史莱姆事件），离开该格时全部红框 SHALL 清除

#### Scenario: reroll_all 与方向模式红框
- **WHEN** reroll_all / mouse_up / mouse_down / mouse_left / mouse_right 模式下悬停在棋盘任一格上
- **THEN** 全部格子 SHALL 显示红框；鼠标离开棋盘后全部红框 SHALL 清除

#### Scenario: add_power 模式红框
- **WHEN** add_power 模式下悬停在英雄所在格
- **THEN** 该格红框 SHALL 显示；离开该格时红框 SHALL 清除

### Requirement: 物理拾取退役
格子与史莱姆场景 SHALL NOT 再通过 Area2D 的 `mouse_entered`/`mouse_exited` 信号驱动任何悬停视觉或悬停状态；`main.tscn` 中 TileMapLayer 边界检测 Area2D 子树 SHALL 移除（其唯一职责"离开棋盘置 `within_grid_area = false`"由数学解析承担）。模态暂停期间悬停状态 SHALL 冻结，恢复后于下一渲染帧按解析结果迁移。

#### Scenario: 悬停行为不依赖 Area2D 事件
- **WHEN** grid.tscn 与 4 个 slime_small*.tscn 的 mouse 信号连接已删除
- **THEN** 悬停白框/红框/悬停状态 SHALL 仍完整工作

#### Scenario: 模态暂停期间悬停冻结
- **WHEN** 商店/升级/结算等模态面板使场景树暂停
- **THEN** 悬停状态 SHALL 不更新（与旧物理拾取行为一致）；树恢复后 SHALL 于下一渲染帧按当前鼠标位置完成迁移

### Requirement: 悬停刷新性能
悬停系统 SHALL 在渲染帧（`_process`）更新而非物理帧；常态（索引未变化）每帧开销 SHALL 为一次坐标换算与一次比较；索引变化时的全部状态刷新（白框切换、红框分派、`Current` 状态写入、tooltip 触发）SHALL 同帧同步完成，SHALL NOT 引入 `await` 延迟等待事件次序。

#### Scenario: 常态开销
- **WHEN** 游戏运行且鼠标索引未变化
- **THEN** 每帧 SHALL 无节点遍历、无全棋盘 hide/show、无 UI 面板重置

#### Scenario: 跨格刷新同帧完成
- **WHEN** 鼠标跨入新格子
- **THEN** 白框切换、红框分派与 `Current` 状态写入 SHALL 在同一渲染帧内完成，SHALL NOT 等待 0.05s 事件延迟
