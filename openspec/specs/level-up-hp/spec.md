## REMOVED Requirements

### Requirement: 升级自动回血
**Reason**: 回血改为操作驱动的得分累计回血机制，升级不再提供被动回血
**Migration**: 升级的成长感改为通过得分能力提升间接让回血更容易（升级卡牌专注得分），以及每5级+1 max_hp上限成长保留

## MODIFIED Requirements

### Requirement: 升级HP效果
升级时不再增加当前HP值。每5级(level%5==0)仍增加max_hp上限1点。

#### Scenario: 普通升级(非5级)
- **WHEN** 经验达到升级要求，升级到非5的倍数等级(如2、3、4)
- **THEN** 等级+1，max_hp不变，当前HP不变

#### Scenario: 5级里程碑升级
- **WHEN** 升级到5的倍数等级(5、10、15...)
- **THEN** 等级+1，max_hp+1，当前HP不变（max_hp增加后如果HP<max_hp，玩家需要通过得分回血来利用新的上限）

#### Scenario: 移除升级延迟回血
- **WHEN** 攻击结算中触发了升级
- **THEN** 不再有_pending_level_up_hp_bonus延迟加血逻辑，升级仅影响等级和max_hp
