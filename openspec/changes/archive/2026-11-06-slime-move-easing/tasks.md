## 1. 移动核心改造(scripts/slime_small.gd)

- [x] 1.1 新增常量 `MOVE_SPEED := 40.0` 与 `var _move_tween: Tween`,将 `target_position` 改为带 setter 的属性(setter 内显式存回 backing 字段,非零值时启动移动);验证:脚本无解析错误
- [x] 1.2 新增 `_start_move_tween(to)`:kill 旧 Tween、按 `distance_to / MOVE_SPEED` 计算时长(下限 0.001)、`TRANS_SINE` + `EASE_OUT` 插值 position、连接 `finished` 回调;验证:语法与连接正确
- [x] 1.3 新增 `_on_move_finished()`:置空 `target_position` 并调用 `game_manager.reset_astar_solid()`;删除原 `_process` 移动逻辑;验证:函数内无遗漏的原到达逻辑

## 2. 验证(对应 delta spec 场景)

- [x] 2.1 正常移动一格:敌人回合观察史莱姆移动,缓出、约 0.4s/格、到达后寻路障碍正常重置(下一回合 AI 不会走到已占用格)
- [x] 2.2 移动途中被击退重定向:平滑转向新目标完成,旧目标不触发到达处理
- [x] 2.3 同时移动语义保持:整群史莱姆同时起步,回合流程在全部到达后才继续;四种颜色变体表现一致
- [x] 2.4 边界:对已在其目标位置的史莱姆重复赋值目标,无报错无异常跳动
