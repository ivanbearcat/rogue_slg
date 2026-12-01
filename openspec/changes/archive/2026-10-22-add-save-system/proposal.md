# add-save-system

## Why

Roguelike 的一局 run 通常持续几十分钟到数小时，任何原因的中途退出（计划内关闭、误触、有事离开）都会丢失全部进度，玩家只能从头重开。主菜单"继续"按钮目前是占位（`splash_menu.gd` 中直接打印"存档系统尚未实现"），游戏内 ESC 暂停菜单的"返回主菜单/退出游戏"也会静默丢弃整局。本作是回合制，回合边界存在天然的干净状态点，存档系统的实现风险集中在可控范围内，是补齐这项基础体验的正确时机。

## What Changes

- 新增 `SaveManager` autoload：在回合边界（敌方回合完全结束、我方回合开始之前）拍下内存快照；退出时将快照落盘到单槽 `user://` 存档文件
- 存档 schema 覆盖：`Current` 全部 run 级状态（以 `reset_run_state()` 清单为基线）、`game_manager` 商店与 debuff 池状态、棋盘实体（英雄/史莱姆展平为数据行）、`BuffSystem` 管线注册关系、`selected_hero`/`count_stage`/`count_round` 等流程上下文。RNG 状态不持久化（已确认取舍：读档后随机序列重新洗牌）
- `game_manager._ready()` 增加 `restoring_run` 分叉：跳过新开 run 的初始化链（重置/随机基础分/金币 15/随机生成史莱姆），改为从存档数据重建棋盘、商店、buff 管线
- 状态灌入遵循既有原则：直写 `_` 私有变量绕过副作用 setter，最后统一刷新 UI
- ESC 暂停菜单行为升级："返回主菜单" = 保存并回主菜单；"退出游戏" = 保存并退出游戏。两个按钮都是保存出口，不再存在静默丢档路径
- 主菜单"继续"按钮：有档时启用并显示存档进度（关卡/回合），无档时禁用置灰
- run 结束（死亡或通关）自动删除存档槽；防篡改轻量层：存档数据 JSON → gzip → AES-256-CBC + HMAC-SHA256 校验，完整性失败或解析失败时将坏档转存 `save.corrupt` 并禁用"继续"
- 存档文件带版本号字段，原子写（临时文件写成功后 rename）

## Capabilities

### New Capabilities

- `save-system`: 单槽 run 存档与续玩能力——回合边界自动快照、退出即保存、主菜单继续、读档场景重建、run 结束清档、坏档防护与完整性校验

### Modified Capabilities

<!-- 无。已核对 end-settlement-ui：结算画面"再玩一次/退出"按钮语义不变，run 结束清档由本能力自身的新 requirement 承载。 -->

## Impact

- **新增**：`scripts/autoload/save_manager.gd`（快照/灌入/编解码/原子写）；`scripts/autoload/game_save_codec.gd`（或并入 SaveManager 的加密层）
- **修改**：`scripts/autoload/current.gd`（暴露快照导出/灌入接口与 `_` 变量直写约定）、`scripts/game_manager.gd`（`_ready` 恢复分叉、重建函数）、`scripts/autoload/buff_system.gd`（按存档重建管线、`clear_run_buffs` 之外的恢复入口）、`scenes/pause_ui.gd`（按钮语义）、`scripts/ui/splash_menu.gd`（继续按钮门控）、`scripts/autoload/scene_manager.gd`（恢复标记传递）
- **数据**：新增用户数据文件 `user://save.bin`（单槽）与诊断产物 `save.corrupt`；`project.godot` 追加一个 autoload 注册
- **不受影响**：遥测（`telemetry.gd`）继续独立运行；`end_settlement_ui` 结算流程不变；`game_settings`（设置持久化）不变
- **风险集中点**：buff 实例本地状态盘点（design 阶段做 spike）；`Current` 副作用 setter 的灌入纪律
