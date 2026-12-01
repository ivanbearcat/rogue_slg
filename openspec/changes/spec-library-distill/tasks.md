# spec-library-distill 任务清单

统一流程（每域任务默认包含，不重复写）：按 design D2 三轮过滤（合并 → 目录收口 → 守门裁剪）产出新 spec；按 D3 读关键源码/配置核验数字、触发时机、边界；`openspec validate --specs` 中该域 0 失败；完成即 git commit（一域一 commit，可单独回滚）。产出路径固定 `openspec/specs/<域id>/spec.md`。

## 1. 首域校准（用最新鲜的域验证方法）

- [x] 1.1 `hero-and-select`：合并 hero-select、hero-class-battle-readiness（昨日新写，基线即当前正确）与 hero-skill-empower-ui（赋能授权/无能量拒绝）。核验：`scripts/ui/hero_select.gd`、`scripts/game_manager.gd`（hero_property、_set_hero_skill_scripts）、`scripts/skill_system.gd`、`scripts/ui/skill_1_ui.gd`。

## 2. 中等域（结构清晰，快速铺开）

- [x] 2.1 `tooltips`：bbcode-tooltip 与 bbcode-tooltip-system 合并为一份（组件 + 触发 + 位置对齐 + 颜色规则 + 各挂接点），其余 tooltip 旧 spec 收编。核验：TooltipManager autoload、tooltip_popup 场景、`config/hero_skill.json` 的 soldier 过滤。
- [x] 2.2 `combat-and-turns`：回合流转、回合按钮安全锁、late-turn-danger、undo-move、defense 机制与血条 UI。核验：`scripts/game_manager.gd` 回合函数、`scripts/hero_state/move.gd`、defense 相关 buff/飘字。
- [x] 2.3 `slimes-and-bosses`：生成/同帧生成/移动/死亡时序/分裂/潮汐/HUD 预览/过关复位/击杀赋能 + boss 三家（boss-slime、differentiation、fixed-curse）与 elite。核验：`_pre_create_slime`/`_create_slime`/`_spawn_threat_slime`、slime 脚本目录、boss/elite 分支。
- [x] 2.4 `drops-and-levelup`：掉落槽（含 consumed-tracking、panel-row）、选择 UI、类型/倍率加成 + 升级三件套（cards/select-ui/hp）与 card-effect-fluctuation。核验：掉落与升级流程、升级卡配置。

## 3. 大域（内容最多，最后攻坚）

- [x] 3.1 `scoring-and-dice`：计分核心（随机基础分/加成/倍率/飘字/火纹/区域视觉/pattern-kill/four-color/color-brand/elite-gate 修正）+ 骰型系统（mastery/gate/level-display/coin-reward/disable/adjust）。核验：`ScoringAlgorithm`、Current 计分变量、骰型逻辑。
- [x] 3.2 `buffs`（最大域）：数据目录收口为主——buff.json 结构/家族/生命周期/价格 schema 一条目录契约；单列特殊机制（overlord 族主、resonance 三系、vitality/last-stand/stand-guard/swarm-call/tax-collector/pre-attack/evolution/chromatic/scorched-earth、float-icon、debug-panel、data-driven-pipeline、run-cleanup、effect-fixes-v2 与 bug-fixes 中仍存活的契约）。核验：`scripts/buff_system.gd`、`config/buff.json`、buff 脚本目录。
- [ ] 3.3 `debuffs`：debuff.json 目录契约 + severity 分级、pool-no-repeat、texture-scene、stage-debuff、seal-debuff-expansion。核验：`config/debuff.json`、debuff 脚本目录。
- [ ] 3.4 `fx-library`：引擎/层级/profile/效果 spec 与目录契约/预览/addon-isolation。核验：`shaders/`、fx 脚本与效果配置。
- [ ] 3.5 `economy-and-shop`：金币、技能商店（shop/usage/swap）、buff 商店（lock/purchase/refresh/price-discount）、药水系统。核验：商店 UI 脚本、金币与能量流程。
- [ ] 3.6 `platform-meta`：save-system、telemetry-jsonl、end-settlement-ui、scene-transition-intro-performance、data-driven-stage-type、三组音效（global/impact/progression）、ui-alert-bubble、grid-hover-highlight、window-shake、click-position-grid-resolve、i18n-hot-switch。核验：SaveManager、EventBus 遥测、SceneTransition/EffectManager。

## 4. 收尾（旧库退役）

- [ ] 4.1 完整性核对：11 域全绿后，对照 design D1 终表确认 128 个旧 spec 无一漏收编（残片与健康的都算数），输出核对结论。
- [ ] 4.2 删库：确认 `splash-setting-esc-close` 已归档（未归档则顺延本任务），一次性删除旧 `openspec/specs/` 与 `changes/archive/`，git commit。
- [ ] 4.3 重 init 与防复发：`openspec init` 校验结构；`openspec/config.yaml` 写入 context（项目背景：Godot 4.7 SLG、关键 autoload、config 目录约定）与 rules（归档前必须 sync；bug 修复写既有能力不建新能力；流程/工程规范不进 specs/）。
- [ ] 4.4 终态验证与收口：`openspec validate --specs` 0 失败、`openspec list --specs` ≈11 个、全库文件数 ≤ ~30；git log 确认逐域提交链完整。
