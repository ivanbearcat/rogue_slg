## Context

见 proposal.md「Why」。补充实现层事实:

- 英雄状态机(`hero.tscn` 的 `hero_state_machine`)中,`move` 状态的 `update()` 是唯一的走路循环(沿 `Current.id_path` 逐格推进);技能(skill_1/2/3、coin_skill_move)本身也是状态机的状态。
- 自带技能的"行走中禁用"闸在触发入口:`scripts/ui/skill_1_ui.gd:58`(skill_2/3 同构)——`if Current.clicked_hero == null or Current.id_path: return`。
- 金币技能按钮为 `toggle_mode = true` + `button_group` + `shortcut`(main.tscn:1847-1857),点击与快捷键都经 `pressed` 信号收口到 `game_manager.gd` 的 `_on_coin_skill_1/2/3_pressed`,三个函数均无 `id_path` 防护。
- handler 发出的第一个事件 `reset_all_hero_skills` 由 `skill_1_ui.reset_all_hero_skills()` 处理:仅按状态名判断,行走中也会 `transition_to("idle")`,把英雄踢出 `move` 状态——这是移动中断的直接原因。
- `Current.id_path` 非空是全项目"行走中"的既有判定口径:`hero_move()` 的重入防护(game_manager.gd:1381)、回合按钮的等待循环(game_manager.gd:1539)、自带技能 UI 的闸均使用它。

## Goals / Non-Goals

**Goals:**
- 金币技能在英雄行走中被整体拦截(点击+快捷键),行为与自带技能的防护口径对齐。
- 被拦截时按钮视觉干净复位,不残留"按下未装填"状态。
- 既有规则(一次性消耗、禁用、商店重置)不受影响。

**Non-Goals:**
- 不修改 `reset_all_hero_skills` 处理器本身(其他调用方语义不变)。
- 不修改英雄状态机与 `move`/`coin_skill_move` 状态逻辑。
- 不做"触发排队到行走结束后执行"的机制。
- 不给金币技能防护附加 `clicked_hero == null` 之类的额外条件(见 D3)。

## Decisions

### D1: 防护加在 `_on_coin_skill_1/2/3_pressed` 触发入口,而非 `reset_all_hero_skills` 处理器

在 `reset_all_hero_skills` 处理器里挡住"踢出 move"只能消除中断,技能事件本身(换光标、进入瞄准模式、`cloud` 的 `get_tree().paused = true`)依然会在行走中执行,行为仍旧不一致。在触发入口拦截则整个金币技能流程(含 `reset_all_hero_skills`、`change_cursor`、技能事件)都不发生,与自带技能"入口闸"完全同构。点击和快捷键共用 `pressed` 信号收口,三个函数各加一处防护即全覆盖,无遗漏入口(buff_debug_panel 为开发调试工具,不在范围)。

### D2: 防护命中时先发既有事件 `reset_all_button` 再 return

按钮是 toggle 按钮,点击/快捷键会在 `pressed` 信号前自动翻转 `button_pressed`;裸 return 会留下"按钮按下但技能未装填"的脏视觉,且玩家需再点一次才能复位。`reset_all_button`(`coin_skill_system.reset_all_button`)是现成事件,专门复位三个金币按钮的按下态与图标位置,防护中复用它,零新代码路径。

### D3: 防护条件仅用 `Current.id_path` 非空

- 与自带技能闸、`hero_move` 防护、回合按钮等待共用同一判定口径,不引入第二种"行走中"定义。
- 不加 `clicked_hero == null`:金币技能本就允许未选中英雄时使用(内部使用 `Current.hero`),附加该条件会改变现有行为,超出本修复范围。

## Risks / Trade-offs

- [行走期间(约 1~2 秒)所有金币技能被挡,包括与英雄位置无关的 `reroll_all`] → 与自带技能口径一致,时间窗极短,可接受;若未来需要"走完即执行",再引入排队机制。
- [防护只拦行走中,站立状态使用"移动"金币技能的既有行为(含其完成分支不置 `is_moved` 的表现)不在本修复内] → 任务中覆盖"站立使用移动技能正常"的回归场景,确保修复未波及正常路径;该表现若需调整另立变更。

## Migration Plan

纯运行时防护,无数据迁移。回滚方式:移除三处防护代码即可。

## Open Questions

(无)
