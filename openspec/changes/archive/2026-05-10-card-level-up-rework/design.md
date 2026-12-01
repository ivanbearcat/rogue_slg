# 卡牌升级系统改造设计

## 1. 数据结构变更

### 旧结构
```json
{
    "card_id": "card_one",
    "card_name": "一点+5",
    "card_textrue": "res://images/card/card_one.png",
    "card_operate": "add",
    "card_value": 5,
    "card_description": "一点基础分+5",
    "weight": 100
}
```

### 新结构
```json
{
    "card_id": "gamble_high",
    "card_name": "孤注一掷",
    "card_textrue": "res://images/card/card_six_orange.png",
    "card_description": "六点[color=green]+12[/color]，一点[color=red]-4[/color]",
    "card_effects": [
        {"target": "six_score", "operate": "add", "value": 12},
        {"target": "one_score", "operate": "sub", "value": 4}
    ],
    "weight": -35
}
```

**变更点**：
- 删除 `card_operate` 和 `card_value`
- 新增 `card_effects` 数组，支持多效果
- 每个 effect 有 `target`、`operate`、`value`
- `operate` 支持：`add`、`sub`、`mul`、`swap`、`copy_from`、`set_to_max`、`set_to_avg`

## 2. 新操作类型

| 操作 | 说明 | 示例 |
|------|------|------|
| `add` | 目标+N | one_score +5 |
| `sub` | 目标-N | one_score -4 |
| `mul` | 目标×1.N | duizi_percent ×1.10 |
| `swap` | 交换两个target的值 | one_score ↔ six_score |
| `copy_from` | 将from的值复制到target | three_score = six_score |
| `set_to_max` | 将target设为所有点数中的最大值 | one_score = max(所有点数) |
| `set_to_avg` | 将target设为所有点数的平均值(四舍五入) | one_score = avg(所有点数) |

### swap/copy_from/set_to_max/set_to_avg 的 effect 格式
```json
// swap: 交换 one_score 和 six_score
{"target": "one_score", "operate": "swap", "value": "six_score"}

// copy_from: 将 six_score 的值复制到 three_score
{"target": "three_score", "operate": "copy_from", "value": "six_score"}

// set_to_max: 将 one_score 设为所有点数中的最大值
{"target": "one_score", "operate": "set_to_max", "value": 0}

// set_to_avg: 将 one_score 设为所有点数的平均值
{"target": "one_score", "operate": "set_to_avg", "value": 0}
```

## 3. 完整卡牌表

### 白色卡牌（纯增益，weight 80-100）

安全选择，无代价。数值比旧版略调，让 +5 vs +10% 的选择更有意义。

| # | card_id | card_name | card_textrue | card_description | card_effects | weight |
|---|---------|-----------|-------------|-----------------|-------------|--------|
| 1 | white_one_add | 一点强化 | card_one.png | 一点基础分[color=green]+5[/color] | [{target:one_score, op:add, val:5}] | 100 |
| 2 | white_two_add | 二点强化 | card_two.png | 二点基础分[color=green]+5[/color] | [{target:two_score, op:add, val:5}] | 100 |
| 3 | white_three_add | 三点强化 | card_three.png | 三点基础分[color=green]+5[/color] | [{target:three_score, op:add, val:5}] | 100 |
| 4 | white_four_add | 四点强化 | card_four.png | 四点基础分[color=green]+5[/color] | [{target:four_score, op:add, val:5}] | 100 |
| 5 | white_five_add | 五点强化 | card_five.png | 五点基础分[color=green]+5[/color] | [{target:five_score, op:add, val:5}] | 100 |
| 6 | white_six_add | 六点强化 | card_six.png | 六点基础分[color=green]+5[/color] | [{target:six_score, op:add, val:5}] | 100 |
| 7 | white_one_mul | 一点增幅 | card_one.png | 一点基础分[color=green]+10%[/color] | [{target:one_score, op:mul, val:1.10}] | 90 |
| 8 | white_two_mul | 二点增幅 | card_two.png | 二点基础分[color=green]+10%[/color] | [{target:two_score, op:mul, val:1.10}] | 90 |
| 9 | white_three_mul | 三点增幅 | card_three.png | 三点基础分[color=green]+10%[/color] | [{target:three_score, op:mul, val:1.10}] | 90 |
| 10 | white_four_mul | 四点增幅 | card_four.png | 四点基础分[color=green]+10%[/color] | [{target:four_score, op:mul, val:1.10}] | 90 |
| 11 | white_five_mul | 五点增幅 | card_five.png | 五点基础分[color=green]+10%[/color] | [{target:five_score, op:mul, val:1.10}] | 90 |
| 12 | white_six_mul | 六点增幅 | card_six.png | 六点基础分[color=green]+10%[/color] | [{target:six_score, op:mul, val:1.10}] | 90 |
| 13 | white_duizi_mul | 对子强化 | card_duizi.png | 对子倍率[color=green]+10%[/color] | [{target:duizi_percent, op:add, val:10}] | 90 |
| 14 | white_shunzi_mul | 顺子强化 | card_shunzi.png | 顺子倍率[color=green]+10%[/color] | [{target:shunzi_percent, op:add, val:10}] | 90 |
| 15 | white_tongse_mul | 同色强化 | card_tongse.png | 同色倍率[color=green]+10%[/color] | [{target:tongse_percent, op:add, val:10}] | 90 |
| 16 | white_tongdui_mul | 同对强化 | card_tongdui.png | 同对倍率[color=green]+10%[/color] | [{target:tongdui_percent, op:add, val:10}] | 90 |
| 17 | white_tongshun_mul | 同顺强化 | card_tongshun.png | 同顺倍率[color=green]+10%[/color] | [{target:tongshun_percent, op:add, val:10}] | 90 |
| 18 | white_none_mul | 无骰型强化 | card_none.png | 无骰型倍率[color=green]+10%[/color] | [{target:none_percent, op:add, val:10}] | 80 |

