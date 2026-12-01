## 1. 资产格式转换

- [x] 1.1 用 ffmpeg（`-qscale:a 6`）把 `audio/sfx/` 下 12 个 wav（`level_up`、`stage_clear`、`match_xylophone_1`~`match_xylophone_10_MAX`）批量转 ogg，删除原 wav；验证：目录下 12 个新 ogg 存在、Godot 导入无报错（`.import` 生成、控制台无 warning），总大小从 ~2.7 MB 降至 ~300 KB 以内

## 2. 播放键注册

- [x] 2.1 在 `audio_manager.gd` 的 `SOUNDS` 字典注册 12 个键：`level_up`、`stage_clear`、`match_1` ~ `match_10`（指向转换后的 ogg）；验证：运行游戏无 "音效 key 不存在" 告警，既有键（attack/slime_die/coin 等）行为不变

## 3. 三组接线

- [x] 3.1 升级音效：在 `EffectManager.level_up_effect()` 演出开始处播放 `level_up`；验证：升级飘字上升动画同刻听到一声，选卡界面照常弹出不被阻塞（spec「升级飘字与音效同刻」「选卡流程不受音效影响」）
- [x] 3.2 过关音效（试听反馈修订）：在 `_do_stage_clear_effect()` 的纸面铺下动画开始处（`clear_stage_ui.show()` 之后、`top_to_bottom_effect` 之前）播放 `stage_clear`；验证：纸落下第一时间听到一声，全局暂停态下照常播完，三行打字机/金币滚动不被延后（spec「纸落下即响」「暂停态照常发声」「结算节奏不受影响」）
- [x] 3.3 种子音取消（试听反馈）：`skill_system.gd` 气球出生处改为不播音效（删除 match_1 种子接线）；验证：气球出生瞬间无声，音阶尚未开始（spec「气球出生无声」）
- [x] 3.4 正分音阶递增与入账收尾（试听反馈修订）：`_on_token_arrived` 中第 n 笔正向 token 播 `match_min(n, 9)`（第 9 笔起封顶第 9 阶）；`perform` 内气球飞入总分入账时刻（balloon_arrived）播 `match_10`（MAX）收尾；验证：一次攻击 3 枚正 token 依次听到 1、2、3 阶，>8 枚后全部播第 9 阶，气球入总分同刻一声 MAX（spec「正分逐阶递增」「音阶封顶」「入账收尾最高阶」）；连续两次攻击，第二次从第 1 阶重新计起（spec「音阶逐次攻击重置」）
- [x] 3.5 负分低八度：负向 token 到达时播 `match_1` 且 `base_pitch` 约 0.5、不触碰计数器；验证：负 token 到达听到低八度版，其后正向 token 仍按正分次序接续递增（spec「负分低八度不占号」）

## 4. 试听校准（观感定稿）

- [ ] 4.1 按 design「Open Questions」试听并定稿：负分 base_pitch（0.5~0.7 区间）、负 token 是否加 0.2s 去重窗口、`stage_clear` 按次音量；定稿值回写为常量并附注释（参照编排器"目测定稿"注释先例）

## 5. 回归验证

- [ ] 5.1 完整一局回归：attack 命中帧、slime_die 高潮帧、coin 滚动配音、按钮 hover/press/release、骰子波、转场、error 气泡等既有音效行为全部不变；升级→过关连续触发时三组新音效互不打架
- [x] 5.2 `openspec validate "sfx-levelup-stageclear-match"` 通过
