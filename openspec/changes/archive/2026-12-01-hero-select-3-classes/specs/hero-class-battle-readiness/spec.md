# hero-class-battle-readiness 三职业战局就绪底线

## Purpose

定义"选人界面展示的每个职业，确认后都能进入战局且不因资源缺失崩溃"的最低就绪底线：职业图标资源可加载、每个可选职业的技能 UI 场景与技能状态脚本存在（占位即可）、占位技能为无范围无攻击的空状态，且不破坏士兵的既有技能行为。

## ADDED Requirements

### Requirement: 职业图标资源齐备

`game_manager.hero_property` 中每个可选职业（soldier、archer、mage）SHALL 均含有 `class_icon` 键并指向可加载的纹理资源；确认任一职业进入战局后，战局底部 UI 职业图标 SHALL 加载该键对应纹理，不产生取键错误或资源加载错误。archer/mage 的占位图标复用 `images/character/` 下对应角色图，正式图标后续替换不改变本契约。

#### Scenario: 确认法师进入战局

- **WHEN** 玩家选中法师并确认进入战局
- **THEN** `game_manager` 初始化英雄时从 `hero_property["mage"]["class_icon"]` 加载纹理并显示于底部职业图标位，无报错

#### Scenario: 确认弓箭手进入战局

- **WHEN** 玩家选中弓箭手并确认进入战局
- **THEN** 同上路径对 `hero_property["archer"]["class_icon"]` 成立，无报错

### Requirement: 每个可选职业的技能 UI 场景存在

每个可选职业 SHALL 存在 `<hero_name>_skills` 技能 UI 场景（soldier 为既有 soldier_skills，archer/mage 为占位场景）；确认该职业进入战局时，该场景 SHALL 能被实例化并挂载到战局技能容器，英雄侧三个技能槽 UI 正常创建，不因场景缺失而崩溃。

#### Scenario: 弓箭手技能槽挂载

- **WHEN** 玩家选中弓箭手并确认进入战局
- **THEN** 技能容器下挂载 `archer_skills` 场景实例，三个技能槽 UI 节点存在

#### Scenario: 法师技能槽挂载

- **WHEN** 玩家选中法师并确认进入战局
- **THEN** 技能容器下挂载 `mage_skills` 场景实例，三个技能槽 UI 节点存在

### Requirement: 每个可选职业的技能状态脚本存在且为安全占位

每个可选职业 SHALL 存在 `<hero_name>_skill_<1..3>.gd` 技能状态脚本（soldier 为既有实现，archer/mage 为占位实现）。占位状态脚本进入时 SHALL NOT 发射技能范围/技能攻击信号（不得触发按职业名派发的技能系统方法调用），其输入处理 SHALL NOT 产生攻击结算；从占位状态返回常规状态（右键取消、回合流转）SHALL 正常工作。点击占位职业的技能图标 SHALL 进入对应占位状态且不显示技能范围格子。

#### Scenario: 点击弓箭手占位技能图标

- **WHEN** 弓箭手玩家点击技能 1 图标进入 skill_1 占位状态
- **THEN** 状态机切换到占位技能状态，场上不出现技能范围格子，不产生攻击结算

#### Scenario: 右键取消占位技能

- **WHEN** 处于任一占位技能状态时按下右键
- **THEN** 通过共用技能 UI 逻辑返回常规状态（move/idle），技能槽视觉复位

### Requirement: 士兵既有行为不变

三职业就绪改造 SHALL NOT 改变 soldier 路径的既有行为：soldier_skills 场景、soldier 技能状态脚本、技能范围/攻击表现与相关规格（如 `hero-skill-empower-ui`）的行为均保持不变。

#### Scenario: 确认士兵的技能行为回归

- **WHEN** 玩家选中士兵并确认进入战局，使用技能 1
- **THEN** 技能范围显示、攻击结算等行为与本次改动前一致
