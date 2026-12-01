## 1. 数据层改造

- [x] 1.1 修改buff.json：6个领主条目移除buff_price字段，新增auto_activate: true
- [x] 1.2 验证buff.json格式正确，非领主条目不受影响

## 2. 核心逻辑改造

- [x] 2.1 buff_system.gd：_apply_overlord_multiplier()移除_is_overlord_registered()检查，仅保留family_count >= 4条件
- [x] 2.2 buff_system.gd：移除_is_overlord_registered()方法
- [x] 2.3 game_manager.gd：新增_check_overlord_auto_activate(buff_row)方法，检查同族BUFF数量并自动注册领主
- [x] 2.4 game_manager.gd：在_set_buff()末尾调用_check_overlord_auto_activate()
- [x] 2.5 game_manager.gd：_set_shop_buff()中过滤auto_activate条目，不出现在商店池中
- [x] 2.6 game_manager.gd：修改vitality领主回血×1.5检查（line 1306和1781），从_is_overlord_registered改为get_family_count >= 4

## 3. UI场景改造

- [x] 3.1 main.tscn：buff_ui内部重构为VBoxContainer，包含上方buff行和下方overlord行
- [x] 3.2 main.tscn：overlord行添加金色边框Panel和overlord_container(HFlowContainer)
- [x] 3.3 game_manager.gd：新增@onready var overlord_container引用

## 4. 领主BUFF脚本改造

- [x] 4.1 swarm_overlord_buff.gd：set_buff()中add_child目标改为overlord_container
- [x] 4.2 gold_empire_buff.gd：同上
- [x] 4.3 resonance_overlord_buff.gd：同上
- [x] 4.4 combo_overlord_buff.gd：同上
- [x] 4.5 desperation_overlord_buff.gd：同上
- [x] 4.6 vitality_overlord_buff.gd：同上

## 5. 领主激活动画

- [x] 5.1 6个overlord_buff.gd的set_buff()中新增闪烁Tween动画（scale 0→1.2→1 + modulate.a 0→1，0.5秒）

## 6. Tooltip改造

- [x] 6.1 tooltip_formatter.gd：format_buff()对有family的BUFF追加领主进度提示行（含当前X/4进度）
- [x] 6.2 tooltip_formatter.gd：format_buff()对领主BUFF追加"已激活 ✓"状态行
- [x] 6.3 领主进度提示：进度满时绿色高亮，未满时灰色

## 7. 测试更新

- [x] 7.1 更新test_buff_system.gd中领主乘法测试（移除_is_overlord_registered依赖）
- [x] 7.2 更新各家族领主测试文件（test_swarm_buffs.gd等）
- [x] 7.3 新增测试：_check_overlord_auto_activate()自动注册逻辑
- [x] 7.4 新增测试：商店过滤auto_activate条目