extends HeroState

## 弓箭手技能 3 占位状态：无范围、无攻击的空状态。
## 全部方法保持 HeroState 基类空实现：不设 Current.skill_num、不发射
## show_skill_range / show_skill_attack / skill_attack 信号（不触发 skill_system
## 按职业名派发的方法调用）、不处理输入；右键取消/回合复位由共用技能 UI 承担。
