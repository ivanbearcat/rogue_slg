## 1. buff_texture场景结构改造

- [x] 1.1 修改buff_texture.tscn：将根节点改为PanelContainer，TextureRect作为子节点，PanelContainer默认无边框（border_width_all=0）
- [x] 1.2 在rich_tooltip.gd（挂载在PanelContainer上）中增加脉冲边框控制方法：_start_pulse_border(color: Color)和_stop_pulse_border()，通过add_theme_stylebox_override访问PanelContainer的style

## 2. buff_meta元数据绑定

- [x] 2.1 修改buff.gd基类类型声明（PanelContainer），在game_manager._set_buff()中统一调用buff_texture.set_meta("buff_meta", buff_meta)存储元数据引用
- [x] 2.2 确认所有普通BUFF的set_buff()都执行了set_meta（通过_set_buff()统一设置，debuff_texture也同步设置）

## 3. tooltip动态刷新

- [x] 3.1 修改rich_tooltip.gd：_on_mouse_entered()改为每次悬停时调用TooltipFormatter.format_buff(get_meta("buff_meta"))动态生成tooltip，不再使用缓存的_rich_tooltip_text
- [x] 3.2 对于没有buff_meta的节点（非buff场景），保留原始的_rich_tooltip_text缓存机制作为fallback

## 4. 领主BUFF脚本简化

- [x] 4.1 修改swarm_overlord_buff.gd：set_buff()不再创建TextureRect，不再引用overlord_container，只做逻辑注册
- [x] 4.2 修改resonance_overlord_buff.gd：同上
- [x] 4.3 修改combo_overlord_buff.gd：同上
- [x] 4.4 修改desperation_overlord_buff.gd：同上
- [x] 4.5 修改vitality_overlord_buff.gd：同上
- [x] 4.6 修改gold_empire_buff.gd：同上

## 5. 边框状态同步机制

- [x] 5.1 在game_manager.gd中新增_refresh_family_buff_borders(family: String)方法：遍历buff_container子节点，通过get_meta("buff_meta")找到同族buff，根据family_count>=4决定启停脉冲边框
- [x] 5.2 修改game_manager._set_buff()：在_check_overlord_auto_activate()之后调用_refresh_family_buff_borders(buff_row["family"])
- [x] 5.3 修改game_manager._check_overlord_auto_activate()：领主激活后也触发边框刷新

## 6. 场景清理和bug修复

- [x] 6.1 删除main.tscn中的overlord_row节点（含overlord_container和StyleBoxFlat_overlord子资源）
- [x] 6.2 删除game_manager.gd中overlord_container的@onready声明
- [x] 6.3 修复game_manager.gd第1010行：将"buff_meta" in buff改为has_meta("buff_meta")，将buff.buff_meta改为buff.get_meta("buff_meta")

## 7. 验证

- [ ] 7.1 运行游戏，购买3个同族BUFF验证无边框，购买第4个验证脉冲边框激活
- [ ] 7.2 悬停已有BUFF验证tooltip动态更新（3/4→4/4）
- [ ] 7.3 验证多个家族同时激活时各自独立脉冲
- [ ] 7.4 验证领主×1.5乘法逻辑不受影响
- [ ] 7.5 运行已有单元测试确认无回归
