## 1. 配置变更

- [x] 1.1 在 `config/buff.json` 中将 mass_kill_heal 的 family 从 `"vitality,hunt"` 改为 `"vitality"`

## 2. 核心代码简化 — BuffSystem

- [x] 2.1 在 `scripts/autoload/buff_system.gd` 的 `get_family_count()` 中，删除 `buff.family.split(",")` 循环逻辑，改为 `if buff.family == family_name: count += 1`
- [x] 2.2 在 `scripts/autoload/buff_system.gd` 的 `_track_family_contribution()` 中，删除 `buff.family.split(",")` 循环逻辑，改为直接用 `buff.family` 累加到 `family_accumulation[buff.family]`

## 3. UI代码简化 — TooltipFormatter

- [x] 3.1 在 `scripts/tooltip_formatter.gd` 的 `format_buff()` 中，将家族行渲染从 `family.split(",")` 循环改为直接单族系渲染
- [x] 3.2 在 `scripts/tooltip_formatter.gd` 的 `format_buff()` 中，将领主进度提示从 `family.split(",")` 循环改为直接单族系查询

## 4. 测试代码同步

- [x] 4.1 在 `test/scripts/buff/mock_buff_system.gd` 中确认 `register_buff()` 的 family 计数逻辑无需修改（当前已是直接字符串比较，但因 mass_kill_heal 的 family 改为单值，需验证无误）
- [x] 4.2 在 `test/scripts/buff/buff_test_helper.gd` 中确认 family 计数逻辑无需修改

## 5. 规格文档更新

- [x] 5.1 更新 `openspec/specs/buff-family-config/spec.md`，将 mass_kill_heal 双系列场景替换为单系列 vitality 描述，删除双系列支持相关内容
