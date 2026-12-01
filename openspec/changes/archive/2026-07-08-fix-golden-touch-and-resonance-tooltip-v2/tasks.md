## 1. 黄金之手逻辑分离（方案A）

- [x] 1.1 在 `scripts/buff/buff.gd` 基类新增 `process_stage_clear()` 虚方法，默认 `pass`（与 `process_buff()` / `clear_buff()` 模式一致）
- [x] 1.2 在 `scripts/buff/golden_touch_buff.gd` 将 `/10` 结算逻辑从 `process_buff()` 移到 `process_stage_clear()`，`process_buff()` 恢复为空 `pass`
- [x] 1.3 在 `scripts/game_manager.gd` 的 `_on_stage_clear_button_pressed()` 中将 `await inst.process_buff()` 改为 `await inst.process_stage_clear()`
- [x] 1.4 验证 `process_buff()` 为空后，post_attack 管线调用不再触发金币增加
- [x] 1.5 验证关卡结束时 `process_stage_clear()` 被正确调用，金币按 /10 增加

## 2. 共鸣链叠层文案格式改进

- [x] 2.1 在 `scripts/buff/resonance_chain_buff.gd` 的 `_get_tooltip_extra()` 中，将层数计算从 `int(chain_multiplier / 0.01)` 改为 `int(chain_multiplier / 0.10)`
- [x] 2.2 新增百分比变量 `m := int(chain_multiplier * 100)`，格式改为 `当前叠层：%d层（+%d%%）`（全角括号、加号）
- [x] 2.3 验证 chain_multiplier=0.0 时返回 "0层（+0%）"，0.10 时返回 "1层（+10%）"，0.30 时返回 "3层（+30%）"

## 3. 共鸣霸主共振行格式与可见性改进

- [x] 3.1 在 `scripts/tooltip_formatter.gd` 的 `format_buff()` 中，去掉共振行条件中的 `and BuffSystem.resonance_ramp > 0`（共鸣系≥4时总是显示）
- [x] 3.2 将共振行层数计算保持 `int(resonance_ramp / 0.01)`，新增百分比 `int(resonance_ramp * 100)`
- [x] 3.3 将共振行格式改为 `共鸣霸主·当前共振：%d层（+%d%%）`（加"共鸣霸主·"前缀、全角括号、加号）
- [x] 3.4 验证共鸣系≥4且ramp=0时显示 "共鸣霸主·当前共振：0层（+0%）"（不再隐藏）
- [x] 3.5 验证共鸣系≥4且ramp=0.05时显示 "共鸣霸主·当前共振：5层（+5%）"
- [x] 3.6 验证共鸣系<4时仍不显示共振行
- [x] 3.7 验证 resonance_chain 的叠层行（"当前叠层：3层（+30%）"）与共鸣霸主共振行（"共鸣霸主·当前共振：5层（+5%）"）能并存于同一 tooltip

## 4. 回归验证

- [x] 4.1 启动游戏，购买黄金之手，回合结束时确认不再加金币（process_buff为空）
- [x] 4.2 关卡结束时确认金币按 /10 增加，飘字正常显示
- [x] 4.3 购买共鸣链，触发同色类骰型后hover其图标，确认显示 "当前叠层：1层（+10%）"
- [x] 4.4 购买4个resonance系buff激活共鸣霸主，hover任一共鸣系buff，确认显示 "共鸣霸主·当前共振：N层（+M%）"
- [x] 4.5 共鸣霸主激活但尚未产生正向得分时，hover共鸣系buff确认显示 "共鸣霸主·当前共振：0层（+0%）"（不再隐藏）
- [x] 4.6 hover resonance_chain图标，确认同时显示 "当前叠层" 行和 "共鸣霸主·当前共振" 行
