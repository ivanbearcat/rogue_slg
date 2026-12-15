# -*- coding: utf-8 -*-
"""一次性：main.tscn 帮助快捷键 Label text 内的真实 CRLF → LF（仅限该 text 属性 span 内）。

背景：该 text 值内嵌真实 CRLF（0d 0a），而 Godot CSV 翻译导入器会把引号字段内的
\r 剥离/归一为 LF —— 运行时 auto-translate/tr 以场景字符串（CRLF）查表永远不命中，
这正是 B2 体检"9 语言 translate 全回退"的根因之一。行分隔归一为 LF 后，场景文本、
CSV key、.translation key 三者口径一致（显示不变：RichTextLabel 对 \r 无渲染意义）。
仅处理该 text 属性 span 内的 0d 0a，不触碰文件其余部分的行结束符。写前备份。
"""
import shutil
import sys
from datetime import datetime
from pathlib import Path

if hasattr(sys.stdout, "reconfigure"):
    sys.stdout.reconfigure(encoding="utf-8")

ROOT = Path(__file__).resolve().parents[1]
TSCN = ROOT / "scenes" / "main.tscn"
MARKER = b'[node name="Label" type="RichTextLabel" parent="help_ui/Panel/shorcut_key"'

data = TSCN.read_bytes()
idx = data.find(MARKER)
assert idx >= 0, "marker not found"
t_idx = data.find(b'text = "', idx)
assert t_idx >= 0
start = t_idx + len(b'text = "')
end = data.find(b'"', start)
assert end > start, "closing quote not found"
span = data[start:end]
crlf_count = span.count(b"\r\n")
print(f"text span: {end - start} bytes, CRLF inside: {crlf_count}")
if crlf_count == 0:
    print("已是 LF，无需处理")
    sys.exit(0)

bak = TSCN.with_name(f"main.backup-{datetime.now():%Y%m%d-%H%M%S}.tscn")
shutil.copy2(TSCN, bak)
print(f"已备份: {bak.name}")

new_span = span.replace(b"\r\n", b"\n")
assert new_span.count(b"\r") == 0
out = data[:start] + new_span + data[end:]
assert out.count(b"\r\n") == data.count(b"\r\n") - crlf_count
TSCN.write_bytes(out)
print(f"已写回：text 内 CRLF {crlf_count} 处 → LF")
