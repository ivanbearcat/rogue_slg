## REMOVED Requirements

### Requirement: Buff requires declaration
**Reason**: The dependency/requires system creates forced purchase paths that reduce player agency. Players already self-select into builds through the shop's rarity and pricing. All buffs now activate immediately upon purchase without prerequisites.
**Migration**: Remove `requires` field from all `buff.json` entries. Remove `requires` property from `Buff` base class. Remove `is_dormant` property and all dormant/awaken code from `BuffSystem`.

### Requirement: Dependency check on process
**Reason**: With requires removed, there is no dormant state to check. All buffs execute their `set_buff()` and `process_buff()` immediately upon registration.
**Migration**: Remove the `if buff.requires.size() > 0 and not is_requires_satisfied(buff)` check from all `set_*_buff()` methods in `buff_system.gd`.

### Requirement: Dynamic activation
**Reason**: With no dormant state, there is no need for dynamic activation. Buffs are active from the moment they are registered.
**Migration**: Remove `_try_awaken_dormant_buffs()` method and all calls to it from `do_*_buff()` methods.

### Requirement: Requires check API
**Reason**: The `is_requires_satisfied()` and `_is_buff_registered()` methods are no longer needed without the dependency system.
**Migration**: Remove `is_requires_satisfied()`, `_is_buff_registered()` methods from `buff_system.gd`.

### Requirement: Five cross-family dependency chains
**Reason**: The cross-family dependency chains were the primary use case for the requires system. With requires removed, these chains dissolve. Players can still achieve cross-family synergy through organic build choices.
**Migration**: No code migration needed - the dependency chains were defined by `requires` fields in `buff.json` which are being removed.
