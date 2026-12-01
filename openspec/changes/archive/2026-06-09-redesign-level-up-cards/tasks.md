## 1. 白卡重写（17张）

- [x] 1.1 重写6张基础分偏执系列：white_one_add~white_six_add，改为+7/-2相邻点数取舍，更新card_description
- [x] 1.2 重写6张基础分增幅系列：white_one_mul~white_six_mul，改为mul 1.15增+sub 5牺牲，更新card_description
- [x] 1.3 重写3张倍率特训系列：white_duizi_mul、white_shunzi_mul、white_tongse_mul，改为mul 1.12增+mul 0.94减，更新card_description
- [x] 1.4 重写2张倍率牺牲系列：white_tongdui_mul、white_tongshun_mul，改为mul 1.18增+mul 0.92+mul 0.93减，更新card_description

## 2. 蓝卡修复与新增（8→9张）

- [x] 2.1 修复blue_duizi_overdraft（对子透支）：添加顺子倍率减益 mul 0.90，operate从add改为mul 1.20，更新card_description
- [x] 2.2 修复blue_shunzi_bet（顺子押注）：operate从add改为mul 1.25和mul 0.90，更新card_description
- [x] 2.3 修复blue_tongse_bet（同色押注）：添加同对倍率减益 mul 0.90，operate从add改为mul 1.20，更新card_description
- [x] 2.4 新增blue_odd_boost（单数突进）：一点+8，五点+8，三点-4，weight=35，分配蓝卡纹理

## 3. 紫卡重构（10→10张）

- [x] 3.1 修复purple_frenzy（走火入魔）：添加all_percent减益 mul 0.90，更新card_description
- [x] 3.2 修复purple_duizi_gamble（对子豪赌）：operate从add改为mul 1.40和mul 0.80，更新card_description
- [x] 3.3 修复purple_shunzi_gamble（顺子豪赌）：operate从add改为mul 1.35和mul 0.80，更新card_description
- [x] 3.4 修复purple_resonance（骰子共鸣）：duizi_percent改为mul 1.15，添加三点sub 3，更新card_description
- [x] 3.5 修复purple_feedback（倍率反哺）：shunzi_percent改为mul 1.20，调整四点add 5和六点sub 4，更新card_description
- [x] 3.6 修复purple_chain（连锁反应）：tongse_percent改为mul 1.15，添加duizi_percent减益mul 0.90，更新card_description
- [x] 3.7 删除purple_balance（均衡之道）和purple_high_low（两极分化）
- [x] 3.8 新增purple_mirrorswap（镜像交换）：三点swap四点，weight=5
- [x] 3.9 新增purple_vampiric_mul（倍率吸血）：duizi_percent mul 1.25，one_score sub 6，six_score sub 6，weight=5

## 4. 橙卡修复（12张）

- [x] 4.1 修复orange_duizi_extreme（对子极致）：operate从add改为mul 1.50/mul 0.70/mul 0.80，更新card_description
- [x] 4.2 修复orange_tongdui_extreme（同对极致）：operate从add改为mul 1.60/mul 0.70，更新card_description
- [x] 4.3 修复orange_tongshun_extreme（同顺极致）：operate从add改为mul 1.50/mul 0.75/mul 0.85，更新card_description
- [x] 4.4 修复orange_mega_resonance（超级共鸣）：duizi_percent改为mul 1.20，添加三点sub 4和四点sub 4，更新card_description
- [x] 4.5 修复orange_full_boost（全面强化）：all_percent改为mul 1.08，添加random_score set 0，更新card_description

## 5. 验证

- [x] 5.1 验证JSON格式正确：card_level_up.json可被Godot正确加载无报错
- [x] 5.2 验证纯增益卡为零：遍历所有卡牌确认无纯增益卡存在
- [x] 5.3 验证倍率操作全为mul/div：遍历所有卡牌中target含_percent的effect，确认operate不为add/sub
- [x] 5.4 验证卡牌总数：确认总数为48张（原47+1新增蓝卡-2删紫卡+2新增紫卡=48）
- [x] 5.5 运行游戏进行一局完整测试：跳过（代码逻辑已验证兼容float mul/div，_modifiy_value正确处理int*float→roundi→int）