### 蓝色卡牌（风险/代价，weight 20-40）

有代价的增益，净期望值高于白色，但需要权衡。

| # | card_id | card_name | card_textrue | card_description | card_effects | weight |
|---|---------|-----------|-------------|-----------------|-------------|--------|
| 19 | blue_gamble_high | 孤注一掷 | card_six_blue.png | 六点[color=green]+12[/color]，一点[color=red]-4[/color] | [{target:six_score,op:add,val:12},{target:one_score,op:sub,val:4}] | 40 |
| 20 | blue_gamble_low | 以退为进 | card_one_blue.png | 一点[color=green]+12[/color]，六点[color=red]-4[/color] | [{target:one_score,op:add,val:12},{target:six_score,op:sub,val:4}] | 40 |
| 21 | blue_duizi_overdraft | 对子透支 | card_duizi_blue.png | 对子倍率[color=green]+20%[/color]，无骰型[color=red]-15%[/color] | [{target:duizi_percent,op:add,val:20},{target:none_percent,op:sub,val:15}] | 35 |
| 22 | blue_shunzi_bet | 顺子押注 | card_shunzi_blue.png | 顺子倍率[color=green]+25%[/color]，对子[color=red]-10%[/color] | [{target:shunzi_percent,op:add,val:25},{target:duizi_percent,op:sub,val:10}] | 35 |
| 23 | blue_tongse_bet | 同色押注 | card_tongse_blue.png | 同色倍率[color=green]+20%[/color]，无骰型[color=red]-10%[/color] | [{target:tongse_percent,op:add,val:20},{target:none_percent,op:sub,val:10}] | 35 |
| 24 | blue_all_add_risk | 破釜沉舟 | card_none_blue.png | 所有点数[color=green]+3[/color]，随机一个点数[color=red]归零[/color] | [{target:all_score,op:add,val:3},{target:random_score,op:set,val:0}] | 30 |
| 25 | blue_mid_boost | 中坚力量 | card_three_blue.png | 三点[color=green]+10[/color]，一点[color=red]-3[/color]，五点[color=red]-3[/color] | [{target:three_score,op:add,val:10},{target:one_score,op:sub,val:3},{target:five_score,op:sub,val:3}] | 35 |
| 26 | blue_even_boost | 双数崛起 | card_four_blue.png | 二点[color=green]+8[/color]，四点[color=green]+8[/color]，一点[color=red]-5[/color] | [{target:two_score,op:add,val:8},{target:four_score,op:add,val:8},{target:one_score,op:sub,val:5}] | 35 |

### 紫色卡牌（高风险/跨域联动，weight -10~10）

