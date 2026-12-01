## ADDED Requirements

### Requirement: Overlord icon flash animation on activation
领主BUFF图标首次出现时 SHALL 播放闪烁动画：scale从Vector2(0,0)到Vector2(1.2,1.2)再到Vector2(1,1)，同时modulate.a从0到1，总时长约0.5秒。使用Tween实现。

#### Scenario: Overlord icon appears with flash
- **WHEN** swarm_overlord领主BUFF自动注册，其set_buff()执行并将图标加入overlord_container
- **THEN** 图标 SHALL 播放Tween动画：
  - scale: Vector2(0,0) → Vector2(1.2,1.2)（0.25秒，ease_out）→ Vector2(1,1)（0.25秒，ease_in_out）
  - modulate.a: 0 → 1（0.3秒）
  - 总时长约0.5秒

#### Scenario: Normal buff icon no flash
- **WHEN** 非领主BUFF注册并加入buff_container
- **THEN** 图标 SHALL NOT 播放闪烁动画，保持原有行为