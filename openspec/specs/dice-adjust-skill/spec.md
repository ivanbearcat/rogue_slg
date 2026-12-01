## ADDED Requirements

### Requirement: 骰子调整金币技能 (dice_adjust)
系统SHALL提供 dice_adjust 作为金币技能，替换原有的 dice_add_1 和 dice_sub_1。交互流程为：激活→选择目标骰子→弹出↑/↓按钮→选择方向→调整点数。价格2，商店价格4。

#### Scenario: 正常+1操作
- **WHEN** 玩家激活 dice_adjust 技能，点击一个骰子，然后点击▲按钮
- **THEN** 该骰子点数+1（6→1循环），技能按钮禁用，弹出面板关闭

#### Scenario: 正常-1操作
- **WHEN** 玩家激活 dice_adjust 技能，点击一个骰子，然后点击▼按钮
- **THEN** 该骰子点数-1（1→6循环），技能按钮禁用，弹出面板关闭

#### Scenario: 点数6循环为1
- **WHEN** 目标骰子当前点数为6，玩家点击▲按钮
- **THEN** 点数变为1

#### Scenario: 点数1循环为6
- **WHEN** 目标骰子当前点数为1，玩家点击▼按钮
- **THEN** 点数变为6

#### Scenario: 取消操作
- **WHEN** 玩家激活 dice_adjust 技能后，右键点击空白区域或按下ESC
- **THEN** 弹出面板关闭，技能按钮恢复可用，技能未消耗

#### Scenario: 选择无骰子位置
- **WHEN** 玩家激活 dice_adjust 技能后，点击没有史莱姆的格子
- **THEN** 无反应，技能不消耗，弹出面板不显示

#### Scenario: 金币不足
- **WHEN** 玩家金币<2，尝试激活 dice_adjust
- **THEN** 技能按钮不可激活或提示金币不足

### Requirement: 骰子调整弹出UI
系统SHALL在玩家选中目标骰子后，在目标位置附近弹出 dice_adjust_ui CanvasLayer，包含▲+1和▼-1两个按钮。

#### Scenario: 弹出位置
- **WHEN** 玩家选中目标骰子后
- **THEN** dice_adjust_ui 在选中史莱姆附近位置显示，包含2个按钮

#### Scenario: 暂停游戏
- **WHEN** dice_adjust_ui 显示时
- **THEN** 游戏SHALL暂停（get_tree().paused = true），与吹风技能 direction_ui 一致

#### Scenario: 点击后恢复
- **WHEN** 玩家点击▲或▼按钮完成操作
- **THEN** 游戏恢复运行，弹出面板关闭

#### Scenario: 取消后恢复
- **WHEN** 玩家取消操作
- **THEN** 游戏恢复运行，弹出面板关闭，技能不消耗
