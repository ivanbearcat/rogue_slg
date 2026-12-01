## 1. 配置与数据变更

- [x] 1.1 修改 `config/stage_info.json`：将关卡3/6/9的stage_type从"精英"改为"普通"，保留target_score和reward_coin不变
- [x] 1.2 修改 `config/debuff.json`：将curse_debuff.json的4种debuff（current_score_down, target_score_up, move_down, dice_decay）合入，每个条目增加 `"is_curse_debuff": true` 标记
- [x] 1.3 删除 `config/curse_debuff.json`（内容已合入debuff.json）

## 2. BuffSystem扩展

- [x] 2.1 修改 `scripts/autoload/buff_system.gd`：新增ELITE生命周期类型（与ONCE/STAGE/ALWAYS并列），支持set_xxx(buff, ELITE)和clear_buff(ELITE)
- [x] 2.2 修改 `scripts/autoload/buff_system.gd`：在关卡切换时（clear STAGE的同时）也clear ELITE类型，作为安全兜底

## 3. ScoringAlgorithm骰型门槛判定

- [x] 3.1 在 `scripts/class/scoring_algorithm.gd` 新增静态方法 `check_gate(attack_slime_array_info, target_dice, gate_type, gate_count) -> bool`：检查是否存在包含target_dice的骰型组合满足门槛条件
- [x] 3.2 实现5种门槛的判定逻辑：duizi(对子)、shunzi(顺子)、tongse(同色)、tongdui(同对)、tongshun(同顺)，每种支持指定所需骰数
- [x] 3.3 验证check_gate方法：确保target_dice必须参与门槛骰型组成（不能只看场上是否存在该骰型）

## 4. Slime类重构

- [x] 4.1 修改 `scripts/slime_small.gd`：删除threat_type, threat_skip_first_turn, curse_countdown属性及相关方法
- [x] 4.2 修改 `scripts/slime_small.gd`：新增is_elite: bool, is_boss: bool属性
- [x] 4.3 修改 `scripts/slime_small.gd`：新增gate_type: String（门槛骰型类型）和gate_count: int（所需骰数）属性
- [x] 4.4 修改 `scripts/slime_small.gd`：新增elite/boss tooltip创建和显示方法（显示debuff描述+门槛骰型+骰数）
- [x] 4.5 修改 `scripts/slime_small.gd`：修改击杀逻辑，删除威胁史莱姆击杀反馈，新增精英/BOSS击杀反馈（"精英击杀!"/"BOSS击杀!"）
- [x] 4.6 修改 `scripts/slime_small.gd`：修改鼠标悬停tooltip显示逻辑，从威胁tooltip改为精英/BOSS tooltip

## 5. Current全局状态重构

- [x] 5.1 修改 `scripts/autoload/current.gd`：删除threat_slime_array, threat_types, threat_type_colors, threat_type_descriptions
- [x] 5.2 修改 `scripts/autoload/current.gd`：新增elite_slime_array计算属性（遍历all_enemy_array中is_elite=true的史莱姆）
- [x] 5.3 修改 `scripts/autoload/current.gd`：新增boss_slime_array计算属性（遍历all_enemy_array中is_boss=true的史莱姆）
- [x] 5.4 修改 `scripts/autoload/current.gd`：新增精英门槛配置常量 ELITE_GATE_TYPES = ["duizi", "shunzi", "tongse", "tongdui", "tongshun"] 和 ELITE_GATE_COUNTS = {"duizi": 3, "shunzi": 3, "tongse": 3, "tongdui": 2, "tongshun": 2}
- [x] 5.5 修改 `scripts/autoload/current.gd`：新增BOSS门槛配置常量 BOSS_GATE_TYPES = ["tongdui", "tongshun"] 和 BOSS_GATE_COUNT = 3

## 6. GameManager核心逻辑

- [x] 6.1 修改 `scripts/game_manager.gd`：删除_spawn_threat_slime()函数
- [x] 6.2 修改 `scripts/game_manager.gd`：删除_process_threat_slime_effects()函数及4个效果处理函数（_process_corrosion_effect, _process_curse_effect, _process_plague_effect, _process_parasite_effect）
- [x] 6.3 修改 `scripts/game_manager.gd`：删除膨胀史莱姆额外生成逻辑（slime_create_num += 1的swell检查）
- [x] 6.4 修改 `scripts/game_manager.gd`：删除_set_stage_debuff()在关卡3/6/9/12开始时的调用
- [x] 6.5 修改 `scripts/game_manager.gd`：新增_spawn_elite_slime()函数——在原精英关(3/6/9)开局生成1个精英史莱姆，设置is_elite=true，随机分配gate_type和gate_count，设置红色轮廓，施加1个随机诅咒debuff
- [x] 6.6 修改 `scripts/game_manager.gd`：新增_spawn_boss_slime()函数——在第12关开局生成1个BOSS史莱姆，设置is_boss=true，随机分配gate_type(tongdui/tongshun)和gate_count=3，设置深紫色轮廓，施加1个随机BOSS debuff
- [x] 6.7 修改 `scripts/game_manager.gd`：新增_move_elite_boss_slimes()函数——每回合敌人阶段，遍历elite_slime_array和boss_slime_array，每个随机选4方向之一移动1格（目标格为空且在7x7范围内则移动）
- [x] 6.8 修改 `scripts/game_manager.gd`：在_turn_process中调用_move_elite_boss_slimes()（在史莱姆生成之后、玩家回合之前）
- [x] 6.9 修改 `scripts/game_manager.gd`：在_stage_start()中，关卡3/6/9调用_spawn_elite_slime()，关卡12调用_spawn_boss_slime()

## 7. SkillSystem攻击流程修改

- [x] 7.1 修改 `scripts/skill_system.gd`：在skill_attack()中，计算骰型得分后、播放死亡动画前，对攻击范围内的每个精英/BOSS史莱姆调用ScoringAlgorithm.check_gate()判定门槛
- [x] 7.2 修改 `scripts/skill_system.gd`：门槛满足的精英/BOSS史莱姆正常击杀（播放die动画、参与计分），门槛未满足的精英/BOSS史莱姆跳过（不播放die动画、不参与计分）
- [x] 7.3 修改 `scripts/skill_system.gd`：精英/BOSS史莱姆被击杀时，调用BuffSystem.clear_buff(ELITE)清除关联debuff

## 8. 清理与验证

- [x] 8.1 删除game_manager.gd中所有threat-slime相关的print调试语句
- [x] 8.2 删除game_manager.gd中curse_debuff_json_data的加载（已合入debuff.json）
- [x] 8.3 验证关卡1-2无精英史莱姆生成
- [x] 8.4 验证关卡3/6/9精英史莱姆正确生成、带debuff、有正确轮廓色和tooltip
- [x] 8.5 验证关卡12 BOSS史莱姆正确生成、带BOSS debuff、有正确轮廓色和tooltip
- [x] 8.6 验证精英/BOSS史莱姆每回合随机移动
- [x] 8.7 验证骰型门槛击杀：满足门槛时精英/BOSS被击杀且debuff消失
- [x] 8.8 验证骰型门槛未满足时精英/BOSS存活、普通史莱姆正常死
- [x] 8.9 验证关卡切换时ELITE类型debuff被清除（安全兜底）
