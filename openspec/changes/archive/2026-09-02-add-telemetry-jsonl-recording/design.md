# Design: add-telemetry-jsonl-recording

## Context

- 项目为 Godot 4.7 回合制 rogue SLG,一局(run)= 12 关(stage),战斗场景为 `main.tscn`,由 `game_manager.gd` 驱动;全局状态集中在 `Current` autoload(`count_stage / count_round / total_score / total_coins / player_hp / coin_skill_array_dict` 等)。
- 关卡切换**不重载场景**:过关后 `_on_stage_clear_button_pressed` 内完成加金币→商店→清场→下一关;`game_manager._ready` 只在从选人画面进入战局时执行一次。
- 项目已有动态信号总线 `EventBus`(`event_emit / subscribe`,信号名即字符串),BuffSystem、金币技能系统均以它解耦。
- buff 生命周期:ALWAYS(购买,跨关保留)/ STAGE / ELITE(过关时由 `clear_stage_buff` 事件清除);金币技能使用有唯一收口 `coin_skill_system._clicked_public_action()`。
- 数据源配置:`res://config/*.json`(stage_info / buff / coin_skill / debuff 等),记录中引用 id 即可在分析端还原含义。

## Goals / Non-Goals

**Goals:**
- 本地 JSONL 事件流落盘:每局一个文件,记录 run/关/商店/buff/金币技能/血瓶全过程
- 每条记录自包含公共信封(时间戳、schema_ver、device_id、run_id、stage、round),分析端无需游戏上下文
- 崩溃安全:逐行 append,已写行永不丢失;落盘失败静默降级不影响游戏
- 埋点最小侵入:只在既有收口函数加 1-3 行 emit,遵循 EventBus 模式

**Non-Goals:**
- 网络上传与服务端(后续独立 change,本设计只保证数据"可上传":逐行 JSON、自包含)
- 玩家账号/身份体系(device_id 为安装级匿名 id)
- 分析看板、SQL、报表
- 回放级细粒度事件(每回合每骰子)——只记关卡粒度 + 关键交易事件

## Decisions

### D1: 事件流 JSONL(每事件一行),而非"每关一行快照"
一行一个事件,行结构 `{envelope, event, payload}`。理由:
- 商店发生在两关之间("关"的边界含糊),事件流无边界歧义
- 上传时逐行 POST 天然批量化;坏一行不影响其他行
- 分析能力上限高(可回溯购买时序),快照只是它的时间聚合
备选"每关一个快照对象"被否:金币技能/buff 获取时机信息丢失,商店交易无归属。

### D2: 每局一个文件 `user://telemetry/run_<yyyyMMdd_HHmmss>_<runid8>.jsonl`
- 按局隔离:复制/删除/分析单局都简单;无需 offset 记账即可保证"上传过就不重传"(未来上传器按文件名记账)
- 逐行 `FileAccess.open(path, READ_WRITE)` → `seek_end` → `store_line` → `close`,即 append,无内存 buffer(低频事件,性能无碍;换来崩溃时最后几行也不丢)

### D3: Telemetry 作为 autoload,订阅 EventBus;埋点只 emit 最小 payload
- 新 autoload `Telemetry`(注册在 EventBus 之后),`_ready` 中 `EventBus.subscribe(...)` 全部埋点事件 + 现成的 `clear_stage_buff`
- 埋点 payload 只传 Current 查不到的字段(如 `buff_id`、`skill_id`、`price`);公共字段(stage/round/coins/hp/score)由 Telemetry 直接读 `Current` 标量,避免埋点处写长参数表
- Telemetry 内存累积本 run 的 buff 清单:`buff_acquired` 事件追加;订阅**现成的** `clear_stage_buff` 事件清掉其中 lifecycle 为 STAGE/ELITE 的 debuff——不遍历 BuffSystem.pipelines,零耦合
- 备选"Telemetry 轮询 Current 差异"被否:时序不可靠;备选"直接连接各节点信号"被否:与项目 EventBus 模式不一致

### D4: 埋点位置(全部为既有收口函数,均为同步 emit)

