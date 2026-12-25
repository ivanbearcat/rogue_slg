## Purpose

tooltip 域契约：一套 BBCode 富文本 tooltip 体系，替代 Godot 原生 tooltip 窗口——TooltipManager autoload 统一管理两类弹窗（文本弹窗与技能弹窗，互斥显示）、TooltipFormatter 集中负责格式化与着色、RichTooltip 组件承载 buff/debuff 图标的动态悬停提示。覆盖各挂接点：buff/debuff 图标、商店与金币技能、英雄技能（含帧动画）、精英/BOSS 史莱姆、帮助界面。颜色规则（增减数值/家族/标签）以格式化器常量为唯一真值源。

## Requirements

### Requirement: BBCode tooltip 弹窗组件

系统 SHALL 提供自定义 tooltip 弹窗（PanelContainer + MarginContainer + RichTextLabel 结构），支持 BBCode 富文本渲染，替代 Godot 原生 TooltipLabel。弹窗视觉风格 SHALL 为黑色半透明背景（不透明度 0.98）、白色 3px 边框、8px 圆角。弹窗内容 SHALL 按文本自适应大小，不截断、不溢出。

#### Scenario: 渲染颜色标签

- **WHEN** tooltip 弹窗的 RichTextLabel 接收 BBCode `[color=#0fff5b]+1[/color]` 文本
- **THEN** 弹窗中的"+1"文本显示为绿色(#0fff5b)

#### Scenario: 渲染图标与粗体标签

- **WHEN** tooltip 弹窗接收含 `[img=24]` 图标路径与 `[b]标签名[/b]` 的 BBCode 文本
- **THEN** 弹窗显示 24px 大小的图标，"标签名"显示为粗体

#### Scenario: 长文本自适应

- **WHEN** tooltip 的 BBCode 文本内容较长
- **THEN** 弹窗自动扩展高度完整显示所有内容，不截断

### Requirement: TooltipManager 单例与弹窗互斥

系统 SHALL 提供 TooltipManager autoload 单例，集中管理 tooltip 弹窗的显示与隐藏，避免各节点自建 popup。系统持有文本弹窗与技能弹窗两类弹窗，二者 SHALL 互斥：任意时刻至多一个弹窗可见。悬停带 tooltip 的节点时 SHALL 在鼠标附近位置显示弹窗（出现后位置固定），移出时 SHALL 立即隐藏；也 SHALL 支持在指定全局位置显示（固定位置模式，用于精英/BOSS 史莱姆）。悬停期间 SHALL 支持就地轻量更新文本而不重新定位。

#### Scenario: 全局唯一弹窗

- **WHEN** 鼠标从节点 A 移到节点 B，两个节点都有 BBCode tooltip
- **THEN** 节点 A 的 tooltip 先隐藏，然后节点 B 的 tooltip 显示，同一时刻至多一个弹窗

#### Scenario: 文本弹窗与技能弹窗互斥

- **WHEN** buff 文本 tooltip 正在显示，随后鼠标移至英雄技能按钮上
- **THEN** 文本弹窗关闭，技能弹窗显示，同屏不叠加

#### Scenario: 指定位置显示

- **WHEN** 以固定位置模式显示 tooltip
- **THEN** 弹窗出现在指定全局位置附近（按内容实际尺寸做边界修正后定位）

### Requirement: 视口边界自适应定位

tooltip 弹窗位置 SHALL 自适应视口边界：鼠标模式下以鼠标位置加偏移定位，右侧将超出时弹窗改放在鼠标左侧，下方将超出时改放在鼠标上方，左/上越界时贴边。固定位置模式同理按弹窗内容尺寸做边界修正，确保弹窗完全在视口内。

#### Scenario: 右侧超出屏幕

- **WHEN** 鼠标位于屏幕右侧，弹窗宽度会导致超出右边界
- **THEN** 弹窗改放在鼠标左侧显示，完全在屏幕内

#### Scenario: 下方超出屏幕

- **WHEN** 鼠标位于屏幕底部，弹窗高度会导致超出下边界
- **THEN** 弹窗改放在鼠标上方显示，完全在屏幕内

### Requirement: RichTooltip 组件与动态 buff tooltip

系统 SHALL 提供 RichTooltip 脚本组件（挂载于 buff/debuff 图标面板），悬停时动态生成 tooltip：节点持有 `buff_meta` 元数据时，按元数据中的 debuff 键区分 debuff（走 debuff 格式化）与 buff（走 buff 格式化），buff 的 tooltip SHALL 以悬停时刻的 `buff_meta` 与实例级附加文本实时生成——节点持有 `buff_instance` 元数据且实例有效时，附加文本取其实例的 `_get_tooltip_extra()` 返回值；实例缺失或失效时附加文本为空。基类 `_get_tooltip_extra()` SHALL 默认返回空串，未覆写的 buff tooltip 行为不变。悬停期间 SHALL 逐帧刷新 tooltip 文本使家族计数、叠层等动态数据实时更新。非 buff 场景（如结算界面条目）SHALL 支持以 `set_rich_tooltip()` 预置 BBCode 文本作为悬停内容。

#### Scenario: 悬停显示当前家族计数

- **WHEN** 一个潮涌系 buff 图标被悬停，且当前注册了 3 个潮涌系 buff
- **THEN** tooltip 显示潮涌霸主激活提示"当前：3/4"；购买第 4 个后再悬停显示"当前：4/4 已激活"

#### Scenario: 实例级动态附加文本

- **WHEN** 一个覆写了 `_get_tooltip_extra()` 的 buff（如烙印类 buff）图标被悬停
- **THEN** tooltip 在描述文本后附加该实例的动态文本行（如当前烙印颜色）

#### Scenario: 实例缺失或失效时回退

- **WHEN** buff 图标节点无 `buff_instance` 元数据，或引用的实例已失效
- **THEN** tooltip 以空附加文本生成，行为与无实例级 extra 时一致

#### Scenario: 悬停期间动态刷新

- **WHEN** tooltip 显示期间 buff 的家族计数发生变化（如场上史莱姆数量变化）
- **THEN** 悬停中的 tooltip 文本随刷新更新，不重新定位

### Requirement: 数值着色规则

格式化器 SHALL 将 tooltip 文本中的数值按规则着色："+N/+N%"模式标注为绿色(#0fff5b)粗体；"-N/-N%"模式标注为红色(#cc0808)粗体；"增加/加分/提升/强化/额外"等增加关键词后紧跟的数值标注为绿色粗体；"减少/下降/损失/禁用/扣/脆弱"等减少关键词后紧跟的数值标注为红色粗体；"变为N"模式标注为红色粗体（覆盖"1点的基础分数变为0"这类无明确正负号的 debuff 文本）。全部颜色常量 SHALL 集中定义在格式化器中，修改颜色只需一处改动。

#### Scenario: 明确增减符号着色

- **WHEN** tooltip 文本包含"+20%"或"-20%"
- **THEN** 该数值分别显示为绿色(#0fff5b)粗体、红色(#cc0808)粗体

#### Scenario: 关键词着色

- **WHEN** tooltip 文本包含"额外增加40%"或"得分下降20%"
- **THEN** "40%"标注为绿色粗体，"20%"标注为红色粗体

#### Scenario: 变为0 的 debuff 文本着色

- **WHEN** debuff tooltip 文本为"1点的基础分数变为0"
- **THEN** "变为0"中的数值以红色粗体标注

### Requirement: 家族与标签着色

格式化器 SHALL 为家族定义固定颜色与中文名映射，tooltip 中家族行以"X系"形式按家族色显示：潮涌(#8BC34A)、铸币(#FFD700)、共鸣(#42A5F5)、绝境(#AB47BC)、生机(#66BB6A)、猎杀(#E57373)、疾风(#4FC3F7)、进化(#FFB74D)。标签(tags) SHALL 以灰色(#AAAAAA)粗体高亮显示，与正文区分但不抢焦点；标签即使与家族名同词也使用标签灰色，家族色仅用于家族行。

#### Scenario: 家族名中文与着色

- **WHEN** tooltip 处理 family="swarm" 的 buff
- **THEN** 家族行显示"潮涌系"，以浅绿色(#8BC34A)显示（而非"swarm"英文原值）

#### Scenario: 标签灰色高亮

- **WHEN** tooltip 显示标签列表（如 on_attack、slime_count）
- **THEN** 每个标签名以灰色(#AAAAAA)粗体显示

### Requirement: Buff tooltip 布局与霸主进度提示

buff tooltip SHALL 使用统一布局：图标+名称行（金色 #FFD700 大字号，不加粗）→ 分割线 → 家族行（有家族时）→ 描述文本行（数值已着色，附加文本紧随其后）→ 霸主提示行 → 标签行（有标签时）。有家族且非领主的 buff SHALL 显示霸主激活进度：家族内 buff 数达到 4 时显示"[领主名]已激活"及领主效果，未满时显示"当前：N/4"；共鸣系在霸主激活时 SHALL 额外显示当前共振叠层行；领主 buff 自身 SHALL 显示"已激活 ✓"标识。

#### Scenario: 完整布局

- **WHEN** 格式化一个带图标、名称、家族、描述与标签的 buff
- **THEN** 输出依次包含图标+金色名称行、分割线、家族色"X系"行、着色描述行、霸主进度提示行与灰色标签行

#### Scenario: 霸主激活与未激活

- **WHEN** 某非领主 buff 的家族内 buff 数为 4（或以上）
- **THEN** 霸主提示行显示"已激活"及该家族领主效果；家族内不足 4 个时显示"当前：N/4"

#### Scenario: 领主 buff 显示已激活

- **WHEN** 格式化一个带 legendary 与 multiplicative 标签的领主 buff
- **THEN** 输出包含"（已激活 ✓）"标识行

### Requirement: Debuff tooltip 布局

debuff tooltip SHALL 使用统一布局：图标 + "▼ 减益"标识（红色 #cc0808）+ 名称行（金色大字号）→ 分割线 → 描述文本行（数值按红色倾向着色）。无家族无标签行。

#### Scenario: 典型 debuff 布局

- **WHEN** 格式化一个带图标与描述的 debuff（如"每次攻击的得分-20%"）
- **THEN** 输出包含图标、"▼ 减益"标识、名称行与红色着色的"-20%"描述行

### Requirement: Coin 技能与英雄技能 tooltip 格式化

金币技能 tooltip SHALL 格式化为：图标 + 名称行（金色大字号）→ 分割线 → 描述文本行（数值按增益倾向着色，无数值则不着色）。英雄技能 tooltip SHALL 格式化为：技能名称行 → 分割线 → 描述文本行（数值自动着色）；动画区由弹窗装配，格式化只产出文本。

#### Scenario: 增加类金币技能 tooltip

- **WHEN** 格式化描述为"能量+1"的金币技能
- **THEN** 输出包含图标、金色名称行与绿色粗体的"+1"描述

#### Scenario: 英雄技能 tooltip

- **WHEN** 格式化一个英雄技能行数据
- **THEN** 输出包含技能名称行、分割线与着色描述行

### Requirement: 精英/BOSS tooltip 格式化

精英/BOSS 史莱姆 tooltip SHALL 格式化为：标题行（精英为红色 #cc0808"★ 精英史莱姆"、BOSS 为紫色 #AB47BC"★ BOSS史莱姆"）→ 分割线 → 条件行 → 自身骰子行。精英条件行为击杀条件（"击杀条件："标签），BOSS 条件行为弱点行（"弱点："标签）并附加一次性说明"达成时本次攻击得分 ×2，并驱散 BOSS 的诅咒"；弱点已触发时 BOSS 条件行替换为灰色(#AAAAAA)"弱点已失效"。条件行共用句式"由 N 个或以上的史莱姆组成 X 骰型（骰型定义，需包含自身）"（N 取该史莱姆实际门槛数）：金色条件标签，数量 N 与骰型词以徽章样式强调（暗金底 #4a3800 + 金色 #FFD700），括号澄清行以琥珀色(#FFB74D)呈现。五门槛定义映射：对子→"点数相同"、顺子→"点数连续"、同色→"颜色相同"、同对→"颜色点数都相同"、同顺→"同色且点数连续"；未知门槛兜底"需要: <类型> ×N"。自身骰子行 SHALL 优先内嵌 24×24 骰面图标，缺失时降级为文字，不阻断渲染。

#### Scenario: 击杀条件统一句式

- **WHEN** 精英史莱姆门槛为同顺且门槛数为 2
- **THEN** 击杀条件表述为"由 2 个或以上的史莱姆组成 同顺 骰型（同色且点数连续，需包含自身）"，不出现可被读作"另外 2 个史莱姆"的"N 连"表述

#### Scenario: BOSS 弱点句式与一次性说明

- **WHEN** BOSS 弱点门槛为同顺且门槛数为 3，弱点未触发
- **THEN** 弱点行表述为"弱点：由 3 个或以上的史莱姆组成 同顺 骰型（同色且点数连续，需包含自身）"，随后显示"达成时本次攻击得分 ×2，并驱散 BOSS 的诅咒"说明

#### Scenario: BOSS 弱点失效态

- **WHEN** BOSS 弱点已触发后玩家悬停该 BOSS
- **THEN** 条件行显示灰色"弱点已失效"，不再显示达成说明；自身骰子行照常显示

#### Scenario: 五门槛定义映射

- **WHEN** 门槛类型分别为对子/顺子/同色/同对/同顺
- **THEN** 括号定义行分别为"点数相同，需包含自身"/"点数连续，需包含自身"/"颜色相同，需包含自身"/"颜色点数都相同，需包含自身"/"同色且点数连续，需包含自身"

#### Scenario: 自身骰子行

- **WHEN** 任意精英/BOSS 史莱姆 tooltip 渲染（自身骰子为红 5 点）
- **THEN** tooltip 含"自身骰子"行并内嵌红 5 点骰面图标；颜色或点数不同时图标随之对应

### Requirement: 技能 tooltip 弹窗与动画

技能 tooltip 弹窗 SHALL 在文本区之外提供动画区，按技能行数据的帧动画参数（图集路径、网格、帧范围、帧率、循环）从图集切片出帧序列：弹出后从配置起始帧开始、按配置帧率连续播放至结束帧并循环，配置范围之外的空帧 SHALL 不参与播放；动画区尺寸随帧尺寸与缩放参数确定，动画节点居中于区内。行数据缺少动画字段或素材无效时 SHALL 自动退化为仅含名称与描述的纯文本占位（隐藏动画区），且不产生运行时错误。弹窗关闭时动画 SHALL 暂停；再次显示 SHALL 从起始帧重新播放。显示期间弹窗位置固定，动画在原位持续播放。

#### Scenario: 完整循环播放

- **WHEN** 技能 tooltip 处于显示状态且行数据配置了动画
- **THEN** 动画从配置起始帧连续播放至结束帧后回到起始帧循环，速率与配置帧率一致

#### Scenario: 无动画字段退化

- **WHEN** 行数据不含动画字段（或图集素材无效）
- **THEN** 弹窗仅显示名称与描述文本，无动画区，无报错

#### Scenario: 隐藏暂停与重播

- **WHEN** 鼠标移出技能按钮使 tooltip 关闭，随后再次悬浮
- **THEN** 关闭时动画暂停不再消耗更新，重入时动画从起始帧重新播放

### Requirement: 技能 tooltip 挂接与原生提示去重

英雄技能图标区 SHALL 接入技能 tooltip：按技能行数据（当前配置仅含 soldier 行，按英雄过滤）绑定，悬停图标区整体弹出技能 tooltip，移出关闭。接入的节点 SHALL 清空原生 `tooltip_text`，悬浮时仅显示自定义 tooltip，不出现原生提示窗口双显。同一节点 SHALL 只挂一种 tooltip 体系（重新绑定时旧挂接被清理）。tooltip 不受技能禁用态影响：无能量遮罩覆盖的技能图标悬浮时仍弹出技能 tooltip。

#### Scenario: 悬浮已配置动画的技能

- **WHEN** 鼠标进入配置了动画行数据的技能图标区（如士兵技能 1），随后移出
- **THEN** 在鼠标附近弹出名称、描述与动画区的技能 tooltip（位置不超出视口），移出后关闭

#### Scenario: 悬浮接入按钮无双提示

- **WHEN** 鼠标悬浮已接入技能 tooltip 的按钮（原生 tooltip_text 已被清空）
- **THEN** 屏幕上仅出现技能 tooltip，无原生窗口提示

#### Scenario: 无能量禁用态的技能

- **WHEN** 技能处于无能量禁用态（图标被遮罩覆盖）
- **THEN** 悬浮其图标区仍弹出技能 tooltip

### Requirement: 精英/BOSS tooltip 触发与固定位置

精英/BOSS 史莱姆 tooltip SHALL 在玩家悬停到该史莱姆所在格子时显示（含该格任意像素），显示于史莱姆上方固定位置（不跟随鼠标移动）；移出该格 SHALL 隐藏。悬停判定按鼠标所在格解析，SHALL NOT 依赖史莱姆自身的鼠标进入信号。

#### Scenario: 悬停显示与固定位置

- **WHEN** 玩家鼠标悬停在精英史莱姆所在格子，并在格内移动
- **THEN** tooltip 显示在史莱姆上方且位置保持不变，内容含类型标识、击杀条件与自身骰子信息

#### Scenario: 移出隐藏

- **WHEN** 鼠标移出精英/BOSS 史莱姆所在格子
- **THEN** tooltip 隐藏

### Requirement: 帮助界面 tooltip

帮助界面 SHALL 为全部帮助项（骰型倍率、骰型组合、点数分值、骰子口袋、分数预告、Buff 栏、Debuff 栏、额外技能格、血瓶进度、经验条、护盾、能量、英雄技能、赋能按钮、结束回合、重置回合、使用血瓶、关闭帮助）提供 BBCode 富文本 tooltip：悬停在鼠标附近显示、移出隐藏、任一时刻至多一个。全部帮助项标题与正文 SHALL 集中维护在一个文本字典中并以帮助项 key 索引；修改某项文案 SHALL NOT 需要修改其他帮助项。说明内容 SHALL 与当前结算行为一致（骰型组合定义、等级规则、同一分组多骰型取最高、口袋骰子消耗、分数预告不含 BUFF 追加分、每升 5 级生命上限+1 不回血、精英击杀可提前清除 DEBUFF、BOSS 不可击杀且弱点达成（得分 ×2）可驱散其诅咒、英雄技能数字键 1/2/3 与额外技能 Q/W/E、重置回合恢复到回合开始的全量状态等）。语言切换时 SHALL 按当前语言重新生成已绑定帮助项的 tooltip 且不改变绑定关系；帮助界面隐藏时 SHALL 回收残留 tooltip；接入 SHALL NOT 改变帮助界面布局与关闭行为。

#### Scenario: 悬停与互斥

- **WHEN** 玩家将鼠标移入"骰型组合"标注区域，再直接移入另一帮助项
- **THEN** 显示骰型组合的 BBCode 说明（含五种骰型与示例）；切换目标时先回收原 tooltip 再显示新说明，不叠加

#### Scenario: 文案与结算一致

- **WHEN** 玩家查看骰型组合说明且同一组骰子同时满足多种骰型
- **THEN** 文案说明该组只按得分最高的一种骰型计分，不重复叠加

#### Scenario: 重置回合说明与行为一致

- **WHEN** 玩家查看"重置回合"帮助项
- **THEN** 文案说明恢复到回合开始时的全量状态（含位置、能量、赋能、金币、金币技能、血瓶、血量、骰面等）且仅未攻击时可重置，与实际恢复行为一致

#### Scenario: 语言切换与关闭回收

- **WHEN** 帮助项已绑定 tooltip 时切换游戏语言，或某项 tooltip 正在显示时关闭帮助界面
- **THEN** 后续悬停显示当前语言文案且绑定关系不变；关闭时 tooltip 立即隐藏，不遮挡战局

### Requirement: 动态绑定挂接点

商店与技能栏等挂接点 SHALL 经 TooltipManager 绑定 tooltip：商店 buff 图标、商店金币技能图标、技能替换按钮、金币技能槽 SHALL 使用动态绑定（存源数据与格式化器，悬停时刻才做翻译与格式化），使语言热切换与动态数据（如家族计数）都取悬停时刻的实时值；结算界面条目 SHALL 以 RichTooltip 预置格式化文本；调试面板按钮 SHALL 以静态绑定显示 buff 格式化结果。绑定前 SHALL 清空节点原生 tooltip_text 避免双显。

#### Scenario: 商店 buff 图标动态格式化

- **WHEN** 鼠标悬停商店 buff 图标
- **THEN** 以该条目的源数据在悬停时刻经 buff 格式化生成 tooltip（含实时家族计数与当前语言文案）

#### Scenario: 金币技能槽绑定

- **WHEN** 金币技能槽获得新技能或语言切换后悬停
- **THEN** tooltip 按当前技能行数据与当前语言生成，无原生提示双显

### Requirement: 选人画面悬停 tooltip

选人画面的职业卡与 BOSS 选择格 SHALL 接入 TooltipManager 动态绑定 tooltip：悬停时在鼠标附近显示、移出即隐藏；SHALL 在悬停时刻才做翻译与格式化（语言热切换后再次悬停取实时值）；绑定 SHALL 清空节点原生 tooltip_text 避免双显。BOSS 行的空占位格 SHALL NOT 绑定 tooltip（悬停无弹窗）。

#### Scenario: 悬停显示与移出隐藏

- **WHEN** 鼠标悬停到职业卡或 BOSS 格上再移开
- **THEN** 悬停时弹窗在鼠标附近显示对应内容，移开后立即隐藏

#### Scenario: 空占位格无 tooltip

- **WHEN** 鼠标悬停到 BOSS 行预留的空占位格
- **THEN** 不显示任何弹窗

#### Scenario: 语言热切后悬停取实时值

- **WHEN** 切换语言后再次悬停同一格
- **THEN** 弹窗内容按当前语言在悬停时刻重新翻译与格式化

### Requirement: 选人画面职业卡 tooltip 内容

职业卡 tooltip SHALL 显示：职业名称行、移动力行（按该职业配置的移动力，"N 格"）、技能行（按技能配置中该职业的行，逐条"技能名：描述"）；该职业在技能配置中无行时（占位职业）SHALL 显示"技能待实装"占位行替代技能行，SHALL NOT 编造未实装的技能特性。技能实装并补配置后，tooltip SHALL 自动展示新行（内容由配置驱动）。

#### Scenario: 士兵卡显示技能简介

- **WHEN** 悬停士兵职业卡
- **THEN** 弹窗显示职业名、移动力与三技能的名称与描述（与技能配置一致，数值按格式化器规则着色）

#### Scenario: 占位职业显示待实装

- **WHEN** 悬停无技能配置行的职业卡（当前法师/弓箭手）
- **THEN** 弹窗显示职业名与移动力，技能区显示"技能待实装"，不显示虚构技能描述

### Requirement: 选人画面 BOSS 格 tooltip 内容

BOSS 格 tooltip SHALL 显示：BOSS 名称行（BOSS 语义色）、弱点行（与场内 BOSS 弱点句式同源：门槛骰型与骰数 + "达成时本次攻击得分 ×2，并驱散 BOSS 的诅咒"说明）、固定诅咒行（逐条按 debuff 格式化）、常驻能力行（逐条按 debuff 格式化）。内容 SHALL 取自选中 BOSS 的注册表条目与 debuff 配置按 ID 查行；条目缺失对应字段时对应行 SHALL 省略且不产生错误。

#### Scenario: 混沌之王 tooltip 结构

- **WHEN** 悬停混沌之王 BOSS 格
- **THEN** 弹窗依次显示 BOSS 名称、弱点行（同顺 3 骰 + ×2 与驱散说明）、固定诅咒攻击削弱行、常驻能力混沌变换行

#### Scenario: 条目缺行省略

- **WHEN** 某注册表条目未配置常驻能力时悬停该 BOSS 格
- **THEN** 弹窗省略常驻能力行，其余行正常显示，无错误
