## 1. 场景重做

- [x] 1.1 重做 `scenes/drop_selection_ui.tscn`：全屏遮罩 ColorRect（黑 ~0.9）+ 居中标题（`30_fv21b` 字体、36 号、黑描边 12，从 main.tscn 查得字体路径）+ 居中选项 HBoxContainer + 底部 eye TextureButton（eye2 初始图标），根节点 process_mode = ALWAYS；验证：场景在 Godot 编辑器中可打开无报错，节点结构齐全
- [x] 1.2 重写 `scripts/ui/drop_selection_ui.gd`：`setup()` 创建 96x96 TextureButton 选项（ignore_texture_size、stretch_mode=5、`dice_<color>_<point>.tres`、保留 TooltipManager BBCode tooltip、scale 重置为 ONE），连接悬浮信号；移植悬浮弹性缩放三函数（1.1 倍 TRANS_BACK 0.18s 进 / 0.15s 出、pivot 中心、z_index 1/0、meta tween 防叠加）；子节点 mouse_filter = IGNORE；验证：脚本加载无解析错误（`godot --headless --check-only` 或 LSP 诊断）

## 2. 交互与暂停

- [x] 2.1 eye 按钮逻辑：SHOW/HIDE 图标常量 preload（eye2/eye）、`_hidden` 状态变量驱动切换、隐藏/显示除按钮自身外内容（遮罩+标题+选项行），隐藏不结束选择不解锁；验证：点击 eye 图标切换且内容隐藏/恢复，锁 `drop_selection` 仍在
- [x] 2.2 暂停收尾：`setup()` 时 `get_tree().paused = true`；`_on_dice_selected` 收尾中写 meta、erase 锁、`visible = false`、`get_tree().paused = false` 四步在同一函数完成；暂停期间悬浮/点击可交互（process_mode ALWAYS）；验证：代码走查 + 集成测试覆盖

## 3. 测试

- [x] 3.1 新建 `test/scripts/scene/drop_selection_ui_test.gd`（参照 `level_up_card_select_test.gd`）：构造 2+ 骰子调用 `setup()`，断言 paused=true、悬浮缩放 ~1.1 且布局顺序不变、移出弹回、点击后 unpause + 界面隐藏 + 锁释放 + meta 落盘到 drop_slot_dice（通过 skill_system 的等待协程或直接模拟锁流程）、eye 切换；验证：`godot --headless` 运行测试脚本输出 ALL_PASS
- [x] 3.2 回归验证真实调用链：skill_system 攻击掉落流程与 game_manager 跳过回合流程在暂停下能正常等锁并恢复（协程不被暂停饿死，确认 `Tools.time_sleep` 基于可运行的计时器）；验证：headless 跑一次含掉落选择的流程或单测模拟，确认 `drop_slot_dice` 写入正确且游戏恢复运行

## 4. 收尾

- [x] 4.1 手动目测：运行游戏触发 2+ 骰子掉落，确认全屏布局、标题字体与卡牌场景一致、悬浮放大手感一致、eye 可用、tooltip 正常；验证：截图或人工确认记录