| 事件 | 挂点文件:函数 | payload |
|---|---|---|
| `run_start` | hero_select.gd `_on_confirm_pressed` | `["soldier"]` |
| `stage_start` | game_manager.gd `_ready` 尾部(第 1 关) | `[]` |
| `stage_start` | game_manager.gd `_on_stage_clear_button_pressed`(count_stage+1 且 target_score 设置后,`_pre_create_slime()` 前) | `[]` |
| `stage_clear` | game_manager.gd `_check_stage_clear` return true 前 | `[stage_add_coin, hp_add_coin, highest_dice_add_coin]` |
| `shop_tx` | game_manager.gd 三个 buff 购买按钮 / 金币技能购买按钮 / buff 刷新按钮 | `[tx_type, item_id, price]` |
| `buff_acquired` | game_manager.gd `_set_buff`(shop)、`_spawn_elite_slime`、`_spawn_boss_slime`(含固定与随机 curse)、`_set_stage_debuff` | `[id, source]` |
| `coin_skill_used` | coin_skill_system.gd `_clicked_public_action`(唯一收口,含替换后技能) | `[skill_id]` |
| `potion_used` | game_manager.gd `_on_potion_button_pressed` 成功分支 | `[]` |
| `run_end` | game_manager.gd `_pre_hero_turn_begin` 失败分支 / `_on_stage_clear_button_pressed` 胜利分支 | `["fail"]` / `["win"]` |

注意:失败分支目前仅 `get_tree().paused = true`,emit 放 print 之后;胜利分支同理。前提:**每个新 run 必经 hero_select 确认**(当前代码如此,run_start 埋点可靠)。

### D5: 记录 schema(schema_ver = 1)
信封(每行公共):`schema_ver, event, ts(unix 秒, float), device_id, run_id, stage(Current.count_stage), round(Current.count_round), coins(Current.total_coins), hp(Current.player_hp), score(Current.total_score)`

payload:
- `run_start`: `{hero, client_ver}`;`run_end`: `{result}`
- `stage_start`: `{target_score, level, exp, potions}`
- `stage_clear`: `{duration_sec, rounds_used, coins_earned:{stage,hp,highest_dice}, buffs:[{id,source,acquired_stage}], coin_skills_used:[{id,round}], potions_used}`
  (其中 buffs/coin_skills_used/potions_used 为 Telemetry 本关内存累积的明细)
- `shop_tx`: `{tx_type: "buff_buy"|"coin_skill_buy"|"refresh", item_id, price}`
- `buff_acquired`: `{id, source: "shop"|"elite"|"boss"|"stage"}`;`coin_skill_used`: `{id}`
- `potion_used`: `{}`

### D6: device_id 与 client_ver
- device_id:首次生成随机 hex(16 字节),`ConfigFile` 存 `user://telemetry/device.cfg`,后续读取
- client_ver:`ProjectSettings.get_setting("application/config/version", "dev")`,项目暂无版本号则记 "dev"

### D7: 失败静默降级
所有写盘经 `_safe_write`:捕获失败(磁盘满/权限)→ `push_warning` 一次 → 置 `_disabled = true` 后不再尝试,游戏零感知。不使用 assert/push_error 刷屏。

## Risks / Trade-offs

- [失败/胜利后无重开 UI,若未来加入"跳过选人直接重开"会漏 run_start] → 前提写入设计 D4;未来改动需同步该埋点(spec 中以 run 生命周期 requirement 约束)
- [Telemetry 依赖 Current 标量,菜单期 Current.game_manager 为 null] → 信封字段只读 Current 自身标量(与 game_manager 无关的属性),且埋点全部发生在战局内,菜单期无事件
- [同一技能重复 emit(如 buff 内部触发)] → `_clicked_public_action` 为玩家点击唯一收口,天然幂等;订阅侧按事件计数不 dedupe,保留真实次数
- [JSONL 单文件无限增长] → 每局一个文件,单局事件 < 数百行,可控;清理策略留给上传/归档 change
- [埋点在 await-heavy 流程中可能被遗忘(后续新分支)] → tasks 中列出"新增结算分支需补埋点"为验收项

## Open Questions

- 血瓶在过关前使用与商店期购买的区分:当前仅记使用事件,购买不单独记(potion 无购买入口,血瓶来源只有得分累计回血)——暂无需额外事件。