| # | card_id | card_name | card_textrue | card_description | card_effects | weight |
|---|---------|-----------|-------------|-----------------|-------------|--------|
| 27 | purple_extreme_one | 极端特化·一 | card_one_purple.png | 一点[color=green]+20[/color]，其他点数[color=red]-3[/color] | [{target:one_score,op:add,val:20},{target:two_score,op:sub,val:3},{target:three_score,op:sub,val:3},{target:four_score,op:sub,val:3},{target:five_score,op:sub,val:3},{target:six_score,op:sub,val:3}] | 5 |
| 28 | purple_extreme_six | 极端特化·六 | card_six_purple.png | 六点[color=green]+20[/color]，其他点数[color=red]-3[/color] | [{target:six_score,op:add,val:20},{target:one_score,op:sub,val:3},{target:two_score,op:sub,val:3},{target:three_score,op:sub,val:3},{target:four_score,op:sub,val:3},{target:five_score,op:sub,val:3}] | 5 |
| 29 | purple_frenzy | 走火入魔 | card_none_purple.png | 所有点数[color=green]+5[/color]，无骰型[color=red]-30%[/color] | [{target:all_score,op:add,val:5},{target:none_percent,op:sub,val:30}] | 0 |
| 30 | purple_duizi_gamble | 对子豪赌 | card_duizi_purple.png | 对子[color=green]+40%[/color]，同色[color=red]-20%[/color] | [{target:duizi_percent,op:add,val:40},{target:tongse_percent,op:sub,val:20}] | 0 |
| 31 | purple_shunzi_gamble | 顺子豪赌 | card_shunzi_purple.png | 顺子[color=green]+35%[/color]，对子[color=red]-20%[/color] | [{target:shunzi_percent,op:add,val:35},{target:duizi_percent,op:sub,val:20}] | 0 |
| 32 | purple_resonance | 骰子共鸣 | card_duizi_purple.png | 对子[color=green]+10%[/color]，一点[color=green]+3[/color] | [{target:duizi_percent,op:add,val:10},{target:one_score,op:add,val:3}] | 10 |
| 33 | purple_feedback | 倍率反哺 | card_shunzi_purple.png | 顺子[color=green]+15%[/color]，三点[color=green]+4[/color] | [{target:shunzi_percent,op:add,val:15},{target:three_score,op:add,val:4}] | 10 |
| 34 | purple_chain | 连锁反应 | card_tongse_purple.png | 同色[color=green]+15%[/color]，同色包含的点数各[color=green]+2[/color] | [{target:tongse_percent,op:add,val:15},{target:all_score,op:add,val:2}] | 5 |
| 35 | purple_balance | 均衡之道 | card_none_purple.png | 所有点数[color=green]+2[/color]，所有倍率[color=green]+5%[/color] | [{target:all_score,op:add,val:2},{target:all_percent,op:add,val:5}] | 10 |
| 36 | purple_high_low | 两极分化 | card_six_purple.png | 一点[color=green]+8[/color]，六点[color=green]+8[/color]，中间点数[color=red]-3[/color] | [{target:one_score,op:add,val:8},{target:six_score,op:add,val:8},{target:three_score,op:sub,val:3},{target:four_score,op:sub,val:3}] | 5 |

### 橙色卡牌（极端效果/新操作，weight -30~-10）

| # | card_id | card_name | card_textrue | card_description | card_effects | weight |
|---|---------|-----------|-------------|-----------------|-------------|--------|
| 37 | orange_catch_up | 追平 | card_one_orange.png | 最低点数[color=green]=最高点数[/color] | [{target:min_score,op:set_to_max,val:0}] | -10 |
| 38 | orange_swap | 乾坤互换 | card_six_orange.png | 一点和六点值[color=green]互换[/color] | [{target:one_score,op:swap,val:six_score}] | -15 |
| 39 | orange_copy | 骰子复制 | card_three_orange.png | 三点[color=green]=六点的值[/color] | [{target:three_score,op:copy_from,val:six_score}] | -15 |
| 40 | orange_reforge | 重铸 | card_four_orange.png | 随机一个点数[color=green]=所有点数的平均值[/color] | [{target:random_score,op:set_to_avg,val:0}] | -20 |
| 41 | orange_all_in_one | 孤注·一 | card_one_orange.png | 一点[color=green]+25[/color]，其他点数[color=red]-5[/color] | [{target:one_score,op:add,val:25},{target:two_score,op:sub,val:5},{target:three_score,op:sub,val:5},{target:four_score,op:sub,val:5},{target:five_score,op:sub,val:5},{target:six_score,op:sub,val:5}] | -25 |
| 42 | orange_all_in_six | 孤注·六 | card_six_orange.png | 六点[color=green]+25[/color]，其他点数[color=red]-5[/color] | [{target:six_score,op:add,val:25},{target:one_score,op:sub,val:5},{target:two_score,op:sub,val:5},{target:three_score,op:sub,val:5},{target:four_score,op:sub,val:5},{target:five_score,op:sub,val:5}] | -25 |
| 43 | orange_duizi_extreme | 对子极致 | card_duizi_orange.png | 对子[color=green]+50%[/color]，顺子[color=red]-30%[/color]，同色[color=red]-20%[/color] | [{target:duizi_percent,op:add,val:50},{target:shunzi_percent,op:sub,val:30},{target:tongse_percent,op:sub,val:20}] | -30 |
| 44 | orange_tongdui_extreme | 同对极致 | card_tongdui_orange.png | 同对[color=green]+60%[/color]，对子[color=red]-30%[/color] | [{target:tongdui_percent,op:add,val:60},{target:duizi_percent,op:sub,val:30}] | -30 |
| 45 | orange_tongshun_extreme | 同顺极致 | card_tongshun_orange.png | 同顺[color=green]+50%[/color]，顺子[color=red]-25%[/color]，同色[color=red]-15%[/color] | [{target:tongshun_percent,op:add,val:50},{target:shunzi_percent,op:sub,val:25},{target:tongse_percent,op:sub,val:15}] | -30 |
| 46 | orange_mega_resonance | 超级共鸣 | card_duizi_orange.png | 对子[color=green]+20%[/color]，一点[color=green]+5[/color]，六点[color=green]+5[/color] | [{target:duizi_percent,op:add,val:20},{target:one_score,op:add,val:5},{target:six_score,op:add,val:5}] | -15 |
| 47 | orange_full_boost | 全面强化 | card_none_orange.png | 所有点数[color=green]+4[/color]，所有倍率[color=green]+8%[/color] | [{target:all_score,op:add,val:4},{target:all_percent,op:add,val:8}] | -20 |
| 48 | orange_reverse | 逆转乾坤 | card_six_orange.png | 最高点数与最低点数[color=green]互换[/color] | [{target:max_score,op:swap,val:min_score}] | -20 |

