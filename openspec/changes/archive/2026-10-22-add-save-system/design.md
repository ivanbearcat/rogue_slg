# add-save-system — design

## Context

状态全部散在四层（动机与范围见 proposal）：

| 层 | 载体 | 备注 |
|----|------|------|
| run 级状态 | `Current` autoload（~80+ 变量，多数带 UI 副作用 setter） | `reset_run_state()` 是现成的状态清单基线 |
| 战局局部 | `game_manager`（商店三件套 `shop_buff_1/2/3`、`shop_buff_bought`、`_used_debuff_ids`、金币技能商店、`slime_create_num` 等） | 含随机产物 |
| 场景实体 | 英雄（`hero_grid_index`、`hero_movement`）、史莱姆（颜色/`dice_point`/`enemy_hp`/`is_elite`/`is_boss`/`gate_type`/`gate_count`/`enemy_grid_index`） | 节点不可序列化，必须展平成数据行 |
| buff 管线 | `BuffSystem.pipelines`（5 时序 × 4 生命周期）+ 实例本地状态 + `resonance_ramp` | spike 结论见 D5 |

回合制节奏提供了天然干净的快照点；`Current` 的 setter 大量触发演出（`total_score` → 飘字、`count_round` → 船 tween），项目既有注释已确立"优先直写 `_` 前缀内部变量，避免 setter 触发旧 HUD/演出副作用"的纪律（见 `reset_run_state` 头注）。

## Goals / Non-Goals

**Goals:**

- 退出（计划内）零进度损失；读档后局面与保存点等价，直接停在"我方可操作"
- 存档文件：单槽、原子写、版本号、不可明文编辑、完整性校验、坏档优雅降级
- 新增 run 状态字段时存档 schema 的维护成本接近零（与 `reset_run_state` 清单同构复用）

**Non-Goals:**

- RNG 状态持久化 / 读档后复现（已确认接受重新洗牌）
- 机器绑定盐、经济双账本、内存编辑对抗、存档回滚（scumming）强防——单机无服务器，效力边界声明见 Risks
- 多存档槽、历史战绩（`history_button`）、云/排行榜相关一切
- 防御"强杀进程丢档"：快照只在回合边界进内存、退出动作（暂停菜单/窗口关闭）才落盘（见 D1），强杀/断电/卡死丢失的是"上一次退出落盘之后"的进度，本局从未退出过则无档。已确认接受该边界：强杀属非计划内关闭，不做运行中落盘

## Decisions

### D1 快照模型：常驻内存快照，退出只是写盘

每个回合边界由战局流程（敌方回合结束、回合按钮重新启用之前）调用 `SaveManager.capture()` 刷新内存快照。暂停菜单两个按钮仅做"把内存快照落盘"——不等待动画、不临时造新快照。呼应 spec"退出动作即保存"的语义。

- 备选：退出时现场等演出结束再拍。否决：`await` 链路深、失败模式多（锁泄漏时永久卡退出），且"落盘最近干净点"语义对玩家已充分。

### D2 数据层：JSON + 只用可打印类型

数据层采用 JSON（`JSON.stringify`）而非 `var_to_bytes`：解密后仍可读，坏档取证、跨版本 diff 方便，与项目 `config/*.json` 心法一致。schema 约定：

- Vector2 → `[x, y]`；史莱姆/英雄逐实体展平为数据行（`grid_index`、颜色、点数、HP、精英/BOSS 标记、门槛信息）
- 结构：`{ save_version: 1, meta: {hero, stage, round}, run_state: {...}, shop: {...}, board: {hero, slimes: [...]}, buffs: {...} }`
- run_state 的字段来源 = `reset_run_state()` 清单的同款变量集（新增 run 状态字段时同一处增补，schema 漂移靠 checklist 纪律控制）
- 顶层常驻字段：`resonance_ramp`（见 D5）

### D3 编解码层：gzip → AES-256-CBC + HMAC-SHA256，原子写

```
JSON 字节 --gzip--> 压缩流 --AES-256-CBC(FileAccess.open_encrypted)--> 密文
密文头: [magic "RGSAVE1"][HMAC-SHA256(密文body)]
落盘: user://save.tmp 校验通过后 rename → user://save.bin
```

- CBC 无认证标签，HMAC 校验不可省；读档先验 HMAC 再解密再解压再 parse，任一步失败走坏档路径（转存 + 禁用"继续"）
- 密钥 = 2~3 段散落常量（分布在不同脚本的盐）拼装 + 版本号哈希，完整密钥不出现在任何单独文件；最终密钥只在内存
- **数据层保持 JSON 而非 var_to_bytes**（理由见 D2）
- 备选：不加密只压缩。否决：加密成本≈一个小模块，同时承担"防好奇党"与"防静默错读（坏档检测前置）"，收益/成本占优

### D4 恢复流程：场景重建 + 状态灌入（不恢复场景树）

读档 = splash → 解码存档 → 在 `Current`/`SaveManager` 挂 `restoring_run` 标记与数据 → `change_scene` 进战局 → `game_manager._ready()` 检测标记分叉：

- 照常：网格、英雄实例、AStar、UI 装配
- 跳过：`reset_run_state()`、`clear_run_buffs()`、`_randomize_base_scores()`、金币=15、随机 `target_score` 之外的关卡初始化、`_pre_create_slime()`、计数器清零
- 新增：按数据重建史莱姆、商店货架、buff 管线；灌 `Current` 状态

