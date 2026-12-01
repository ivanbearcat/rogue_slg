# telemetry-jsonl Delta

## ADDED Requirements

### Requirement: run_end 记录单次最高得分
系统 SHALL 在 `run_end` 事件的 payload 中记录本局单次最高得分（`max_once_score`），该值 SHALL 为本局所有单次得分中的最大值，且 MUST 在 run 结束清空引用前写入对应 JSON 行。

#### Scenario: 正常一局带有最高得分
- **WHEN** 一局结束（胜利或失败）产生 `run_end` 事件
- **THEN** 该 JSON 行包含 `max_once_score` 字段，值等于本局内曾达到的最大单次得分

#### Scenario: 无得分局
- **WHEN** 玩家整局未产生任何单次得分即结束
- **THEN** `max_once_score` 为 0 且该字段不缺失
