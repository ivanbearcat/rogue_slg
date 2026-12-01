# Overlord Icon Display

## Why

霸主 Buff（家族凑齐 4 个时自动激活）当前完全不可见：不创建任何 UI 图标，玩家只能靠 hover 同族 buff 的 tooltip 文字得知其存在；霸主效果触发时联动闪烁同族全部图标，视觉噪点大且无法分辨"是霸主在生效"。而且 8 个霸主的触发视觉反馈本就不统一（金元帝国从不闪、绝境免死救场仅有 print 无视觉）。图标素材与 `buff.json` 配置早已齐备，只差显式挂载。

## What Changes

- 霸主凑齐时（自动注册瞬间）：霸主图标浮现进 BUFF 栏（`buff_container`），素材取自 `buff.json` 已配置的 `buff_icon` 路径
- 霸主图标常驻家族色轮廓呼吸光（沿图标 sprite alpha 轮廓的细发光描边，shader TIME 驱动 alpha 呼吸 0.25↔0.80，家族色经 darken 系数加深至接近黑色以保证辨识度；原孤儿 `_start_pulse_border()` 脉冲边框实现据用户反馈改造为轮廓光 shader `_start_outline_glow()`）
- 凑齐入场演出：图标浮现时用 `buff_pop_effect` 闪一次庆祝，不做全局横幅/飘字提示
- 霸主触发闪烁目标替换：由"闪烁同族全部图标"改为"仅霸主图标自身闪烁"，包含 5 处霸主脚本循环与 `game_manager` 生机霸主的惯用逻辑；金元帝国因此获得首次触发闪光（原本不闪）
- 绝境霸主免死救场时：新增闪绝境霸主图标（原本仅 `print`）
- 图标创建位于各霸主 `set_buff()`：购买激活与读档重建（`rebuild_from_save` → `set_buff`）两条路径自动一致
- BUFF 栏排序保持按获得顺序流式追加，不重排家族分组
- 规范同步：`buff-overlord` 需求 5（"霸主 texture 为 null、闪同族"）与 `overlord-pulse-border` 需求 2/5（"霸主不得创建 UI""闪同族"）被替代；`overlord-pulse-border` 需求 1（"同族全部图标脉冲边框"）从未被实现，按实情收敛为霸主图标专属轮廓呼吸光

## Capabilities

### New Capabilities

（无）

### Modified Capabilities

- `buff-overlord`: 触发视觉反馈需求改为"产分霸主仅闪自身图标、不再联动闪同族"（金元帝国首次获得闪光、生机霸主过关触发改闪自身）；自动注册需求补充"set_buff 创建霸主图标"
- `overlord-pulse-border`: 常驻视觉改为家族色轮廓呼吸光、霸主图标常驻专属（原"同族全部图标脉冲"从未实现，一并修正）；霸主图标创建成为契约（原文"霸主不得创建 UI"废除）；新增图标显示、凑齐入场演出、绝境免死闪光需求；移除从未实现的"边框状态同步"与与 buff-overlord 重复的触发闪烁需求
- `data-driven-buff-pipeline`: `get_family_buffs` API 保留，但其"用于霸主闪同族图标"的场景改为"霸主触发闪光不再经由此 API"
- `buff-family-config`: 进化霸主效果需求中"set_buff 不创建 buff_texture"场景改为"创建自身霸主图标"

## Impact

- 代码：
  - `scripts/buff/*.gd`（8 个霸主脚本）：`set_buff` 挂图标 + 家族色轮廓呼吸光 + meta 盖章；5 处 `process_buff` 同族闪烁循环改为闪自身
  - `scripts/buff/buff.gd`：新增共享的霸主图标创建 helper（创建节点、纹理、tooltip、meta 盖章、轮廓呼吸光）
  - `scripts/game_manager.gd`：生机霸主过关触发改闪霸主自身图标；`_pre_hero_turn_begin` 免死救场闪绝境霸主图标
  - `scripts/rich_tooltip.gd`：原孤儿脉冲边框实现改造为家族色轮廓呼吸光 `_start_outline_glow()`/`_stop_outline_glow()`（shader 绘制在 sprite 画布透明区，不占布局，图标尺寸与普通一致）
  - `shaders/overlord_icon_glow.gdshader`（新增）：沿 sprite alpha 轮廓的细描边呼吸光 shader（16 方向半径采样判定轮廓带，TIME 驱动呼吸）
- 测试：`test/scripts/buff/integration_test_runner.gd` 6.3/6.4 的 "buff_texture 应为 null" 断言翻转；`test_swarm_buffs.gd` 相关用例同步（含 `get_family_buffs` 返回成员用例语义不变，但"闪同族计数"用例被"霸主闪自身"替代）
- 存档：无格式变更（霸主行已入快照，重建自动带图标）
- UI：仅 `buff_container` 新增节点，无场景结构变更
