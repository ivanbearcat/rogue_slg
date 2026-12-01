# tasks — fix-stale-debuff-restart

## 1. run 级清理语义拆分（主修复）

- [x] 1.1 改造 `scripts/autoload/buff_system.gd` 的 `clear_run_buffs()`：移除对实例 `clear_buff()` 的调用，改为仅遍历清空各 pipeline 数组并清空 `_initialized_buff_ids`、家族累积字典；在函数处补充注释说明"run 边界为静默丢弃、不执行恢复逻辑、不触碰已释放节点"的语义边界。验证：阅读新实现确认无 `clear_buff` 调用残留

## 2. 基类统一释放辅助（纵深防御）

- [x] 2.1 在 `scripts/buff/buff.gd` 新增释放辅助方法（内聚 `is_instance_valid(debuff_texture)` 守卫，无效时静默跳过，有效时 `debuff_texture.queue_free()`）。验证：阅读确认守卫逻辑完整、默认 clear_buff 仍为空
- [x] 2.2 将 16 个 debuff 脚本（scripts/debuff/ 下 armor_break、attack_weaken、dice_decay、drop_ban、drop_penalty、fragile、leg_shackles、point_seal、power_backlash、power_slime_blind、score_drain、score_pressure、slime_chaos、slime_migration、swarm_drain、type_seal）`clear_buff()` 中的 `debuff_texture.queue_free()` 替换为调用基类辅助方法，其余清理逻辑保持原样。验证：`grep -r "debuff_texture.queue_free" scripts/debuff/` 零残留，且 16 个文件替换模式一致

## 3. 仓库清理

- [x] 3.1 删除编辑遗留临时文件 `scripts/game_manager.gd~RFebb08ad9.TMP`。验证：文件已不存在，git status 无该文件相关残留

## 4. 收口验证

- [x] 4.1 手动复现主场景：开局刷到带 debuff（如 fragile 或任一随机 debuff）→ 让英雄死亡 → 结算画面点"再玩一次"→ 选人 → 进入新战局。验证：全程无 "previously freed instance" 脚本报错，新局防御为 2（boot 默认）而非旧局快照值，网格/英雄/回合正常初始化
- [x] 4.2 回归过关路径：带 debuff 过关 → `clear_stage_buff` 触发 → debuff 贴图正常消失、相关 Current 状态恢复生效前值；技能移除精英 debuff 路径同样无报错。验证：过关后 debuff 图标行清空且行为与修复前一致
