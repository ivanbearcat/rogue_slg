## Purpose

共鸣链延迟叠层，同色类骰型触发时累加层数
## Requirements
### Requirement: resonance_chain 鍩轰簬鍚岃壊绫婚鍨嬭Е鍙戝欢杩熷彔灞?
`resonance_chain` buff SHALL 鍦? post_attack 鏃跺簭鎵ц銆傚叾 `process_buff()` SHALL 鍒ゅ畾鏈鏀诲嚮鏄惁瑙﹀彂浜嗗悓鑹茬被楠板瀷锛坄Current.active_dice_types` 鍖呭惈 `tongse`銆乣tongdui` 鎴? `tongshun` 涓殑浠绘剰涓?涓級銆?

#### Scenario: 瑙﹀彂鍚岃壊绫婚鍨?
- **WHEN** 鏈鏀诲嚮 `Current.active_dice_types` 鍖呭惈 `tongse`
- **THEN** `resonance_chain` SHALL 璇嗗埆涓?"宸茶Е鍙戝悓鑹茬被楠板瀷"

#### Scenario: 鏈Е鍙戝悓鑹茬被楠板瀷
- **WHEN** 鏈鏀诲嚮 `Current.active_dice_types` 浠呭寘鍚? `duizi`銆乣shunzi` 鎴栦负绌?
- **THEN** `resonance_chain` SHALL 璇嗗埆涓?"鏈Е鍙戝悓鑹茬被楠板瀷"

### Requirement: 瑙﹀彂鍚岃壊绫婚鍨嬫椂鍙犲眰澧炲姞骞朵綔鐢ㄤ簬涓嬫鏀诲嚮
褰撴湰娆℃敾鍑昏Е鍙戜簡鍚岃壊绫婚鍨嬫椂锛宍resonance_chain` SHALL 灏嗗彔灞傚?嶇巼 `chain_multiplier` 澧炲姞 0.10锛堟棤涓婇檺锛夈?傝鍙犲眰 SHALL NOT 鍦ㄦ湰娆℃敾鍑讳骇鐢熷姞鍒嗭紝SHALL 鍦ㄤ笅涓?娆℃敾鍑荤殑 post_attack 鏃讹紝浠? `int(Current.once_total_score 脳 chain_multiplier)` 鍔犲垎鍒? `Current.total_score`銆?

#### Scenario: 棣栨瑙﹀彂涓嶇珛鍗冲姞鍒?
- **WHEN** `chain_multiplier` 鍒濆涓? 0.0锛屾湰娆℃敾鍑昏Е鍙戝悓鑹茬被楠板瀷锛宍Current.once_total_score` 涓? 100
- **THEN** 鏈 `process_buff()` SHALL NOT 淇敼 `Current.total_score`
- **AND** `chain_multiplier` SHALL 鍙樹负 0.10

#### Scenario: 绗簩娆℃敾鍑诲簲鐢ㄥ彔灞?
- **WHEN** 涓婃鏀诲嚮鍚? `chain_multiplier` 涓? 0.10锛屾湰娆℃敾鍑? `Current.once_total_score` 涓? 200锛堟棤璁烘湰娆℃槸鍚﹁Е鍙戝悓鑹茬被楠板瀷锛屽彔灞傛晥鐩婂厛搴旂敤锛?
- **THEN** `resonance_chain` SHALL 鍔? `int(200 脳 0.10) = 20` 鍒? `Current.total_score`
- **AND** 涔嬪悗 SHALL 鏍规嵁鏈鏄惁瑙﹀彂鍚岃壊绫婚鍨嬭皟鏁? `chain_multiplier`

#### Scenario: 鍙犲眰鏃犱笂闄愮疮鍔?
- **WHEN** 杩炵画 5 娆℃敾鍑婚兘瑙﹀彂鍚岃壊绫婚鍨?
- **THEN** 绗? 5 娆″悗 `chain_multiplier` SHALL 涓? 0.50锛?5 脳 0.10锛?

### Requirement: 鏈Е鍙戝悓鑹茬被楠板瀷鏃跺彔灞傝“鍑?
褰撴湰娆℃敾鍑绘湭瑙﹀彂鍚岃壊绫婚鍨嬫椂锛宍resonance_chain` SHALL 灏? `chain_multiplier` 鍑忓皯 0.10锛屾渶浣庤“鍑忚嚦 0.0锛圫HALL NOT 鍙樹负璐熸暟锛夈?傝“鍑? SHALL 鍦ㄥ簲鐢ㄦ湰娆″彔灞傛晥鐩婁箣鍚庢墽琛屻??

