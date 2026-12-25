# Design

## Context

选人界面现状：三张职业卡（`CenterContainer` 下 HeroCard/HeroCard2/HeroCard3，scale 0.5）+ 确认按钮，交互全在 `hero_select.gd`（悬停切绿框 / 点击选中 / 切换复原 / 确认门控），视觉资源全部场景预设。BOSS 现状：唯一 BOSS `chaos_king`，数据内联 `config/stage_info.json` 第 12 关，`_spawn_boss_slime` 生成、`_record_boss_fixed_curse_refs` 读档重建、弱点驱散三处分别读关卡行与硬编码 `chaos_transform`；BOSS 形象由 `slime_small.gd` 的 `TIER_SHEET_PREFIX["boss"] = "boss_Slime"` 决定。存档 `meta.hero` 已有先例（`save_manager.gd:178` / `splash_menu.gd:70`）。

## Goals / Non-Goals

**Goals:**
- BOSS 选择格与职业卡交互完全同构（同一 StyleBox 资源、同一悬停/点击/切换逻辑形态），可被同一个无头探针验证
- 选中格子 → 最终 BOSS 的映射由 `config/boss_info.json` 一张表承载，生成/驱散/读档三处同源取数
- 未来加 BOSS = 加一张精灵表 + 注册表加一行 + 选人格填图标名称，不改流程代码

**Non-Goals:**
- 不做 per-BOSS 通用图标（`enemy_icon/boss.png`）、per-BOSS BGM、per-BOSS 立绘/演出
- 不做多 BOSS 关（第 12 关仍是唯一 BOSS 关）；不新增随机诅咒/额外精英内容
- 不改 `slime_chaos_buff`（史莱姆混沌 debuff，与混沌王无关，仅撞名）

## Decisions

**D1. BOSS 数据放 `config/boss_info.json` 注册表（boss_id 键控），不放 stage_info 行内、不放脚本常量**
符合"config/ JSON 为行为唯一真值源"约定；stage_info 第 12 关行保留 `boss_id` 兜底（旧档与未选择路径回退用），其余 BOSS 字段（gate_type/gate_count/fixed_curses/abilities/curse_count/extra_elites + sheet 名）迁入注册表条目。生成、`_record_boss_fixed_curse_refs`、`_dispel_boss_fixed_curses` 三处统一改为：boss_id = `Current.selected_boss`（缺省回退关卡行 boss_id）→ 查注册表条目 → 取数。备选"继续留在 stage 12 行内"被否：多 BOSS 后字段堆挤在关卡行，且选中态与关卡行同名字段会产生双真值源歧义。

**D2. 常驻能力改为按条目 `boss_abilities` 列表注册**
`_spawn_boss_slime` 中硬编码的 `chaos_transform` 注册块（`game_manager.gd:1105-1115`）改为遍历条目 `boss_abilities`；混沌王条目配置 `["chaos_transform"]`，行为与现状逐字节等价。未来 BOSS 不带混沌变换不再需要改代码。

**D3. 精灵表改名 `boss_Slime*` → `chaos_boss_Slime*`（整体加前缀），表名解析按 boss 身份而非 tier**
`slime_small.gd` 的表名解析改为：tier 为 boss 时按 `Current.selected_boss` 查注册表条目的精灵表名（缺省回退 `"chaos_boss_Slime"` 字面量，防注册表缺失时崩溃）。备选"slime 节点挂 boss_id 属性并入存档"被否：一个 run 内 BOSS 身份唯一，读 Current 即可，省一个存档字段与旧档迁移；代价是 slime 视觉依赖全局态——可接受（is_boss 实体只存在于该 run）。`_get_boss_roll_frames`（原位变色轮换帧）同口径改为按选中 BOSS 的表名族构建。

**D4. BOSS 行场景结构：BossRow（HBoxContainer）+ BossCell×3，仅首格为真实 BOSS**
- 首格 `BossCell`：VBox（Panel > AtlasTexture 图标 + boss_name Label），Panel 挂同一交互信号
- 图标：场景内 sub_resource `AtlasTexture`（atlas = `chaos_boss_Slime.png`，region `Rect2(0,0,32,32)`），符合"视觉资源全部场景预设"契约（英雄卡现状三卡共用一张占位图标，此为先例）
- 其余两格 `BossCellReserved`：同几何黑框空 Panel，不连信号、`mouse_filter` 保持默认但 gui_input 不绑定（脚本不处理即无响应），图标占位 TextureRect 留空纹理
- 节点命名固定，供无头探针按路径断言
备选"脚本按注册表动态建格"被否：违反卡片视觉资源预设纪律，且探针无法按稳定路径断言。

