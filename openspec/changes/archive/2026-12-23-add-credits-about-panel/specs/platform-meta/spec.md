# Spec Delta: platform-meta

## ADDED Requirements

### Requirement: 制作人员与关于面板
主菜单「制作人员 / 关于」入口 SHALL 打开全屏遮罩面板，以富文本正文展示制作人员、素材鸣谢、字体与关于信息；正文 SHALL 在面板打开时从 `thanks_list.txt` 读取并按 bbcode 渲染，正文中的链接被点击时 SHALL 跳转系统浏览器且面板保持打开。关闭动作（面板关闭按钮、ESC）SHALL 经由同一 EventBus 事件出口（hide）触发；面板可见时 ESC SHALL 隐藏面板且本次 ESC 不再触发其他 ESC 行为。面板标题与关闭按钮文案 SHALL 按已配置语言显示；正文为署名与许可数据型文本 SHALL NOT 参与翻译（不随语言热切换重建）。`thanks_list.txt` 缺失或读取失败 SHALL 静默降级（警告一次，正文留空，面板照常可开可关，不阻塞主菜单）。

#### Scenario: 打开面板
- **WHEN** 主菜单点击「制作人员 / 关于」按钮
- **THEN** 全屏遮罩面板显示，正文以 `thanks_list.txt` 内容按 bbcode 渲染（含制作人员、素材鸣谢、字体、关于内容）

#### Scenario: 链接跳转
- **WHEN** 点击正文中的素材链接
- **THEN** 系统浏览器打开对应 URL，面板保持打开

#### Scenario: ESC 关闭
- **WHEN** 面板可见时按下 ESC
- **THEN** 面板隐藏，且本次 ESC 不再触发其他 ESC 行为

#### Scenario: 关闭按钮收敛
- **WHEN** 点击面板内关闭按钮
- **THEN** 与 ESC 走同一事件出口隐藏面板

#### Scenario: 语言热切换下的本地化范围
- **WHEN** 面板可见时切换语言
- **THEN** 面板标题与关闭按钮立即以新语言显示，正文保持原样不重建、不翻译

#### Scenario: 正文文件缺失降级
- **WHEN** `thanks_list.txt` 缺失或读取失败
- **THEN** 警告一次、正文留空，面板照常打开与关闭，主菜单不受阻塞
