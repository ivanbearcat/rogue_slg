extends Buff

## 无副作用 mock buff（仅用于管线注册/移除的实例语义断言）：
## set_buff 不挂图标（游离 gm 无容器），clear_buff 只置标记供断言。

var cleared := false

func set_buff():
	pass

func clear_buff():
	cleared = true