#### Scenario: 琛板噺浣嗕笉浣庝簬闆?
- **WHEN** `chain_multiplier` 涓? 0.30锛屾湰娆℃敾鍑绘湭瑙﹀彂鍚岃壊绫婚鍨?
- **THEN** 搴旂敤鏈鍙犲眰鍔犲垎鍚庯紝`chain_multiplier` SHALL 鍙樹负 0.20

#### Scenario: 宸蹭负闆舵椂涓嶈“鍑?
- **WHEN** `chain_multiplier` 涓? 0.0锛屾湰娆℃敾鍑绘湭瑙﹀彂鍚岃壊绫婚鍨?
- **THEN** `chain_multiplier` SHALL 淇濇寔 0.0

### Requirement: resonance_chain 璺ㄦ敾鍑讳繚鎸佸彔灞傜姸鎬?
`chain_multiplier` SHALL 浣滀负 buff 瀹炰緥鐘舵?佽法澶氭鏀诲嚮淇濇寔锛孲HALL NOT 鍦ㄦ瘡娆? `process_buff()` 鍚庨噸缃?俙clear_buff()` SHALL 灏? `chain_multiplier` 閲嶇疆涓? 0.0銆?

#### Scenario: 鍙犲眰璺ㄦ敾鍑讳繚鎸?
- **WHEN** 绗? 1 娆℃敾鍑昏Е鍙戝悓鑹茬被楠板瀷锛坄chain_multiplier` 鈫? 0.10锛夛紝绗? 2 娆℃敾鍑诲啀娆¤Е鍙?
- **THEN** 绗? 2 娆″簲鐢? `int(once 脳 0.10)` 鍔犲垎鍚庯紝`chain_multiplier` SHALL 鍙樹负 0.20

#### Scenario: clear_buff 閲嶇疆鍙犲眰
- **WHEN** `chain_multiplier` 涓? 0.40锛岃皟鐢? `clear_buff()`
- **THEN** `chain_multiplier` SHALL 鍙樹负 0.0

### Requirement: resonance_chain tooltip displays current chain multiplier
`resonance_chain` buff SHALL 覆写 `_get_tooltip_extra()` 方法，在 hover 时动态返回包含当�?`chain_multiplier` �?BBCode 文本行。文案格�?SHALL �?"当前叠层：N层（+M%�?，其�?`N = int(chain_multiplier / 0.10)`（每 0.10 为一层），`M = int(chain_multiplier * 100)`。文�?SHALL 使用共鸣系家族色 #42A5F5 着色�?
#### Scenario: 零叠层时显示
- **WHEN** resonance_chain �?chain_multiplier �?0.0，buff图标被hover
- **THEN** tooltip SHALL 包含 "当前叠层�?层（+0%�? 且以 #42A5F5 着�?
#### Scenario: 一层叠层时显示
- **WHEN** resonance_chain �?chain_multiplier �?0.10，buff图标被hover
- **THEN** tooltip SHALL 包含 "当前叠层�?层（+10%�? 且以 #42A5F5 着�?
#### Scenario: 三层叠层时显�?- **WHEN** resonance_chain �?chain_multiplier �?0.30，buff图标被hover
- **THEN** tooltip SHALL 包含 "当前叠层�?层（+30%�? 且以 #42A5F5 着�?
#### Scenario: 叠层变化后tooltip更新
- **WHEN** resonance_chain �?process_buff �?chain_multiplier �?0.10 调整�?0.20，随后buff图标被hover
- **THEN** tooltip SHALL 显示 "当前叠层�?层（+20%�?

