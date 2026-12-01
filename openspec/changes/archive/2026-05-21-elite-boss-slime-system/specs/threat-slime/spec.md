## REMOVED Requirements

### Requirement: Threat slime spawn
**Reason**: Threat slime system replaced by elite slime system. Elite slimes provide a unified mechanism with dice-type gate kill conditions.
**Migration**: Use elite slime spawn at stages 3/6/9 instead of threat slime spawn at round 3.

### Requirement: Threat slime effects processing
**Reason**: Threat slime per-turn effects (corrosion/curse/plague/parasite/swell) removed. Elite slimes use debuff system instead.
**Migration**: Elite slimes apply debuff on spawn and remove debuff on kill. No per-turn effect processing needed.

### Requirement: Threat slime visual identification
**Reason**: Threat slime outline colors (purple/orange/pink/red/white) removed. Elite slimes use unified red outline.
**Migration**: Elite slimes use red outline Color(18.892, 0, 0).

### Requirement: Threat slime tooltip
**Reason**: Threat slime tooltip format replaced by elite slime tooltip format.
**Migration**: Elite slime tooltip shows debuff description + required dice-type gate.

### Requirement: Threat slime kill feedback
**Reason**: "威胁消除!" feedback replaced by "精英击杀!" feedback.
**Migration**: Elite slime kill shows "精英击杀!" floating text.

### Requirement: Curse slime countdown
**Reason**: Curse slime's 3-turn countdown mechanism removed. Elite slimes apply debuff immediately on spawn.
**Migration**: Elite slimes apply debuff immediately, no countdown needed.

### Requirement: Swell slime extra spawn
**Reason**: Swell slime's "extra slime per turn" mechanic removed with threat slime system.
**Migration**: No replacement needed. Elite slimes do not affect slime spawn count.

### Requirement: Threat slime arrays and tracking
**Reason**: threat_slime_array, threat_types, threat_type_colors, threat_type_descriptions removed from Current autoload.
**Migration**: Use elite_slime_array and boss_slime_array for tracking.
