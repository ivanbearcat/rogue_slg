# Proposal: add-telemetry-jsonl-recording

## Why

游戏 roguelike 数值平衡(关卡难度、金币经济、buff/金币技能强度)目前只能靠手玩和直觉判断。需要在本地持久化记录玩家每一关的用时、得分、金币、buff、金币技能等数据,形成可集中分析的事实来源,为后续调平衡和网络上报打底。

## What Changes

- 新增 `Telemetry` autoload,以**事件流 JSONL**(每事件一行)方式将战局数据落盘到 `user://telemetry/`,每局一个文件
- 记录的事件:`run_start`、`stage_start`、`stage_clear`、`shop_tx`(商店交易)、`buff_acquired`、`coin_skill_used`、`potion_used`、`run_end`(fail/win)
- 每条记录只引用配置 id(`buff_id`/`coin_skill_id`/`stage_num`),不存名称与数值明细,配 `schema_ver` 保证后续字段演进不破坏历史数据
- 在现有收口函数处补充少量 `EventBus.event_emit(...)` 埋点(遵循项目既有 EventBus 模式):选人确认、过关判定、失败判定、胜利分支、商店购买/刷新、金币技能使用、血瓶使用
- 通过 `game_exit`/NOTIFICATION_WM_CLOSE 等退出时机保证 flush 完整
- **不做**:网络上传(留待后续 change)、玩家账号体系、服务端

## Capabilities

### New Capabilities
- `telemetry-jsonl`: 战局数据的本地 JSONL 事件流记录——埋点事件、记录 schema、落盘格式与位置、崩溃安全(逐行 append)、数据完整性(每局必有 run_start 与 run_end)。

### Modified Capabilities

(无——openspec/specs/ 目前为空,不存在既有能力)

## Impact

- **新增文件**:`scripts/autoload/telemetry.gd`(记录器)、`scripts/telemetry/telemetry_schema.gd`(schema 版本与字段常量,若实现需要)
- **修改文件**(埋点,均为 1-3 行的 emit 调用):
  - `scripts/ui/hero_select.gd` — `run_start`
  - `scripts/game_manager.gd` — `stage_start`(关卡1)、`stage_clear`、`run_end`(失败/胜利)、`stage_start`(后续关)、商店与血瓶埋点
  - `scripts/coin_skill_system.gd` — `coin_skill_used`
- **project.godot**:autoload 列表追加 `Telemetry`(置于 EventBus 之后)
- **风险**:埋点函数均为 await-heavy 的关键流程,emit 为同步非阻塞调用,不改变既有控制流;落盘失败(磁盘满/权限)需静默降级,不影响游戏
