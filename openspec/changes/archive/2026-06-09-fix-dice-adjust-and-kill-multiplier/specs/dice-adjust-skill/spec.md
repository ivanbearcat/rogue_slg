## MODIFIED Requirements

### Requirement: Dice adjust buttons must operate on the saved target slime
骰子+1/-1按钮 SHALL 使用在 `dice_adjust_clicked()` 时保存的史莱姆引用进行操作，而非依赖 `Current.slime` 全局状态。当UI弹出导致鼠标离开史莱姆区域时，`Current.slime` 可能被置空，但按钮操作仍 SHALL 正常生效。

#### Scenario: Add button pressed after mouse leaves slime area
- **WHEN** 玩家点击有骰子的格子弹出dice_adjust_ui，鼠标移出史莱姆Area2D导致 `Current.slime = null`，然后点击▲+1按钮
- **THEN** 骰子点数正常+1（6→1循环），技能消耗，面板关闭

#### Scenario: Subtract button pressed after mouse leaves slime area
- **WHEN** 玩家点击有骰子的格子弹出dice_adjust_ui，鼠标移出史莱姆Area2D导致 `Current.slime = null`，然后点击▼-1按钮
- **THEN** 骰子点数正常-1（1→6循环），技能消耗，面板关闭

#### Scenario: Cancel button clears saved target reference
- **WHEN** 玩家点击取消按钮关闭dice_adjust_ui
- **THEN** 保存的史莱姆引用被清除为 `null`，游戏暂停解除

### Requirement: Coin skill system saves target slime reference on dice_adjust_clicked
`coin_skill_system.gd` SHALL 在 `dice_adjust_clicked()` 执行时，将 `Current.slime` 保存到实例变量 `_dice_adjust_target`，并通过EventBus在 `dice_adjust_apply` 事件中传递该目标引用。

#### Scenario: Target slime saved when UI opens
- **WHEN** 玩家点击有骰子的格子触发 `dice_adjust_clicked()`
- **THEN** `_dice_adjust_target` 被设置为 `Current.slime` 的当前值，dice_adjust_ui弹出，游戏暂停

#### Scenario: Target reference passed through EventBus
- **WHEN** dice_adjust_apply事件被触发
- **THEN** EventBus参数包含 `["dice_adjust", _dice_adjust_target]`，game_manager回调可从中获取目标史莱姆

## ADDED Requirements

### Requirement: Game manager button callbacks use target parameter
`game_manager.gd` 的 `_on_dice_add_button_pressed()` 和 `_on_dice_sub_button_pressed()` SHALL 从EventBus参数中获取目标史莱姆引用，而非从 `Current.slime` 读取。

#### Scenario: Add button uses saved target
- **WHEN** ▲+1按钮被点击，EventBus传递了 `dice_adjust_apply` 事件及目标史莱姆参数
- **THEN** 函数使用传入的目标史莱姆而非 `Current.slime` 执行点数+1操作

#### Scenario: Subtract button uses saved target
- **WHEN** ▼-1按钮被点击，EventBus传递了 `dice_adjust_apply` 事件及目标史莱姆参数
- **THEN** 函数使用传入的目标史莱姆而非 `Current.slime` 执行点数-1操作