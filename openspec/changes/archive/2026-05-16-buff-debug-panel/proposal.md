## Why

测试BUFF/DEBUFF效果时需要反复到商店刷新购买，流程繁琐且无法快速验证特定效果组合。需要一个调试面板，一键添加任意BUFF或DEBUFF，加速开发测试迭代。

## What Changes

- 在main场景根节点下新增一个CanvasLayer UI节点（buff_debug_panel），居中显示，半透明背景
- 面板内以GridContainer排列所有BUFF和DEBUFF的贴图按钮，按钮图片使用对应BUFF/DEBUFF的icon资源
- 点击按钮时，调用与商店购买相同的`_set_buff`逻辑，将对应BUFF/DEBUFF效果添加到游戏中（免费、无需金币）
- 面板默认可见，用户可手动隐藏（通过编辑器或代码设置visible=false）
- BUFF按钮和DEBUFF按钮分区显示，便于区分

## Capabilities

### New Capabilities
- `buff-debug-panel`: 调试面板UI，展示所有BUFF/DEBUFF按钮，点击即可添加对应效果

### Modified Capabilities
<!-- 无需修改现有spec -->

## Impact

- 新增1个场景文件（buff_debug_panel.tscn）和1个脚本（buff_debug_panel.gd）
- 修改main.tscn，在根节点下添加buff_debug_panel实例
- 依赖现有buff.json、debuff.json、boss_debuff.json配置数据
- 依赖现有BuffSystem autoload和game_manager的_set_buff方法
