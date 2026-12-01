## Context

当前金币系(coin)包含8个buff，其中`free_refresh_one_times`（免费刷新商店）和`tax_collector`（购买折扣）属于通用经济工具，与金币流"金币数量→分数/资源"的核心identity不匹配。金币系霸主`gold_empire`需要coin系≥4个buff才能激活，移出2个后剩余6个+新增1个=7个，激活条件不受影响。

buff.json是唯一的buff配置源，脚本文件名遵循`<buff_id>_buff.gd`命名约定，测试文件`test_coin_buffs.gd`中通过buff_id引用各buff。

当前代码已有`Current.is_moved`状态（在`move.gd`中设为true，在`game_manager.gd`回合开始时重置为false），可直接用于新buff"站岗赏金"的移动判定。

## Goals / Non-Goals

**Goals:**
- 将`free_refresh_one_times`和`tax_collector`从coin族系移至无族系，让金币系主题更聚焦
- 新增金币系buff `stand_guard`（站岗赏金），实现"未移动则金币+2"
- 重命名`turn_coin_increase` → `triple_round_toll`（三合税），使名称更精确描述"3的倍数回合"触发条件
- 重命名`coin_attack_score_increase` → `coin_mirror_score`（金币镜像），使名称更精确描述"金币镜像为等值分数"的效果
- 全量同步更新buff.json、脚本文件名、脚本内容、测试代码中的所有引用

**Non-Goals:**
- 不修改任何buff的数值效果（价格、倍率、触发条件等逻辑不变）
- 不修改buff_system.gd管线架构
- 不修改gold_empire霸主激活逻辑
- 不新增buff图标资源（stand_guard使用默认icon.svg）

## Decisions

### 1. 新buff时序选择：pre_enemy_turn
**选择**: `pre_enemy_turn`（敌人回合前 = 英雄回合结束时触发）
**理由**: 此时`Current.is_moved`的值是本回合的最终状态，能准确判断玩家是否移动过。与`turn_coin_increase`（同为pre_enemy_turn）和`coin_storm`（同为pre_enemy_turn）保持一致。
**备选**: `post_hero_move`仅在移动后触发，不适合"未移动"的检测场景。

### 2. 新buff使用Current.is_moved判定
**选择**: 直接读取`Current.is_moved`，为false时触发
**理由**: 该状态已存在且在正确的时序被维护，无需引入新状态。
**备选**: 新增`Current.hero_move_count`变量 — 不必要，is_moved已满足需求。

### 3. 重命名采用全量替换策略
**选择**: buff_id、buff_name、脚本文件名、脚本内容、测试代码全部同步重命名
**理由**: 保留旧名称会导致代码不一致，增加维护成本。buff_id是系统中唯一标识，必须保持一致。
**备选**: 仅改buff_name不改buff_id — 会导致命名混乱，ID和名称语义不匹配。

### 4. 新buff价格定为5
**选择**: buff_price = 5
**理由**: 与`coin_storm`（30%概率+2金币，价格7）相比，站岗赏金是确定性的但需要放弃移动，价值略低，定5合适。与其他coin系common buff价格对齐。

## Risks / Trade-offs

- **[重命名引用遗漏]** → 重命名buff_id需同步修改json、脚本、测试、game_manager中所有引用。通过搜索旧buff_id确保无遗漏。
- **[金币系buff数量减少]** → coin系从8个降至7个（含霸主），仍≥4，金元帝国激活不受影响。但如果未来再移出buff可能跌破阈值。
- **[stand_guard与移动策略冲突]** → 玩家需在"移动后攻击得分"与"不移动获得金币"之间权衡，这是设计意图，增加了策略深度。
- **[tax_collector的game_manager引用]** → game_manager中`_reset_tax_collector_on_buy()`按buff_id="tax_collector"查询，id不变，不受影响。