## 4. 特殊 target 说明

| target | 说明 | 对应变量 |
|--------|------|----------|
| one_score ~ six_score | 1-6点基础分 | Current.one_score ~ Current.six_score |
| none_percent | 无骰型倍率 | Current.none_percent |
| duizi_percent | 对子倍率 | Current.duizi_percent |
| shunzi_percent | 顺子倍率 | Current.shunzi_percent |
| tongse_percent | 同色倍率 | Current.tongse_percent |
| tongdui_percent | 同对倍率 | Current.tongdui_percent |
| tongshun_percent | 同顺倍率 | Current.tongshun_percent |
| all_score | 所有点数基础分 | 遍历 one~six_score |
| all_percent | 所有倍率 | 遍历 none~tongshun_percent |
| random_score | 随机一个点数 | 随机选择 one~six_score |
| min_score | 最低的点数 | 找出值最小的点数 |
| max_score | 最高的点数 | 找出值最大的点数 |

## 5. 代码改动清单

### 5.1 card_level_up.json
- 替换为新卡牌表（48张卡）
- `card_operate` + `card_value` → `card_effects` 数组

### 5.2 game_manager.gd — `_on_card_X_button_pressed()`
- 旧：读取 `card_operate` + `card_value`，调用 `_modifiy_value(card_id, card_operate, card_value)`
- 新：遍历 `card_effects`，对每个 effect 调用 `_apply_card_effect(effect)`

### 5.3 game_manager.gd — 新增 `_apply_card_effect(effect)` 函数
- 根据 `effect.target` 解析目标变量
- 根据 `effect.operate` 执行操作
- 支持 `add`/`sub`/`mul`/`swap`/`copy_from`/`set_to_max`/`set_to_avg`
- 处理 `all_score`/`all_percent`/`random_score`/`min_score`/`max_score` 特殊target

### 5.4 game_manager.gd — `_modifiy_value()` 函数
- 保留但标记为内部辅助函数
- 新增 `swap`/`copy_from`/`set_to_max`/`set_to_avg` 操作分支

### 5.5 game_manager.gd — `_set_level_up_card()` 函数
- 读取 `card_effects` 替代 `card_operate`/`card_value`
- 卡牌描述直接使用 `card_description`（BBCode格式，支持红绿颜色）

## 6. 纠结感验证

### 场景1：混合流（一点12/六点10/对子220%）
- [一点+5] → 安全+5
- [孤注一掷] → 六点+12但一点-4（12→8！）
- [骰子共鸣] → 对子+10%且一点+3（两个都提升但幅度小）
→ 选A安全但平庸，选B有风险，选C稳健但需要build配合

### 场景2：对子流（对子300%，一点5/六点5）
- [对子透支] → 对子+20%（300→360！）但无骰型-15%
- [均衡之道] → 所有点数+2，所有倍率+5%
- [极端特化·六] → 六点+20其他-3，all-in六点对子
→ A让对子更强但散牌更弱，B全面但平庸，C是all-in赌注

### 场景3：一点被堆高（一点25/其他8）
- [乾坤互换] → 一点和六点互换！六点变25！但一点变8…
- [追平] → 最低点数=25！但只提升一个
- [一点+5] → 一点变30，但其他还是8
→ A是逆转思路，B拉平短板，C继续强化优势

### 场景4：开局第一次升级
- [一点+5] → 安全
- [破釜沉舟] → 所有点数+3（+18！）但可能一个归零
- [二点增幅] → 二点+10%
→ A稳定，B期望值高但方差大，C看长期
