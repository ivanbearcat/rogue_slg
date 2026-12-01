## Purpose

规范 debuff 共享展示场景（`scenes/debuff_texture.tscn`）的加载有效性与可靠降级行为：场景引用的资源必须存在，保证所有依赖该场景的 debuff 语义（含封印系的分值清0）在展示节点之外照常生效。

## ADDED Requirements

### Requirement: debuff 展示场景引用资源必须存在

`scenes/debuff_texture.tscn` 的 `ext_resource` 引用的资源路径 SHALL 全部存在于工程中，场景加载 SHALL 成功，使依赖它的 debuff 脚本 `set_buff()` 全部语句得以执行。

#### Scenario: point_seal debuff 完整注册并生效

- **WHEN** 通过任意入口（BOSS/精英/调试面板/测试）向玩家施加 `point_seal_N` debuff
- **THEN** `set_buff()` SHALL 执行到结束：debuff 图标出现在 DEBUFF 栏、被封��点数的分值被置为 0、原值被记账
- **AND** 该 debuff SHALL 成功注册进 debuff 管线（可按 `debuff_id` 查询到实例）

#### Scenario: 封印点数攻击不得分

- **WHEN** 封印生效期间玩家攻击包含被封印点数的组合
- **THEN** 被封印点数的基础分 SHALL 按 0 计分

### Requirement: 加载失败不得中断 debuff 语义

debuff 脚本在创建展示节点时 SHALL 对场景加载失败具备可观察的运行不中断行为：即便展示节点创建失败，分值/判定类的 debuff 语义逻辑 SHALL 继续执行，不出现"图标异常但功能失效"或静默失效的组合态。

#### Scenario: 展示节点创建失败时语义继续

- **WHEN** debuff 展示场景 `debuff_texture.tscn` 无法成功实例化
- **THEN** `set_buff()` 的语义逻辑（如封印清0）SHALL 仍被执行，不发生运行时错误中断
