## 1. Buff 基类能力（决定其余任务的前置）

- [x] 1.1 `scripts/buff/buff.gd` 新增 `_setup_overlord_icon()`：创建 `buff_texture` 实例、设 `buff_meta["buff_icon"]` 纹理、`add_child` 到 `game_manager.buff_container`、自盖 `buff_meta`/`buff_instance` meta、`set_rich_tooltip(TooltipFormatter.format_buff(buff_meta))`、以 `TooltipFormatter.FAMILY_COLORS[family]` 调用 `_start_pulse_border()`、随后未 await 地执行一次 `EffectManager.buff_pop_effect()`（入场庆祝）；入口幂等防重入。验证：headless 下对 mock overlord 调用不报错且 BUFF 栏出现图标（实施追加：常驻视觉经两轮用户反馈迭代——脉冲边框（占尺寸）→ 方形底板（观感差）→ 家族色轮廓呼吸光 `_start_outline_glow()` + `shaders/overlord_icon_glow.gdshader`，布局零占用）
- [x] 1.2 `scripts/buff/buff.gd` 新增 `flash_icon()`：`if buff_texture: EffectManager.buff_pop_effect(buff_texture)`。验证：调用即闪自身、无 texture 时不报错

## 2. 8 个霸主脚本接入

- [x] 2.1 `swarm_overlord_buff.gd`：`set_buff()` 调 `_setup_overlord_icon()`；删除 `process_buff()` 里的 `get_family_buffs` 同族闪烁循环、替换为 `flash_icon()`。验证：定位到 swirl（潮涌）霸主流程无循环残留
- [x] 2.2 `hunt_overlord_buff.gd`：同 2.1 模式接入 helper 与 `flash_icon()`。验证：hunt 霸主触发仅闪自身
- [x] 2.3 `resonance_overlord_buff.gd`：同上模式（保持 public_lock_array 逻辑不动）。验证：加分与锁窗行为不变
- [x] 2.4 `swift_overlord_buff.gd`：同上模式接入。验证：能量上限与移动加成逻辑不变
- [x] 2.5 `evolution_overlord_buff.gd`：同上模式接入（保留随机点数/倍率与飘字）。验证：回合触发仍生效、仅闪自身
- [x] 2.6 `gold_overlord_buff.gd`：`set_buff()` 接入 helper；`process_buff()` 在 `bonus > 0` 分支补 `flash_icon()`（该霸主首次获得触发闪光）。验证：coin 凑齐后图标出现且触发闪光
- [x] 2.7 `desperation_overlord_buff.gd`：`set_buff()` 在免死授予之外接入 helper（图标 + 脉冲边框；本脚本无触发闪）。验证：绝境凑齐后图标出现
- [x] 2.8 `vitality_overlord_buff.gd`：`set_buff()`（现为 pass）接入 helper。验证：生机凑齐后图标出现

## 3. game_manager 两处触发点

- [x] 3.1 `_check_stage_clear()` 生机分支：把"同族图标联动闪烁"改为 `BuffSystem.get_buff_instance("vitality_overlord").flash_icon()`。验证：过关时仅生机霸主图标闪
- [x] 3.2 `_pre_hero_turn_begin()` 免死分支：免死生效时补 `BuffSystem.get_buff_instance("desperation_overlord").flash_icon()`（保留原 print）。验证：免死救场时绝境霸主图标闪一次
- [x] 3.3 全库扫描确认 `get_family_buffs` 在 scripts/ 下仅剩查询类用途（无闪烁消费方）。验证：grep `get_family_buffs` + 逐处核对

## 4. 测试与运行验证

- [x] 4.1 `test/scripts/buff/integration_test_runner.gd` 6.3/6.4：翻转 `buff_texture == null` 断言为"霸主注册后有自身 texture"；闪烁计数用例从"跳过 null 的同族计数"改为"霸主仅闪自身"。验证：断言更新后语义与新 spec 一致
- [x] 4.2 `test/scripts/buff/test_swarm_buffs.gd` 同步闪烁相关用例（process_buff 系）。验证：headless 通过
- [x] 4.3 运行 headless 集成与单元套件：`godot --headless --path <project> res://test/scripts/buff/integration_test_scene.tscn` 与既有 buff 单测场景全绿。验证：0 failed
- [x] 4.4 手动冒烟（游戏内）：购买 4 个同族 → 霸主图标浮现在 BUFF 栏、家族色脉冲边框、入场亮闪一次；攻击 → 仅霸主图标闪（金元帝国同样验证）；生机家族过关 → 生机霸主图标闪；让绝境免死救场 → 绝境霸主图标闪；存档读档 → 图标仍在。验证：四项视觉行为符合 spec 场景

## 5. 收尾校验

- [x] 5.1 `openspec validate --change "overlord-icon-display" --strict` 通过。验证：validate 输出无 error
