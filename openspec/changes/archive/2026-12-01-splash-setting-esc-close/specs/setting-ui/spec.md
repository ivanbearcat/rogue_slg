## Purpose

统一设置面板（setting_ui）在所有宿主场景中的打开/关闭行为：打开入口不变，所有关闭动作（X 按钮、ESC 快捷键、战局暂停面板路径）收敛到同一事件出口，并保证 ESC 关闭在初始场景与战局场景行为一致。

## ADDED Requirements

### Requirement: 打开设置面板
实例化设置面板的场景 SHALL 提供打开入口，点击"设置"按钮后面板 SHALL 显示。

#### Scenario: 初始场景打开设置
- **WHEN** 用户在初始场景（splash）点击"设置"按钮
- **THEN** 设置面板显示

#### Scenario: 战局暂停面板打开设置
- **WHEN** 用户在战局暂停面板点击"设置"按钮
- **THEN** 设置面板显示

### Requirement: ESC 关闭可见的设置面板
设置面板可见时，用户按 ESC（项目自定义 action）SHALL 隐藏面板，且本次 ESC 按压 SHALL 不再触发其他 ESC 行为（如战局的暂停切换）。

#### Scenario: 初始场景 ESC 关闭
- **WHEN** 初始场景中设置面板可见，用户按 ESC
- **THEN** 面板隐藏

#### Scenario: 初始场景面板隐藏时 ESC 无动作
- **WHEN** 初始场景中设置面板不可见，用户按 ESC
- **THEN** 面板保持隐藏，且不产生其他副作用（初始场景无暂停语义）

#### Scenario: 战局未暂停时 ESC 只关面板
- **WHEN** 战局场景未暂停且设置面板可见，用户按 ESC
- **THEN** 面板隐藏，且游戏不进入暂停

#### Scenario: 战局暂停态 ESC 关面板不解除暂停
- **WHEN** 战局场景已暂停（暂停菜单打开）且设置面板可见，用户按 ESC
- **THEN** 面板隐藏，且游戏保持暂停状态

### Requirement: 关闭动作统一事件出口
所有关闭设置面板的动作（面板内 X 按钮、ESC 快捷键、战局暂停面板触发的关闭）SHALL 经由同一 EventBus `setting_ui` 事件的 `hide` 操作触发，使下游监听者能以单一入口观察到面板关闭。

#### Scenario: X 按钮关闭走统一事件
- **WHEN** 用户点击面板右上角关闭按钮
- **THEN** 面板隐藏，且 EventBus `setting_ui` 的 `hide` 事件被发出（监听者可观察到）

#### Scenario: ESC 关闭走统一事件
- **WHEN** 面板可见时用户按 ESC
- **THEN** 面板隐藏，且 EventBus `setting_ui` 的 `hide` 事件被发出

#### Scenario: 战局暂停面板路径关闭走统一事件
- **WHEN** 战局暂停面板逻辑对可见的设置面板触发关闭
- **THEN** 面板隐藏，且 EventBus `setting_ui` 的 `hide` 事件被发出
