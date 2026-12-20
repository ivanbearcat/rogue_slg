## Purpose

debuff 域契约：debuff 数据目录（debuff.json 为条目唯一真值源，含严重度分级）、跨关卡不重复的随机诅咒池、debuff 的施加入口与生命周期、封印系参数化条目（点数封印/骰型封印）的双存储归零与恢复、debuff 展示纹理场景的有效性，以及目录结构约定。防御类 debuff（破甲/脆弱）的数值机制见 combat-and-turns 域；精英/BOSS 施加流程见 slimes-and-bosses 域。

## Requirements

### Requirement: Debuff 数据目录契约

debuff 配置 SHALL 集中于单一 debuff.json 文件，条目 SHALL 契约化如下结构：debuff_id（唯一标识）、名称与图标路径（debuff_icon）、脚本路径（debuff_res，位于 debuff 脚本目录）、时序（debuff_type）、严重度（severity：normal / boss，缺省为 normal）、data（条目自有参数，如封印列表）。debuff 图标 SHALL 集中于独立的 debuff 图标目录（敌人类型图标保留在 enemy_icon 目录）；debuff 脚本 SHALL 与 buff 脚本分目录存放。条目的具体数值效果由配置与脚本承载，替换或新增条目不需改本规格。

#### Scenario: 单一配置文件

- **WHEN** 游戏加载 debuff 数据
- **THEN** 仅从 debuff.json 读取全部条目，不存在独立的 boss 专属配置文件

#### Scenario: 严重度字段

- **WHEN** 加载任一 debuff 条目
- **THEN** 其 severity 为 normal 或 boss；未声明时按 normal 处理

### Requirement: 严重度分级与随机池

随机诅咒池 SHALL 仅包含 severity 为 normal 的条目：关卡 debuff、精英史莱姆与 BOSS 的随机诅咒均从该池抽取。severity 为 boss 的条目 SHALL NOT 进入随机池（如攻击削弱等 BOSS 专属固定诅咒），仅能按 ID 由固定诅咒配置直接施加（查找遍历全量数据，不限于随机池）。

#### Scenario: 随机池排除 boss 严重度

- **WHEN** 构建随机诅咒候选池
- **THEN** boss 严重度条目不出现在候选池中

#### Scenario: 固定诅咒按 ID 施加

- **WHEN** BOSS 配置的固定诅咒列表包含 boss 严重度条目
- **THEN** 按 ID 从全量数据中查找并正常实例化注册，不进入已用记录的随机池

### Requirement: 跨关卡不重复抽取

系统 SHALL 维护 run 级的已用 debuff 记录：随机抽取 SHALL 从候选池排除已用条目，确保整局内每种随机池 debuff 至多出现一次；选中的 ID 追加进记录，记录随存档持久化、新局开始时清空。抽取 SHALL 统一入口完成"排除已用 → 随机选 1 → 追加记录"；候选池耗尽时返回空结果，调用方跳过施加，不崩溃。同一实体的多条随机诅咒批量抽取同样走该入口且互相排除。

#### Scenario: 后续关卡排除已用

- **WHEN** 第 3 关精英已抽中某 debuff，第 6 关精英再次抽取
- **THEN** 候选池不含该 debuff，新选中的 ID 追加记录

#### Scenario: 新局清空

- **WHEN** 新一局开始
- **THEN** 已用记录清空，随机池恢复全量

#### Scenario: 池耗尽安全跳过

- **WHEN** 随机池全部条目已被使用后仍触发抽取
- **THEN** 返回空结果，跳过本次施加，不报错

### Requirement: 封印唯一性

随机诅咒的批量抽取 SHALL 保证封印类条目（点数封印与骰型封印）在同一生效窗口内至多一条：同一批次抽取中抽中任一封印类条目后，该批次剩余候选 SHALL 排除全部封印类条目。已生效封印随过关清除，不跨关卡追溯。

#### Scenario: 批次内第二条封印被排除

- **WHEN** 精英一次抽取 3 条随机诅咒且已抽中任一封印类条目
- **THEN** 该批次剩余候选不含任何点数封印或骰型封印条目

#### Scenario: 过关后封印可再次出现

- **WHEN** 上一关的封印已随过关清除，下一关精英开始抽取
- **THEN** 封印类条目回到候选池，可被再次抽中

### Requirement: Debuff 施加与生命周期

关卡级自动施加 debuff SHALL NOT 使用：debuff 由精英/BOSS 史莱姆生成时施加，以精英（ELITE）生命周期注册（满足门槛击杀时统一清除，见 slimes-and-bosses 域），并显示出现提示（精英/BOSS 出现与获得的 debuff 图标）。施加过程 SHALL 记录获得遥测。禁用掉落格子类 debuff 生效期间，掉落格子的骰子 SHALL 被清空且不再接收新骰子（掉落流程按其存在短路）。

#### Scenario: 精英施加

- **WHEN** 精英史莱姆生成并随机抽中 1 个 debuff
- **THEN** 以 ELITE 生命周期注册，界面显示"精英出现！"与 debuff 图标，记录获得遥测

#### Scenario: 掉落封禁

- **WHEN** 禁用掉落格子 debuff 在玩家回合前管线中生效且攻击产生掉落骰子
- **THEN** 掉落格子被清空，本回合不再存入掉落骰子

### Requirement: 封印系参数化条目

点数封印与骰型封印 SHALL 以参数化独立条目配置（点数封印 1～6 各封一个点数、骰型封印五种各封一个骰型），共用同一脚本、固定图标，从条目 data 中的封印列表读取目标（脚本不做运行时随机化）。点数封印生效时 SHALL 记账被封印点数的基础分原值并归零，执行时重申归零（封印期间产生的增量吸收进记账值），清除时按记账恢复；骰型封印除计分板显示值外 SHALL 同步将倍率配置表中该骰型整列归零（存各档原值，清除时恢复），封印期间两处产生的增量同样吸收进记账值并在清除时归还。封印条目的标记与恢复语义随存档持久化。

#### Scenario: 点数封印归零与恢复

- **WHEN** 封印 3 点的 debuff 生效（3 点基础分 8），封印期间获得 +2 加成，随后关卡结束清除
- **THEN** 生效时 3 点归 0（记账 8），期间加成被吸收进记账值，清除时 3 点恢复为 10

#### Scenario: 骰型封印双存储同步

- **WHEN** 同对封印生效
- **THEN** 计分板同对倍率显示为 0 且倍率配置表中同对整列归零（结算按 0 倍率计分）；清除时两处按记账恢复

#### Scenario: 预览重置不破封印

- **WHEN** 封印生效期间玩家框选又取消（倍率显示值被表内数据重写）
- **THEN** 重申归零保持封印态，不出现"显示值复活"的解除假象

### Requirement: Debuff 展示纹理场景

debuff 展示场景 SHALL 引用全部存在的资源并可正常加载，使各 debuff 脚本的注册语句（图标入 debuff 栏 + tooltip）得以完整执行。展示节点创建失败时 SHALL NOT 中断 debuff 语义：分值/倍率封禁等逻辑继续生效，不出现"图标异常且功能失效"的组合态；展示节点释放 SHALL 先校验有效性，已释放时静默跳过。

#### Scenario: 完整注册

- **WHEN** 通过任意入口施加一个封印 debuff
- **THEN** 图标出现在 debuff 栏、tooltip 可查看，语义逻辑生效并可按 ID 查询到实例

#### Scenario: 语义优先于展示

- **WHEN** 展示场景无法实例化
- **THEN** 封禁语义照常生效，不发生运行时错误中断
