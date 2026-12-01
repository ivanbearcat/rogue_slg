## 1. 数据转换

- [x] 1.1 写一次性转换脚本（不入库），按映射规则生成新 card_level_up.json：card_textrue 按 card_id 第一段 -> normal/blue/purple/orange.png；icon_texture 按旧图类型段 -> res://images/ui_icon/<类型>.tres；删除 blue_all_add_risk、purple_frenzy、orange_full_boost 三条。验证：脚本输出 45 条（实际原表 48 条，proposal 估算 41 有误），逐条抽查底图/icon 路径，确认其余字段（card_name、card_description、card_effects、weight）与原值一致
- [x] 1.2 用脚本或 grep 验证 JSON：11 种 icon 路径全部指向 images/ui_icon/ 下已存在的 .tres（脚本内 File.Exists 断言），card_textrue 仅出现 4 种 png 路径，3 个被删 card_id 不出现
- [x] 1.3 删除临时脚本，确认 git 状态只剩 card_level_up.json 变更（工作区尚有先前 UI 改动的既有未提交变更：main.tscn、game_manager.gd、images、fonts——非本次会话引入；本次仅新增 card_level_up.json 修改）

## 2. 代码改动

- [x] 2.1 game_manager.gd _set_level_up_card()：新增 %card1_texture / %card2_texture / %card3_texture 的 @onready 引用（命名 card_1_icon/card_2_icon/card_3_icon，避免与现有局部变量 card_1_texture 撞名），并逐卡加载 icon_texture 后赋值 texture。验证：headless --check-only 解析通过（仅有 check-only 模式不加载 autoload 的 Current 环境性报错）；场景中 %card1/2/3_texture 节点存在且 unique_name_in_owner=true

## 3. 运行验证

- [x] 3.1 Godot 运行主场景，触发升级弹出卡牌选择界面，肉眼确认：白卡显示 normal.png 底图 + 对应类型 icon；蓝/紫/橙卡同规则；3 张卡 icon 均非空。验证：截图或 MCPRuntime 日志无 load 失败（GUI 验证已完成：真实 blueprint 流程 splash→hero_select→main 进入战斗，runtime 自绘 3 张白卡截图确认 normal.png 底图 + four/four/three icon 显示正常；300 轮重抽确认 blue.png/purple.png 底图与 duizi icon 路径正确；橙卡经强制填充渲染确认 orange.png 底图 + one.tres icon 显示正常；日志中无 card_textrue / icon_texture 相关 load 失败，仅有 coin.png、potion/turn_coin_label、soldier_icon.png 等先前 UI 改动的既有错误，与本次变更无关）
- [x] 3.2 抽卡多次（≥3 次升级）确认 none 卡不再出现，且抽卡循环不因删除条目报错（验证：headless 模拟 _set_level_up_card 权重抽卡循环 1000 轮，每次抽满 3 张、无卡死无报错，blue_all_add_risk / purple_frenzy / orange_full_boost 零次被抽中）
