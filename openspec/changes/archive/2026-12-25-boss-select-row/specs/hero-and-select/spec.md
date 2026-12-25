# Spec Delta

## ADDED Requirements

### Requirement: BOSS 选择行交互
选人界面 SHALL 在英雄卡片与确认按钮之间呈现一行 BOSS 选择格，每格由图标与名称标签构成，交互 SHALL 与职业卡片一致：悬停未选中格边框变绿、移开恢复黑框；点击未选中格将其置为选中（边框固定绿色、名称变绿）并复原上一选中格（边框回黑、名称恢复默认色）；重复点击已选中格无变化（无反选）；任意时刻至多一格选中。BOSS 行的空占位格（预留后续 BOSS 选项）SHALL 呈黑框空面板且不响应悬停与点击。

#### Scenario: 悬停与移开
- **WHEN** 鼠标悬停到未选中的 BOSS 格上再移开
- **THEN** 该格边框悬停时变绿，移开后恢复黑框，选中格不受影响

#### Scenario: 点击切换选中
- **WHEN** 点击一个未选中的 BOSS 格
- **THEN** 该格变为选中态（绿框+名称变绿），原选中格恢复默认态，任意时刻至多一格选中

#### Scenario: 空占位格不可交互
- **WHEN** 鼠标悬停或点击预留的空占位格
- **THEN** 无任何视觉变化，选中状态不变

### Requirement: BOSS 行默认选中
进入选人画面时 BOSS 行 SHALL 已默认选中第一格（当前为混沌之王），呈现与点击选中一致的选中态（绿框+名称变绿），SHALL NOT 出现无选中态的 BOSS 行。

#### Scenario: 进入画面即有选中
- **WHEN** 从主菜单或结算"再玩一次"进入选人画面
- **THEN** 第一格 BOSS 已处于选中态，无需用户点击

### Requirement: BOSS 选择确认与遥测
点击可用的确认按钮 SHALL 将当前选中 BOSS 的 boss_id 写入 `Current.selected_boss`，并使 `run_start` 遥测事件附带该 boss_id。确认入口 SHALL NOT 因 BOSS 未选中被拦截（BOSS 行进入画面即为选中态）。BOSS 行的选择 SHALL NOT 影响确认按钮的启用门控（门控仍由职业选中态承担）。

#### Scenario: 确认写入与遥测
- **WHEN** 玩家选中英雄与 BOSS 后点击确认按钮
- **THEN** `Current.selected_boss` 为所选 boss_id，`run_start` 事件同时携带英雄与 boss_id

### Requirement: BOSS 格子视觉资源预设
BOSS 格子的图标 SHALL 使用该 BOSS 精灵表首帧的场景预设 AtlasTexture 切片，名称标签、边框样式与占位空面板 SHALL 全部来自场景预设资源；脚本 SHALL NOT 在运行时生成图片或覆写格子图标纹理。BOSS 行的选中/悬停视觉切换 SHALL 通过在预设样式资源之间切换实现（与职业卡片同一绿色高亮样式）。

#### Scenario: 图标为精灵表首帧切片
- **WHEN** 打开选人画面查看 BOSS 格
- **THEN** 图标显示为该 BOSS 精灵表首帧（AtlasTexture 区域切片），非整表缩放或运行时生成的纹理
