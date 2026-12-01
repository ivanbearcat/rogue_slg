## Why

领主BUFF激活时会在overlord_container中新增一个TextureRect图标，但用户无法直观看出哪些普通BUFF被领主增强。此外，tooltip中的领主成员数量在创建时写死，购买新BUFF后旧BUFF的tooltip不会更新（如第1个BUFF永远显示"1/4"）。overlord_row也占用了额外的UI空间但信息量有限。

## What Changes

- **BREAKING**: 删除overlord_row和overlord_container，领主激活不再创建独立的TextureRect图标
- 6个overlord_xxx_buff.gd的set_buff()不再创建UI，只做逻辑注册（×1.5乘法逻辑不变）
- 同族BUFF≥4时，所有已激活的同族BUFF图标边框显示家族颜色的脉冲动画
- 同族BUFF<4时，边框无动画（普通状态）
- tooltip中的领主进度行改为动态生成，每次鼠标悬停时实时查询family_count
- 购买新BUFF后，同族已有BUFF的边框状态同步更新（3/4→4/4时激活脉冲）
- 修复game_manager.gd第1010行遍历buff_container.get_children()读取buff_meta的bug

## Capabilities

### New Capabilities
- `overlord-pulse-border`: 同族BUFF≥4时，在所有同族BUFF图标上显示家族颜色脉冲边框动画；同族新增/移除BUFF时同步更新边框状态
- `dynamic-buff-tooltip`: BUFF的tooltip在鼠标悬停时动态生成领主进度信息，而非创建时缓存

### Modified Capabilities

## Impact

- 6个overlord_xxx_buff.gd：set_buff()不再创建TextureRect，不再引用overlord_container
- game_manager.gd：删除overlord_container引用，_check_overlord_auto_activate()改为触发边框刷新，修复第1010行buff_meta遍历bug
- buff.gd：buff_texture节点需要反向持有buff_meta引用（通过set_meta()）
- buff_texture.tscn：可能需要添加边框子节点（PanelContainer/StyleBoxFlat）
- rich_tooltip.gd：tooltip改为动态生成，需要能访问buff_meta
- tooltip_formatter.gd：format_buff()调用方式可能需要调整
- main.tscn：删除overlord_row和overlord_container节点
