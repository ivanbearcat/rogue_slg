## MODIFIED Requirements

### Requirement: Family color mapping for borders
霸主图标的轮廓呼吸光 SHALL use the family color from the existing FAMILY_COLORS constant in TooltipFormatter, deepened toward near-black by a uniform darken factor (default 0.8: 各家族色亮度约 ×0.2，仅保留少量家族色调偏移以区分家族，视觉上接近黑色):
- swarm: #8BC34A
- coin: #FFD700
- resonance: #42A5F5
- combo: #FF7043
- desperation: #AB47BC
- vitality: #66BB6A

（参考加深效果：swarm #8BC34A → ≈#1C270F，coin #FFD700 → ≈#332B00，resonance #42A5F5 → ≈#0D2131）

#### Scenario: Swarm family border color
- **WHEN** 潮涌霸主图标出现（swarm 家族凑齐）
- **THEN** 其轮廓呼吸光颜色为 #8BC34A 经加深（darken）后的接近黑色调（≈#1C270F），在浅色 BUFF 栏底上清晰可辨

#### Scenario: Multiple families activated simultaneously
- **WHEN** swarm 与 coin 两个家族均已凑齐、两个霸主图标同时存在
- **THEN** 潮涌霸主图标以 #8BC34A 加深后的轮廓光呼吸，金元帝国图标以 #FFD700 加深后的轮廓光呼吸，相互独立

## REMOVED Requirements

### Requirement: Overlord pulse border animation
**Reason**: 原"同族全部图标脉冲边框"从未被实现（代码中无对应机制且构造需求文本存在编码损坏），新设计将脉冲边框收敛为霸主图标常驻专属动画。
**Migration**: 霸主图标的常驻视觉行为见 ADDED 的 Overlord icon family glow。

### Requirement: Overlord container removal
**Reason**: 原需求"Overlord buff scripts SHALL NOT create any TextureRect UI elements"与新契约（霸主创建且仅创建自身图标）直接冲突；保留事实部分（主场景不含 overlord_row/overlord_container 节点、×1.5 逻辑不变）迁移至新需求。
**Migration**: 见 ADDED 的 Overlord icon node contract。

### Requirement: Border state synchronization
**Reason**: 该需求描述的"同族图标边框状态随购买同步"从未被实现（代码中无对应机制），且新设计将霸主常驻视觉收敛为霸主图标专属轮廓呼吸光，不存在逐图标的边框状态同步语义。
**Migration**: 霸主图标的底光出现时机、样式与生命周期由 ADDED 需求 Overlord icon family glow 与 Overlord icon display in buff bar 定义。

### Requirement: Overlord trigger visual feedback
**Reason**: 与 buff-overlord 中的触发视觉反馈需求内容重复且历史版本描述已失真（"闪同族全部图标"+"霸主 texture 为 null"的旧行为被替代）。触发闪烁的单一契约收敛于 buff-overlord 的 Overlord self-trigger flash。
**Migration**: 产出得分的霸主触发闪烁见 buff-overlord 的 Overlord self-trigger flash（含生机霸主过关触发改闪霸主自身）；绝境霸主免死救场的特殊时刻闪光见本能力 ADDED 需求 Desperation immunity trigger flash。

## ADDED Requirements

### Requirement: Overlord icon family glow
轮廓呼吸光 SHALL 为霸主图标专属：霸主图标自出现起 SHALL 常驻显示其 family 颜色的发光描边——一条沿图标 sprite alpha 轮廓（图形外侧）蔓延的细光线，其 alpha 在 0.25 与 0.80 之间往复呼吸，周期约 1.5 秒，持续至图标销毁；线宽 SHALL 保持纤细（默认约 2 源像素，shrink 到小图标显示尺寸后视觉上不足 1px）。描边 SHALL 只绘制在 sprite 画布自身的透明区域（图形边缘外），SHALL NOT 占用布局 margin 或外扩节点：霸主图标面板总尺寸 SHALL 与普通 buff 图标一致，图标 sprite 满铺。同族普通 buff 图标与其他家族图标 SHALL NOT 显示任何轮廓呼吸光。

#### Scenario: Overlord icon glows from activation
- **WHEN** 第 4 个同族 buff 被购买且霸主自动注册、图标出现
- **THEN** 霸主图标 SHALL 沿其 sprite 轮廓显示该 family 颜色的呼吸描边光，动画立即开始
- **AND** 图标面板总尺寸与普通 buff 图标一致（描边不外扩、不占布局）

#### Scenario: Family icons stay plain
- **WHEN** 某家族凑齐 ≥4 个普通 buff 图标显示在 BUFF 栏
- **THEN** 这些普通图标 SHALL 保持无描边光的平常状态，仅霸主图标有轮廓呼吸光

