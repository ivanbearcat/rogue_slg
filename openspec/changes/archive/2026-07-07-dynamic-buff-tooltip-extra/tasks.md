## 1. 基类:新增 `_get_tooltip_extra()` 虚方法

- [x] 1.1 在 `scripts/buff/buff.gd` 的 `clear_buff()` 之后新增 `func _get_tooltip_extra() -> String: return ""`,附一行注释说明"子类覆写以提供 hover 时动态追加的 BBCode 文本,默认空"
- [x] 1.2 用 `godot_validate_script` 校验 `buff.gd` 无语法错误,确认其余 51 个 buff 子类未覆写(不报错即默认行为不变)

## 2. 节点 meta:存储 buff 实例引用

- [x] 2.1 在 `scripts/game_manager.gd` `_set_buff()`(第 752–755 行)现有 `set_meta("buff_meta", ...)` 之后,对 `buff.buff_texture` 追加 `set_meta("buff_instance", buff)`,对 `buff.debuff_texture` 追加 `set_meta("buff_instance", buff)`(debuff 侧预留通道,本次不实现覆写)
- [x] 2.2 确认 `set_meta` 仅在 `buff.buff_texture`/`buff.debuff_texture` 非空时调用(现有 `if buff.buff_texture:` 守卫已覆盖,不重复加)

## 3. hover 重生成:透传 `_get_tooltip_extra()` 返回值

- [x] 3.1 在 `scripts/rich_tooltip.gd` `_on_mouse_entered()` 的 `if has_meta("buff_meta"):` 分支内,在调用 `format_buff(meta)` 前,先取 `var extra := ""`,若 `has_meta("buff_instance")` 则 `var inst = get_meta("buff_instance")`,`if is_instance_valid(inst): extra = inst._get_tooltip_extra()`
- [x] 3.2 将该分支的 `format_buff(meta)` 改为 `format_buff(meta, extra)`(debuff 分支 `format_debuff(meta)` 不变,因签名无 extra)
- [x] 3.3 用 `godot_validate_script` 校验 `rich_tooltip.gd` 无语法错误

## 4. color_brand:覆写 `_get_tooltip_extra()` 并调整 `_update_tooltip`

- [x] 4.1 在 `scripts/buff/color_brand_buff.gd` 新增 `func _get_tooltip_extra() -> String:`,复用现有 `COLOR_CN`/`COLOR_CODE` 映射,`branded_color != ""` 时返回 `"\n[color=%s]当前烙印：%s[/color]" % [code, cn]`,否则返回 `"\n[color=#888888]当前烙印：无[/color]"`(逻辑与现有 `_update_tooltip` 内 extra 构造一致,迁移而非重写)
- [x] 4.2 将现有 `_update_tooltip()` 改为调用 `_get_tooltip_extra()` 生成 extra(消除重复构造),保留 `set_rich_tooltip(format_buff(buff_meta, _get_tooltip_extra()))` 作为 fallback;保留 `set_buff()`/`process_buff()`/`clear_buff()` 三处对 `_update_tooltip()` 的调用(烙印变化瞬间准备好 `branded_color` 与 fallback 文本)
- [x] 4.3 用 `godot_validate_script` 校验 `color_brand_buff.gd` 无语法错误

## 5. 验证

- [x] 5.1 用 `godot_run_scene` 启动含 color_brand buff 的场景,`wait_for_runtime=true`,通过 `query_runtime_node` 或手动让 color_brand 获得一个烙印颜色,`godot_take_screenshot` 确认 hover tooltip 显示对应颜色的"当前烙印:{色}"行
- [x] 5.2 验证无烙印状态(未击杀或 `clear_buff` 后)hover 显示灰色"当前烙印:无"
- [x] 5.3 运行 `test/scripts/buff/test_resonance_buffs.gd` 中 color_brand 相关测试(经 `godot-ai_test_run` 或现有测试入口),确认加成逻辑未回归
- [x] 5.4 抽查一个普通带 family 的 buff(如任一 swarm 系)hover,确认 family count/overlord 进度仍实时显示(回归 `dynamic-buff-tooltip` 原有行为)
