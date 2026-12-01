# spec-library-distill 设计

## Context

前置已完成：openspec/ 已纳入 git（基线快照 886 文件，commit `b086328`），任何蒸馏动作可回滚。现有 128 个主 spec 中 55 个格式健康、73 个为 delta 残片；~900 条需求 / ~1400 场景，其中大量为同系统多角度重复与逐条目数据复述（buff.json/fx 配置里的内容被写成需求）。`validate --specs` 失败 75 项。

真值源约定：**当前代码与配置是行为的裁判**——`scripts/`（game_manager.gd、buff_system.gd、skill_system.gd、Current autoload 等）、`config/`（buff.json、debuff.json、stage_info.json、hero_skill.json 等）、`scenes/`。旧 spec 文本（含残片）只作为"行为线索"，与代码冲突时以代码为准；无法在代码中核实的描述直接丢弃。

用户拍板口径：只重述现在，不修复历史；内容归纳合并到 ~11 域；不做逐条"直搬/提取/丢弃"标注，以正确性为唯一标准。

## Goals / Non-Goals

**Goals:**
- ~11 个按域组织的主 spec，全部 `## Purpose` + `## Requirements` 标准格式，`validate --specs` 0 失败
- 每份 spec 200~400 行、单次可读；全库需求收敛至 ~250~300 条
- 每个域的产出经代码抽查核验（关键数字、边界条件、错误路径）
- 全程零游戏代码改动

**Non-Goals:**
- 不补写历史、不重建残片基线、不生成任何 delta
- 不为 buff/debuff/fx 等数据条目逐个立需求（数据目录收口）
- 不动进行中的 `splash-setting-esc-close` 变更；不写实现细节（函数名/节点路径）

## Decisions

- **D1 域划分终表（11 域，128 个旧 spec 全量收编）**：

| 新域 `openspec/specs/<id>/spec.md` | 收编旧 spec |
|---|---|
| `scoring-and-dice` | scoring、random-base-score、random-base-boost、random-type-boost、percentage-multiplier、score-heal、score-board-delta-float、post-attack-score-balloon、score-fire-shader、score-zone-visual、pattern-kill-count、four-color-resonance、color-brand、elite-gate-scoring-fix、scorched-earth-bonus-fix、dice-mastery、dice-type-gate、dice-type-level-display、dice-type-coin-reward、disable-dice-type、dice-adjust-skill |
| `buffs` | buff-family-config、buff-family-tags、buff-float-icon、buff-overlord、buff-run-cleanup、coin-family-buffs、blood-fury-buff、last-stand-buff、stand-guard-buff、vitality-buffs、resonance-chain-delayed、resonance-overlord-delayed、resonance-tradeoff-buffs、evolution-dice-boost、evolution-multiplier-boost、chromatic-frenzy、scorched-earth-buff、swarm-call、tax-collector-family、pre-attack-buff、data-driven-buff-pipeline、buff-debug-panel、buff-effect-fixes-v2、buff-bug-fixes、overlord-pulse-border |
| `debuffs` | debuff-severity、debuff-pool-no-repeat、debuff-texture-scene、stage-debuff、seal-debuff-expansion |
| `slimes-and-bosses` | slime-spawn、slime-split、slime-tide、slime-death-timing、slime-hud-preview、slime-reset-on-stage-start、slime-kill-empower、simultaneous-slime-spawn、simultaneous-slime-movement、boss-slime、boss-differentiation、boss-fixed-curse、elite-slime |
| `drops-and-levelup` | drop-slot、drop-slot-consumed-tracking、drop-slot-panel-row、drop-selection-ui、drop-type-boost、drop-multiplier-bonus、level-up-cards、level-up-card-select-ui、level-up-hp、card-effect-fluctuation |
| `tooltips` | bbcode-tooltip 与 bbcode-tooltip-system 合并、tooltip-color-rules、tooltip-text-formatter、dynamic-buff-tooltip、buff-tooltip-rendering、coin-skill-tooltip-rendering、elite-boss-tooltip、help-ui-tooltips、hero-skill-anim-tooltip |
| `fx-library` | fx-engine、fx-layer、fx-profile、fx-effect-spec、fx-effect-catalog、fx-preview、fx-addon-isolation |
| `hero-and-select` | hero-select、hero-class-battle-readiness、hero-skill-empower-ui |
| `combat-and-turns` | turn-process、turn-button-safety、late-turn-danger、undo-move、defense-mechanic、defense-bar-ui |
| `economy-and-shop` | coin-skill-shop、coin-skill-usage、swap-coin-skill、shop-buff-lock、shop-buff-purchase、shop-refresh-button、potion-system、buff-price-discount |
| `platform-meta` | save-system、telemetry-jsonl、end-settlement-ui、scene-transition-intro-performance、data-driven-stage-type、global-ui-sfx、impact-frame-sfx、progression-sfx、ui-alert-bubble、grid-hover-highlight、window-shake、click-position-grid-resolve、i18n-hot-switch |

归属争议（如某 buff 的价格契约属 buffs 还是 economy）在该域蒸馏时按"读者找什么"原则定：机制归系统域，买卖流程归 economy。

- **D2 蒸馏三轮过滤（每域统一流程）**：① **合并**——同域旧 spec 中语义重复的需求合而为一，保留更精确的表述；② **目录收口**——逐条目数据需求（"某 buff SHALL…"型）收口为一条数据目录契约 + 仅存特殊机制个例；③ **守门裁剪**——每条产出需求必须通过"外部可验证行为"检验：删函数名/节点路径等实现细节、删琐碎场景变体（同不变量的变体并成一个场景，每需求 1~3 个场景）。
- **D3 正确性双源核验**：每域蒸馏完成后，读该域关键源码与配置核对——数字参数、触发时机、边界条件、错误路径。旧文本与代码冲突时改写为代码所描述的行为；代码中找不到支撑的描述整条丢弃（宁缺勿错）。
- **D4 数据目录原则**：`buff.json`/`debuff.json`/fx 配置是条目行为的唯一真值源，spec 只契约化"配置文件结构与语义字段"（schema 级），并单列真正特殊的个例机制（如 buff-overlord 的族主机制、swarm-call 的额外生成）。替换新增条目不需改 spec。
- **D5 删除时序**：11 域全部蒸馏完成并逐域 commit 后，才一次性删除旧 `openspec/specs/` 与 `changes/archive/`（单次 commit）；随后 `openspec init` 校验结构、config.yaml 写入 context 与 rules（防复发纪律，proposal 已列）。删除动作被 git 基线完整兜底。
- **D6 在途变更保护**：`splash-setting-esc-close` 归档时需要 sync 目标域。处理：该变更完成归档（其 4/5 任务）后再执行删库步骤；若届时未完成，删库顺延，不阻塞蒸馏本身。

## Risks / Trade-offs

- [裁剪可能删掉真行为] → 缓解：D3 代码核验 + git 基线与逐域 commit 可回滚；被删内容在基线快照中永久可查。
- [合并导致语义漂移] → 缓解：合并仅限语义重复对，保留更精确表述；对合并结果做该域代码抽查。
- [新库与在途变更的 sync 交叠] → D6 顺序约束；蒸馏期间旧 specs 保持原样，始终是有效真值来源。
- [工作量分摊] → 11 域 × 核验，预计 3~5 次会话；每域独立提交，随时暂停/续做。
- [config.yaml rules 是提示级契约] → 无法硬性阻止未来残片复发；以 D5 的删除时序 + 终态 validate 作为收口检查点，把复发拦截在归档流程内（归档前必须过 sync）。