#### Scenario: Pulse persists across purchases
- **WHEN** 已激活家族的第 5 个普通 buff 被购买
- **THEN** 霸主图标轮廓呼吸光 SHALL 不改变，新购图标不获得描边光

### Requirement: Overlord icon node contract
主场景 SHALL 不存在 overlord_row 或 overlord_container 节点（保持既有状态，不回退）。霸主 buff 脚本在 `set_buff()` 期间 SHALL 恰好创建一个自身图标节点（复用 buff_texture 场景结构：PanelContainer 含内部 TextureRect）并加入 buff_container，纹理取自该霸主配置的 icon 路径；除此之外 SHALL NOT 创建其他任何 UI 节点。BuffSystem 的 ×1.5 乘法逻辑不变。

#### Scenario: Overlord activation adds exactly one icon
- **WHEN** an overlord buff is auto-activated (family count reaches 4)
- **THEN** 恰好一个霸主图标节点（PanelContainer 结构）被加入 buff_container，纹理取自其配置的 icon 路径
- **AND** the overlord buff is still registered in BuffSystem for multiplier logic

#### Scenario: overlord_row removed from scene
- **WHEN** the game starts
- **THEN** there is no overlord_row or overlord_container node in the scene tree
- **AND** buff icons are the only UI elements for displaying buff state

### Requirement: Overlord icon display in buff bar
家族凑齐且霸主自动注册时，系统 SHALL 将对应霸主图标显示于同族普通 buff 图标所在的 BUFF 栏容器中。图标纹理 SHALL 取自该霸主在 `buff.json` 条目的 `buff_icon` 路径；图标 SHALL 携带霸主元数据与 hover tooltip（含已激活状态标识）。图标 SHALL 常驻至其生命周期结束（新局清理/场景卸载），SHALL NOT 改变其他图标的显示或排列（新节点按获得顺序追加流式排布）。存档恢复包含已注册霸主时，重建路径 SHALL 使用与商店购买一致的图标创建路径。

#### Scenario: Icon appears when family completes
- **WHEN** 玩家购买第 4 个家族 buff，霸主自动注册
- **THEN** 霸主图标出现在 BUFF 栏（此前该家族无霸主图标）
- **AND** 图标纹理与 `buff.json` 配置的 buff_icon 一致

#### Scenario: Icon shows overlord tooltip
- **WHEN** 鼠标悬停霸主图标
- **THEN** tooltip SHALL 显示霸主名称、效果描述与已激活状态

#### Scenario: Icon restored with save
- **WHEN** 读取包含已注册霸主的存档（重建霸主行）
- **THEN** 重建后 BUFF 栏 SHALL 包含该霸主图标，与购买激活路径视觉一致

#### Scenario: Icon does not affect other icons
- **WHEN** 霸主图标被加入 BUFF 栏
- **THEN** 其他图标的位置与状态不变（新图标追加于流式排布末尾）

### Requirement: Overlord icon entrance celebration
霸主图标首次出现（凑齐自动注册瞬间）时，SHALL 对其执行一次 buff_pop_effect 类型的短亮闪作为入场庆祝；SHALL NOT 使用全局横幅、飘字或其他全屏提示；入场庆祝 SHALL NOT 阻塞购买流程。

#### Scenario: One-shot flash at completion
- **WHEN** 玩家购买第 4 个同族 buff，霸主图标浮现
- **THEN** 图标出现时 SHALL 亮闪一次作为庆祝
- **AND** SHALL NOT 出现任何全局提示/横幅

#### Scenario: Entrance celebration is one-shot in a run
- **WHEN** 同一局中霸主已存在，后续该霸主或其他霸主效果再触发
- **THEN** 不再发生入场庆祝闪（后续触发起用的是各霸主自身的标准触发闪光）

### Requirement: Desperation immunity trigger flash
绝境霸主的全局免死救场触发（原本的死亡结算被免除、HP 恢复至 1 的时刻）SHALL 闪绝境霸主图标一次。该触发不涉及得分产出，SHALL NOT 产生得分类飘字联动。

#### Scenario: 免死救场时霸主图标闪光
- **WHEN** HP 降至死亡线且存在未消耗的全局免死（desperation_overlord 已注册）
- **THEN** 免死生效（HP 恢复至 1）的同时，绝境霸主图标 SHALL 闪一次

#### Scenario: 无可用免死时无闪光
- **WHEN** HP 降至死亡线但无未消耗的全局免死
- **THEN** 游戏失败结算照常，绝境霸主图标无额外闪光
