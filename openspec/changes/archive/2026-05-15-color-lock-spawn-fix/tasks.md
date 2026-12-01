## 1. 修改 color_lock_buff.gd

- [x] 1.1 重写 process_buff() 为空操作（pass）
- [x] 1.2 删除 set_buff() 中的 _target_color 变量和颜色映射逻辑（不再需要）
- [x] 1.3 保留 set_buff() 中的 buff_texture 注册逻辑

## 2. 修改 _pre_create_slime()

- [x] 2.1 在 _pre_create_slime() 的出生列表生成后，添加颜色锁定检查逻辑
- [x] 2.2 遍历 BuffSystem.pre_enemy_turn_buff_always 和 BuffSystem.pre_enemy_turn_buff_stage，收集所有 color_lock_buff 的目标颜色
- [x] 2.3 对于每个需要保证的颜色，检查出生列表中是否已有该颜色，如果没有则替换一个出生条目为目标颜色场景

## 3. 更新 buff.json tooltip

- [x] 3.1 将 green_lock tooltip 从"保证场上至少有1个绿色史莱姆"改为"下次出生的史莱姆中保证有绿色"
- [x] 3.2 将 red_lock tooltip 从"保证场上至少有1个红色史莱姆"改为"下次出生的史莱姆中保证有红色"
- [x] 3.3 将 blue_lock tooltip 从"保证场上至少有1个蓝色史莱姆"改为"下次出生的史莱姆中保证有蓝色"
- [x] 3.4 将 yellow_lock tooltip 从"保证场上至少有1个黄色史莱姆"改为"下次出生的史莱姆中保证有黄色"

## 4. 验证

- [x] 4.1 运行游戏，购买绿色锁定buff，验证出生的史莱姆中包含绿色
- [x] 4.2 杀掉所有绿色史莱姆，验证下一回合出生中会补绿色
- [x] 4.3 购买多个颜色锁定，验证多个颜色同时保证