extends CanvasLayer
## 主菜单「制作人员 / 关于」面板（platform-meta 制作人员与关于面板需求）：
## 正文单一真值源 = res://thanks_list.txt（bbcode），每次打开重读（改完下次打开即生效）；
## RichTextLabel 关闭自动翻译：署名与许可是数据型文本不参与翻译（对齐"专有名词数据
## 不参与翻译"先例），同时避免自动翻译破坏 bbcode 标签。
## 开合走 EventBus 'credits_ui' ['show'/'hide']（对齐 setting_ui / history_ui 先例：
## 面板自订阅，关闭按钮与 ESC 收敛统一出口）。

const CONTENT_PATH := "res://thanks_list.txt"
## 静默降级警告只发一次（对齐遥测"警告一次后降级"先例）
var _content_missing_warned := false

@onready var credits_text: RichTextLabel = %credits_text
@onready var end_button: TextureButton = %end_button


func _ready() -> void:
	EventBus.subscribe('credits_ui', _on_credits_ui_event)
	end_button.pressed.connect(_on_close_pressed)
	credits_text.meta_clicked.connect(_on_meta_clicked)


## ============================================================
## EventBus 事件处理
## ============================================================

## 开合统一入口（design D6）：show 先重读正文再显示；hide 收敛出口
func _on_credits_ui_event(ops: String) -> void:
	if ops == 'show':
		_reload_content()
		show()
	elif ops == 'hide':
		hide()


## 关闭按钮：与 ESC 收敛到统一 EventBus 出口
func _on_close_pressed() -> void:
	EventBus.event_emit('credits_ui', ['hide'])


func _unhandled_input(event: InputEvent) -> void:
	## 面板可见时 ESC 关闭并吞掉本次事件（不触发其他 ESC 行为；设置面板同契约）
	if visible and event.is_action_pressed("ui_cancel"):
		EventBus.event_emit('credits_ui', ['hide'])
		get_viewport().set_input_as_handled()


## ============================================================
## 正文装载与链接
## ============================================================

## 每次打开重读正文；缺失/读取失败静默降级：警告一次、正文留空，面板照常开合
func _reload_content() -> void:
	var file := FileAccess.open(CONTENT_PATH, FileAccess.READ)
	if file == null:
		credits_text.text = ""
		if not _content_missing_warned:
			_content_missing_warned = true
			push_warning("credits_ui: 正文读取失败 %s（%s）" % [
				CONTENT_PATH, error_string(FileAccess.get_open_error())])
		return
	credits_text.text = file.get_as_text()


## 正文 [url] 点击 → 系统浏览器；打开失败仅警告，不影响面板状态
func _on_meta_clicked(meta: Variant) -> void:
	var url := str(meta)
	var err := OS.shell_open(url)
	if err != OK:
		push_warning("credits_ui: 链接打开失败 %s（%s）" % [url, error_string(err)])
