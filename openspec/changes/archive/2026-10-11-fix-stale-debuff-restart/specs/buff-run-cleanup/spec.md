# buff-run-cleanup 规范（delta）

## Purpose

规范 run 级 buff 清理（死亡重开 / 退出重开 / 新局进入战局）的清理语义与安全性：新局清理 SHALL 为静默丢弃——不执行旧 buff 实例的恢复逻辑、不触碰已随旧场景释放的展示节点；关卡级清理 SHALL 维持现有恢复语义。保证带 debuff 死亡或中途退出后重开不产生脚本报错，且新局初始状态不被旧局快照污染。

## ADDED Requirements

### Requirement: 新局进入时 run 级 buff 清理为静默丢弃

战局新开（首次进入、死亡重开、退出重开、胜利后重开）时，run 级 buff 清理 SHALL 清空上一局注册的全部 buff 实例与初始化登记记录。清理过程 SHALL NOT 执行旧 buff 实例的恢复逻辑（如回写生效前快照值），SHALL NOT 将上一局状态回写到新局运行状态；新局的初始状态 SHALL 由新局自身的初始化重置链独立确定。

#### Scenario: 死亡重开后新局状态干净

- **WHEN** 玩家在 fragile 生效期间死亡，结算后选择再玩一次，新战局初始化完成
- **THEN** 新局防御为 boot 默认值（而非旧局 fragile 生效前的快照值），其余骰型/点数概率等初始状态均为新局重置链设定的默认值

#### Scenario: 旧实例恢复逻辑不再执行

- **WHEN** 上一局残留任意生命周期（STAGE/ELITE/ALWAYS/ONCE）的 buff 实例，新战局进入并执行 run 级清理
- **THEN** 清理仅丢弃实例本身，不调用实例的清理逻辑，不产生任何状态回写

### Requirement: buff 清理路径对已释放展示节点的可靠降级

任何 buff 清理路径（关卡级、run 级）对展示节点执行释放时，SHALL 先校验节点有效性；节点已释放或不存在时 SHALL 静默跳过释放动作，SHALL NOT 产生脚本报错，同一清理调用中的其余清理逻辑 SHALL 正常继续执行。

#### Scenario: 带 debuff 死亡重开无报错

- **WHEN** 玩家带着一个或多个 debuff 死亡，结算画面选择再玩一次（或退出到初始界面后再开局），新战局完成初始化
- **THEN** 旧局 debuff 清理过程不触发 "previously freed instance" 类脚本报错，新战局正常进入并完整初始化

### Requirement: 关卡级清理维持恢复语义

关卡结束与精英移除触发的 buff 清理 SHALL 维持现有行为：执行 buff 实例自身的清理逻辑，包括恢复生效前的 Current 状态与释放展示节点。

#### Scenario: 过关后 debuff 正常清除并恢复

- **WHEN** 过关触发关卡级清理（或技能移除精英 debuff 触发精英清理）
- **THEN** debuff 展示贴图正常移除，相关 Current 状态恢复为该 debuff 生效前的值，无报错
