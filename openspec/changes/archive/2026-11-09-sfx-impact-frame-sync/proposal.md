## Why

攻击结算的音效在 `skill_attack()` 开头（t≈0）立即播放，而英雄挥砍动画有前摇（skill_1 命中约在 t=0.4s），声音永远比动作提前，手感脱节；史莱姆死亡则完全没有音效（原调用点被注释且键名已失配）。需要把音效地从"结算逻辑驱动"改为"动画帧事件驱动"，让声音与画面卡点。

## What Changes

- **新增绑帧播放机制**：以 `AnimatedSprite2D.frame_changed` 信号 + 每脚本查找表（动画名 → {帧下标: 音效键}）实现帧事件，替代结算代码里的一次性 `play_sfx` 调用。
- **攻击音效**：从 `skill_system.gd` 结算入口移除，改为按动画名注册的英雄攻击动画命中帧触发——当前仅士兵 skill_1/skill_2 绑定 `play_sfx("attack")`（帧号待标定），skill_3（位移技）暂不绑（静默）；未来英雄即补表项，帧号与音效键各自独立。
- **史莱姆死亡音效**：在 `die` 动画高潮帧（帧 3，t=0.6s）触发 `play_sfx("slime_die")`，采用"档位3"处理并发：短窗口去重（0.05s）+ 音高随机（±0.15）；`skill_system.gd` 中被注释的死代码（含旧键名 "hit"）删除。
- **AudioManager 扩展**：`play_sfx` 增加可选参数（音高抖动、去重窗口），默认值保持现有行为；去重窗口到期自动恢复，播放器音高残留被清除。
- **信号连接沿用项目惯例**：`frame_changed` 在 tscn 中声明连接（与现有 `animation_finished` 同样方式），非代码 connect。

## Capabilities

### New Capabilities
- `impact-frame-sfx`: 动画帧事件驱动的音效播放——命中帧/死亡帧触发音效、并发去重、音高随机、查找表配置约定。

### Modified Capabilities

## Impact

- `scripts/autoload/audio_manager.gd`：`play_sfx` 签名扩展（默认参数向后兼容），新增去重记录字典。
- `scripts/hero.gd`：新增 `FRAME_SFX` 常量表与 `_on_animated_sprite_2d_frame_changed` 处理函数。
- `scenes/hero.tscn` 及 `scenes/slime_small*.tscn`（4 个）：新增 `frame_changed` tscn 连接。
- `scripts/slime_small.gd`：新增 die 帧表与帧处理函数（四色史莱姆共用，一处生效）。
- `scripts/skill_system.gd`：删除 66 行结算口播调用与 134-136 行注释死代码；`await 0.6` 保留（得分飘字节奏，职责不变）。
- 无新依赖、无数据格式变更、无存档兼容影响。
