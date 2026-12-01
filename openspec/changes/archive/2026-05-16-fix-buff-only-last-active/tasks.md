## 1. 修复`Current.last_slime_create_array`跨回合累积问题

- [x] 1.1 在`_create_slime()`函数阶段1（批量加入场景树）之前，添加`Current.last_slime_create_array = []`清空数组，确保该数组只包含当前回合生成的史莱姆
- [x] 1.2 验证`_apply_point_lock()`中`for enemy in Current.last_slime_create_array`循环现在只遍历当前回合的史莱姆

## 2. 验证修复效果

- [x] 2.1 启动游戏，购买多个点数锁定buff（如one_lock、two_lock、three_lock），验证每回合生成的史莱姆中分别有对应点数的骰子
- [x] 2.2 验证上一回合存活的史莱姆的骰子点数不被点数锁定buff修改
- [x] 2.3 验证颜色锁定buff（green_lock、red_lock等）仍然正常工作