# Design: 重做掉落骰子选择界面（对齐升级卡牌选择场景）

## Context

掉落骰子选择界面现状（`scenes/drop_selection_ui.tscn` + `scripts/ui/drop_selection_ui.gd`）：
- 400x160 居中小 Panel，`pixel_cn_label_settings` 小字体标题
- 选项为 48x48 普通 `Button`（icon + expand_icon），无悬浮反馈
- 无隐藏按钮；不暂停游戏，仅靠 `public_lock_array` 轮询阻塞调用方协程

参照模板——升级卡牌选择界面（`main.tscn` 内 `level_up_ui`，CanvasLayer）：
- 全屏 `Panel`（StyleBoxFlat 黑 alpha 0.94）
- 标题 Label：`30_fv21b` 字体、36 号、黑描边 12（SubResource `LabelSettings_2f3dj`）
- 3 个 `TextureButton`（200 宽），悬浮弹性放大 1.1（TRANS_BACK/EASE_OUT 0.18s）、z_index 置顶、pivot 中心缩放；移出 TRANS_BACK/EASE_IN 0.15s 弹回
- `hide_level_up_ui_button`：eye2（显示态）/eye（隐藏态）图标切换，隐藏除自身外全部内容
- `process_mode = 2`（PROCESS_MODE_ALWAYS），`get_tree().paused` 暂停期间交互正常

调用方（零改动约束）：
- `skill_system.gd` `_show_drop_selection()`：>1 个骰子时 append 锁 `drop_selection` → `setup(dropped_dice)` → 轮询等待锁释放 → 读 meta `drop_selection_result`
- `game_manager.gd` 跳过回合流程：同样的锁 + meta 模式

## Goals / Non-Goals

**Goals**
- 视觉与交互完全对齐卡牌选择场景：全屏布局、标题字体、悬浮弹性放大、eye 隐藏按钮
- 选择期间暂停游戏树，交互（悬浮/点击/eye）在暂停期间可用
- 保持 `setup()` / meta / lock 的对外协议不变，调用方零改动

**Non-Goals**
- 不改动升级卡牌选择界面本身
- 不改动掉落数量判定逻辑（何时弹出/单骰子直放）
- 不给骰子选项套卡面（方案 A：裸骰子图标）
- 不引入新的资源或依赖

## Decisions

### D1: 迁移为 CanvasLayer，对齐卡牌界面结构
原方案为保留 Control + show/hide（改动面最小），实现后经用户确认改为 **CanvasLayer**，与 `level_up_ui` 结构完全一致：CanvasLayer 根节点 + 全屏 ColorRect 遮罩 + 居中标题 + 选项行 + eye 按钮。理由：彻底规避 Control 被其他 CanvasLayer（如 tooltip）盖住的 z 顺序风险，且与卡牌界面层级行为统一。CanvasLayer 的 `visible` 属性同样支持 show/hide 控制，调用方接口不变。

### D2: 暂停实现——镜像升级界面模式
- 弹出时 `get_tree().paused = true`，选择完成时 `paused = false`
- `drop_selection_ui` 根节点设置 `process_mode = PROCESS_MODE_ALWAYS`，保证暂停期间悬浮动画与按钮可交互
- 调用方轮询协程（`while "drop_selection" in Current.public_lock_array: await Tools.time_sleep(0.05)`）运行在 `skill_system`/`game_manager` 节点上，其 process_mode 不受影响（升级界面同样在暂停下等待，模式已验证）

### D3: 悬浮缩放逻辑——直接移植卡牌的三个函数
`_on_level_up_card_mouse_entered/_exited/_kill_card_hover_tween` 的参数原样移植（1.1 倍、0.18s TRANS_BACK EASE_OUT 进 / 0.15s TRANS_BACK EASE_IN 出、pivot_offset = size/2、z_index 1/0、meta 存 tween 防叠加）。骰子选项为代码动态创建（数量不定），在 `setup()` 创建按钮时连接这两个信号。

### D4: 骰子选项节点类型——TextureButton + ignore_texture_size
选项用 `TextureButton`，`texture_normal = dice_<color>_<point>.tres`（AtlasTexture），`ignore_texture_size = true` + `custom_minimum_size = Vector2(96, 96)` + `stretch_mode = 5`（KEEP_ASPECT_CENTERED）。子节点（如有）`mouse_filter = MOUSE_FILTER_IGNORE` 保证点击穿透（对齐卡牌场景的穿透要求）。tooltip 保留 `TooltipManager.set_tooltip` 现有 BBCode 格式。

### D5: eye 按钮——复用卡牌界面的状态变量模式
- 图标常量：`SHOW_ICON = preload("eye2.png")`、`HIDE_ICON = preload("eye.png")`
- 状态用 `_hidden: bool` 变量驱动，切换时遍历隐藏/显示除按钮自身外的内容（本界面结构简单：遮罩+面板整体 hide/show，按钮独立于面板）
- 初始为显示态（eye2）。注意：eye 隐藏内容**不解锁、不结束选择**，玩家必须选一个骰子（与升级界面"隐藏只是偷看"语义一致；锁未释放则调用方协程继续等待，安全）

### D6: 布局参数
对齐 `level_up_ui`：
- 全屏 ColorRect 遮罩黑 alpha ~0.9（升级界面 Panel 是 0.94 的 StyleBoxFlat；用 ColorRect 简化）
- 标题居中、字体 `30_fv21b`（`res://fonts/` 下的字体资源，与升级界面同一 .ttf/.fnt 引用）、36 号、描边 12 黑
- 选项 HBoxContainer 水平垂直居中，separation 40（骰子 96px 比 200px 卡窄，间距相应放大）
- eye 按钮底部居中，40x31（与升级界面按钮实际尺寸一致）

字体具体引用路径（`30_fv21b` 是 main.tscn 的 ext_resource id）在实现期从 main.tscn 头部查得后写入 drop_selection_ui.tscn 的 ext_resource。

## Risks / Trade-offs

- [轮询协程与暂停的交互] `Tools.time_sleep` 若基于 `SceneTreeTimer`（默认 `process_always = false`）会在暂停期间停止计时，调用方协程饿死。**缓解**：升级界面流程同样依赖暂停 + 轮询（`game_manager` process_mode 未特判仍正常工作），实现期先确认 `Tools.time_sleep` 的实现（若 `create_timer(x, true)` 即 process_always=true 则安全）；集成测试覆盖"暂停下锁能释放"场景。
- [CanvasLayer 层级顺序] 多个 CanvasLayer 的绘制顺序按 layer 值与节点序决定。**缓解**：drop_selection_ui 在 main.tscn 中位于 level_up_ui 之后实例化，默认顺序更高；实现期目测验证遮罩覆盖。
- [动态创建按钮的 hover 残留] 连续两次弹出（同回合多次掉落）可能残留上一轮 scale。**缓解**：`setup()` 内重置 scale = ONE（对齐卡牌 `_set_level_up_card` 尾部的重置逻辑）。
- [暂停遗漏恢复] 玩家点击后 unpause；若未来新增"关闭面板不选择"的路径（当前没有），可能漏 unpause。**缓解**：unpause 与锁释放放在同一收尾函数中，spec 场景绑定两者。

## Migration Plan

单次提交完成场景 + 脚本 + 测试重做，无数据迁移。回滚 = revert 该提交。调用方零改动保证回滚后接口仍完整。

## Open Questions

（无——方案 A、暂停行为、保留 tooltip、eye 行为均已在探索期与用户确认。）
