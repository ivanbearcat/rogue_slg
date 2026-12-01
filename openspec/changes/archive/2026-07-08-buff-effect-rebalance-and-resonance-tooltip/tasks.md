## 1. BuffSystem 基础设施

- [x] 1.1 在 `scripts/autoload/buff_system.gd` 新增 `get_buff_instance(buff_id: String) -> Buff` 方法，遍历所有时序返回首个匹配 buff_id 的实例（复用 is_buff_registered 的遍历模式，返回实例而非 bool）
- [x] 1.2 验证 get_buff_instance 在 golden_touch 未注册时返回 null，注册时返回有效实例

## 2. 黄金之手逻辑归位

- [x] 2.1 在 `scripts/buff/golden_touch_buff.gd` 的 `process_buff()` 中实现 /10 结算逻辑：`golden_touch_add = int(Current.total_coins / 10)`，若 >0 则增加金币、创建飘字效果(float_number_effect, "yellow")、await Tools.time_sleep(1)
- [x] 2.2 移除 `scripts/game_manager.gd` 的 `_on_stage_clear_button_pressed()` 中 line 1846-1852 的硬编码 /3 逻辑，替换为：`if BuffSystem.is_buff_registered("golden_touch"): var inst = BuffSystem.get_buff_instance("golden_touch"); if inst: await inst.process_buff()`
- [x] 2.3 确认委托调用使用 `await`，保持关卡切换在飘字完成后才继续的阻塞语义

## 3. 金元帝国倍率下调

- [x] 3.1 在 `scripts/buff/gold_empire_buff.gd` 将 `process_buff()` 中的 `* 0.10` 改为 `* 0.01`
- [x] 3.2 确认 gold_empire 的注释同步更新为"1%加成"

## 4. OVERLORD_EFFECTS 字典修正

- [x] 4.1 在 `scripts/tooltip_formatter.gd` 的 `OVERLORD_EFFECTS` 字典中修正 coin 项为："铸币系≥4时激活，每有5个金币，击杀获得1%的得分加成"
- [x] 4.2 修正 hunt 项为："猎杀系≥4时激活，猎杀系累积得分额外+50%"
- [x] 4.3 修正 swift 项为："疾风系≥4时激活，能量上限+1，攻击时本回合每移动过1格+5%得分"
- [x] 4.4 修正 evolution 项为："进化系≥4时激活，每回合随机1个点数基础分+1，随机1个骰型倍率+1%"
- [x] 4.5 确认 swarm / desperation / vitality / resonance 四项无需改动（已与代码一致）

## 5. buff.json 配置同步

- [x] 5.1 将 `config/buff.json` 中 golden_touch 的 `buff_tooltip` 改为 "关卡结束时，每有10个金币，金币+1"
- [x] 5.2 将 `config/buff.json` 中 gold_empire 的 `buff_tooltip` 改为 "coin系≥4时激活，每有5个金币，击杀获得1%的得分加成"

## 6. 共鸣链 tooltip 叠层显示

- [x] 6.1 在 `scripts/buff/resonance_chain_buff.gd` 覆写 `_get_tooltip_extra()` 方法，实时读取 `chain_multiplier`，返回 `\n[color=#42A5F5]当前叠层：N层(N%)[/color]`，其中 N = int(chain_multiplier / 0.01)
- [x] 6.2 验证 chain_multiplier 为 0.0 时返回 "0层(0%)"，为 0.30 时返回 "30层(30%)"
- [x] 6.3 确认 resonance_chain 的 set_buff() 中 set_rich_tooltip 调用保持传入 _get_tooltip_extra() 作为 fallback（与 color_brand 模式一致）

## 7. 共鸣霸主共振行集中处理

- [x] 7.1 在 `scripts/tooltip_formatter.gd` 的 `format_buff()` 中，在"领主进度提示"段（line 99-108）之后新增一段：当 `family == "resonance"` 且 `BuffSystem.get_family_count("resonance") >= 4` 且 `BuffSystem.resonance_ramp > 0` 时，追加 `\n💡 [color=#42A5F5]当前共振：N层(N%)[/color]`，其中 N = int(resonance_ramp / 0.01)
- [x] 7.2 验证共鸣系<4或ramp==0时不显示共振行（避免无意义的"0层(0%)"）
- [x] 7.3 验证 resonance_chain 的实例级叠层行与集中追加的共振行能并存于同一 tooltip

## 8. 回归验证

- [x] 8.1 启动游戏，购买黄金之手，关卡结束时确认金币按 /10 增加（如20金币→+2），飘字正常显示
- [x] 8.2 购买4个coin系buff激活金元帝国，确认击杀加成为1%（非10%）
- [x] 8.3 hover任一coin系非领主buff，确认底部"领主进度提示"显示金元帝国效果为1%
- [x] 8.4 hover任一hunt系buff，确认领主进度提示显示"+50%"（非"+15%"）
- [x] 8.5 hover任一swift系buff，确认领主进度提示显示"能量上限+1，每格+5%"
- [x] 8.6 hover任一evolution系buff，确认领主进度提示显示"随机基础分+1，随机倍率+1%"
- [x] 8.7 购买共鸣链，触发同色类骰型后hover其图标，确认显示"当前叠层：N层(N%)"
- [x] 8.8 购买4个resonance系buff激活共鸣霸主，产生正向得分后hover任一共鸣系buff，确认显示"当前共振：N层(N%)"
- [x] 8.9 hover resonance_chain图标，确认同时显示"当前叠层"行和"当前共振"行
- [x] 8.10 确认未覆写 _get_tooltip_extra 的共鸣系buff（如 rainbow_surge）不显示实例级叠层行，但显示集中共振行