**灌入纪律（沿用既有原则并升格为硬约定）**：所有带副作用 setter 的 `Current` 变量一律直写 `_` 前缀内部变量（`_total_score/_player_hp/count_stage`...），过程中零 setter 触发；`count_round` 直存私有量，不跑船 tween；随后一次性调用聚合的 `refresh_all_ui()`（聚合现有 `_update_hp_ui/_update_potion_ui/_update_defense_ui/_update_score_heal_ui/_update_drop_slot_ui` + 分数板/骰型板 label 直写），以及商店按钮状态批刷。

- 备选：恢复 setter 触发路径。否决：等于重放一次慢动作全屏演出，且有 tween `await` 卡死加载的风险。

### D5 buff 序列化：路线 2（id 重建）+ 实例状态小清单

存档只存 `[{id, lifecycle, timing, local_state?}]`，重建 = 按 id 查 buff/debuff JSON 配置 new 实例 → 恢复 `local_state` → 注册进管线。基类 `Buff` 增加虚方法 `save_state()/restore_state()`（默认空），仅持有跨回合本地状态的子类覆写。**spike 盘点结果（`rg "^var` 全 buff/debuff 目录）**：

| 脚本 | 实例状态 | 处置 |
|------|----------|------|
| `fragile_buff` | `_defense_before_fragile` | 覆写存取（数值回滚基准，丢失会污染防御值） |
| `armor_break_buff` | `_defense_reduced` | 覆写存取 |
| `color_brand_buff` | `branded_color` | 覆写存取 |
| `resonance_chain_buff` | `chain_multiplier` | 覆写存取 |
| `hero_rush_buff` / `phantom_dash_buff` / `swift_streak_buff` / `vigor_sprint_buff` | `_move_granted` | 覆写存取；**必须恢复为 true**，否则重建后首轮 `process_buff` 对已含加成的 `hero_movement` 再叠 +1（已核对 hero_rush 的施加逻辑确认双叠路径真实存在） |
| `life_barrier_buff` | `_defense_applied` | 覆写存取（同防重复施加） |
| `swift_overlord_buff` | `_move_bonus_added` | 覆写存取（同上） |
| `scorched_earth_buff` | `_active_this_turn` | 不存（每回合瞬态，读档重置为 false 语义等价） |
| `slime_chaos_buff` | `count_slime_reroll` | 实现阶段确认生命周期后定夺（见 Open Questions） |

非快照救不回来的：`@onready`/节点引用、UI 图标（重建时重挂）。另外 **`BuffSystem.resonance_ramp` 必须单独进快照**——注释明示"永久跨关卡保留，不重置"，它是唯一活在 `BuffSystem` 上的跨关卡数值，`reset_run_state` 清单覆盖不到。`_current_timing/_current_family_accumulation/_initialized_buff_ids` 为瞬态或可重建，不存；`_last_family_accumulation` 仅提示用途，不存。

### D6 槽位生命周期与继续按钮

单槽 `user://save.bin`。清档时机：结算画面（胜利/失败）按钮跳转场景前删除存档文件。`SaveManager` 提供 `has_valid_save()`（存在 + HMAC/解析通过 + 版本识别）供 splash `_ready` 查询：true → 启用"继续"并附 `关卡 X · 回合 Y`；false（含坏档）→ 保持禁用。

### D7 明确的不做项（记录理由）

- **RNG**：读档后全局 `randf()` 序列从头洗牌。玩家的可感知范围限于生成点/概率判定的重排，对续玩体验无破坏（score/棋盘/商店不依赖 RNG 复现）。
- **机器绑定盐**：无排行榜后无分享动机，换机丢档伤害真实玩家。
- **双账本**：留待将来云端功能出现时再评估。

## Risks / Trade-offs

- [灌入误走 setter 触发演出/卡加载] → 硬约定"直写 `_` 变量"+ code review 清单逐字段核对 + 读档测试断言零飘字/零 tween
- [某 buff 的 `set_buff()` 含数值副作用，重建时重复施加] → 实现阶段审计快照清单内 buff 的 `set_buff/restore` 幂等性（spike 表所选 buff 已核对 icon-only 模式，其余走清单逐个确认）
- [新 run 字段加进 `Current` 却忘了进快照] → 约定成对修改（`reset_run_state` 与 run_state 导出同一簇变量），tasks 中列"新增字段同步清单"验收项
- [count_round 直写导致 HUD 船位置错位] → `refresh_all_ui` 中按 count_round 静态计算船位（其 setter 的 tween 只在回合推进时才该跑）
- [加密载荷与版本升级] → `save_version` 字段 + magic 头；不识别版本按坏档路径处置，系统提示面与坏档一致，升级策略（重放/重编）留待首次真实版本演进
- [效力边界]：密钥在 PCK 内可被逆向提取，防篡改定位为"防呆 + 挡好奇党 + 完整性保障"，不承诺对抗逆向——已与需求方确认
- [结算清档与"再玩一次"竞态] → 清档动作放在结算按钮的跳转处理开头同步执行，不依赖退出路径

## Migration Plan

全新能力，无旧档兼容负担：`save_version` 从 1 起步。首发布若 schema 变更直接改版本号并按坏档路径弃置旧格式档（0 用户存量）。回滚策略：关闭"继续"按钮门控即可整体停用读档入口，不影响其余流程。

## Open Questions

- `slime_chaos_buff.count_slime_reroll` 的生命周期（跨关 or 本回合）需二分钟代码核对，只影响它是否入清单，不影响结构。
- `hero_movement` 等英雄派生数值的恢复校验：读档后以直写覆盖为准、buff flag 恢复为 true，二者组合已在 D5 论证；实现时以" rush 系 buff 重建后移动范围不变"作为测试用例。
