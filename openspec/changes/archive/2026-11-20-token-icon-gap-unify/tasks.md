## 1. 探针断言收紧（先红后绿的回归闸门）

- [x] 1.1 收紧 `score_show_probe.gd` 的"token 图标与数字并排"断言（初版为源像素几何口径，在未修复 HEAD 跑 probe 验证 FAIL 有拦截力；实现期渲染实测发现 pivot 语义下源几何与视觉脱钩，已升级为视觉投影口径：icon 墨迹右缘与数字 ink 左缘的屏幕距离落在贴合区间 ±2px，大缝/真压叠双向拦截——勘误见 design）
- [x] 1.2 顺带为"间隔归一"补一条场景断言：对透明边差异大的两枚图标（如 dice_mastery 与 gold_overlord）分别 setup token，断言两 token 的 icon rect 显示尺寸一致；在未裁剪状态跑 probe 验证 FAIL

## 2. GAP 视觉口径定稿（C）

- [x] 2.1 `scripts/ui/score_token.gd` 的 `ICON_LABEL_GAP` 按 pivot 语义渲染实测定稿 -37.0（视觉压叠 0.25px，恢复"并排轻微压叠"定稿观感；原文"改回 -2"的笔误回写诊断属旧 pivot 几何——那时 -36 数字真压图标，当代码下 -2 反而是 34.75px 大缝，勘误见 design），核对注释与值一致；跑 probe 验证任务 1.1 断言转 PASS、既有断言全绿

## 3. 图标内容裁剪归一化（A）

- [x] 3.1 `scripts/ui/score_balloon_orchestrator.gd` 的 `_load_icon`：加载成功后逐像素扫描 alpha 内容 bbox，以 `AtlasTexture`（region = 内容区）包装返回，包装结果存入 `_icon_cache`；load 失败仍缓存 null 的回退路径不变。跑 probe 验证任务 1.2 断言转 PASS、mock 回退场景（负向纯数值 token）不受影响
- [x] 3.2 全量回归：headless 跑 `score_show_probe`（17 checks：16 既有 + 1.2 新增 1 条）全 PASS，`end_to_end_score_probe` 无回归

## 4. 目测定稿与归档

- [x] 4.1 带渲染跑 probe 生成截图（01_token_flight.png、07_icon_gap_unify.png），目测确认：领主与普通来源的 token 图标内容等大、间隔一致贴合（GAP=-37 视觉压叠 0.25px）、数字完整清晰无压叠遮挡（截图像素级测量佐证）
- [x] 4.2 `openspec validate token-icon-gap-unify --strict` 通过；变更收尾归档
