## REMOVED Requirements

### Requirement: 颜色锁定BUFF机制
**Reason**: 颜色锁定（green_lock, red_lock, blue_lock, yellow_lock）是纯被动保证效果，无取舍决策，玩法无聊。替换为有取舍的新共鸣系BUFF。
**Migration**: 购买了颜色锁定的玩家将不再获得"保证出生某色"的效果，改为使用色彩预言、色彩献祭等有取舍的新BUFF。

### Requirement: 点数锁定BUFF机制
**Reason**: 点数锁定（one_lock~six_lock）是纯被动保证效果，无取舍决策，玩法无聊。替换为有取舍的新共鸣系BUFF。
**Migration**: 购买了点数锁定的玩家将不再获得"保证出生某点数"的效果，改为使用共鸣回声、色彩狂热等有取舍的新BUFF。

### Requirement: 出生锁定函数 _apply_spawn_lock
**Reason**: 随锁定BUFF一并删除，新增的4个BUFF不需要出生阶段干预机制。
**Migration**: 无。_apply_spawn_lock 和 _pending_point_locks 从 game_manager.gd 中完全移除。

### Requirement: 点数锁定函数 _apply_point_lock
**Reason**: 随锁定BUFF一并删除，新增的4个BUFF不需要骰子帧修改机制。
**Migration**: 无。_apply_point_lock 从 game_manager.gd 中完全移除。