**D5. 选中状态与交互：脚本内 `_boss_cells` 字典 + `selected_boss_id`，默认选中首格**
`_ready` 时对真实格子（仅首格）绑定与英雄卡同构的三个信号处理器（hover/select/gui_input），并把 `selected_boss_id` 初始化为第一格 boss_id、应用绿框与名称着色。确认时写入 `Current.selected_boss = selected_boss_id`（与英雄口径一致：直接写入当前选中，BOSS 行恒有选中不设空值分支）。确认按钮门控不感知 BOSS 行。复用同一 `style_box_green` / `_black_box` 资源实例。

**D6. 存档与恢复：meta.boss，回退 `chaos_king`**
- `save_manager._build_snapshot` 的 meta 增加 `"boss": Current.selected_boss`
- `splash_menu` 继续路径恢复：`Current.selected_boss = str(data.meta.get("boss", "chaos_king"))`
- `Current` 新增 `var selected_boss: String = "chaos_king"`（默认值即回退语义，reset_run_state 清单不含它——它属选人层状态，与 selected_hero 同口径）
- slime 视觉重建读 `Current.selected_boss`，无需新增 slime 存档字段；`weakness_used` 等既有字段不动

**D7. 遥测：`run_start` 事件第二参数附 boss_id**
`EventBus.event_emit("run_start", [hero_id, boss_id])`——加法变更，现有消费者（落盘/history 探针）按位置读首参数不受影响。

**D8. 版式重排**
视口 1280×720：英雄 `CenterContainer` 上移压缩（offset_bottom 由 -171 调至约 -230），BOSS 行置于 y≈530-585 区间（图标 80px 视觉高 + 名称），确认按钮下移至 y≈645 附近仍留边距。数值以编辑器目测定稿，任务里做一次视觉校验。

**D9. 文案与翻译**
新增 KEY：BOSS 名称（"混沌之王"）、BOSS 行标题（"选择BOSS"）。按项目纪律进 `locale/translations.csv`（KEY=源文本）并补 mt 管线各语言文件；"BOSS"一词全语言沿用原文不译。

**D10. 选人画面悬停 tooltip：动态绑定，内容悬停时刻组装**
- 形态：复用 `TooltipManager` 文本弹窗（悬停鼠标附近偏移 (20,10)、移出即隐、视口边界自适应），挂接点复用卡片/格子既有的 `mouse_entered`/`mouse_exited` 信号——与绿框切换并存互不干扰；绑定前清空原生 `tooltip_text` 防双显；空占位格不绑定
- 数据纪律：存源数据、悬停时刻才翻译+格式化（语言热切自动取实时值），SHALL NOT 悬停前预格式化（与"动态绑定挂接点"需求同款）
- BOSS 格内容：标题行（BOSS 名称，紫 #AB47BC，复用格式化器常量）→ 弱点行（**复用场内 BOSS 弱点句式**：门槛句 + "达成时本次攻击得分 ×2，并驱散 BOSS 的诅咒"说明；句式常量与门槛定义映射以 `TooltipFormatter` 为唯一真值源——从 `format_elite_slime` 提取可独立调用的门槛句构建入口，select 场景不自带骰子行）→ 固定诅咒行与常驻能力行（逐条走 `format_debuff` 同款布局，数据来自注册表条目 + debuff.json 按 ID 查行）
- 英雄卡内容：职业名 → 移动力（hero_property.movement，"N 格"）→ 技能行（`hero_skill.json` 按职业过滤的 skill_name/skill_tooltip）；该职业无配置行（当前 mage/archer）时显示"技能待实装"占位行——实装后加配置行即自动补全，代码零改动
- 不新建颜色/句式常量：全部复用 TooltipFormatter；不使用技能动画弹窗（选人画面无动画需求，纯文本弹窗足够）

## Risks / Trade-offs

- [改名遗漏引用导致 BOSS 变灰默认形象] → slime_small 缺表时已有 push_warning 安全降级；任务中全局搜 `boss_Slime` 清点引用（脚本 2 处 + 测试 2 处），改名后跑 tier 视觉冒烟
- [spawn 与驱散/读档取数不同源导致选中 A 按 BB 诅咒驱散] → D1 三处统一走同一查询入口（注册表 + 选中 boss_id），任务中逐一核对调用点
- [旧档兼容] → meta.boss 缺失回退默认；slime 存档行不新增字段，board 重建路径零迁移
- [BOSS 行挤占版式导致确认按钮/卡片重叠] → 独立重排步骤 + 视觉校验任务兜底
- [探针旧断言依赖初始无选中/黑框全量] → BOSS 行例外（默认选中），探针按节点路径分区断言，职业卡断言不动
