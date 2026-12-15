# -*- coding: utf-8 -*-
"""一次性：从 build_gap_mt.py 提取 8 语 blob 旧译文 → 去行首 TAB 适配当前场景结构 → 落盘 JSON"""
import json
import re
import sys
from pathlib import Path

if hasattr(sys.stdout, "reconfigure"):
    sys.stdout.reconfigure(encoding="utf-8")

ROOT = Path(__file__).resolve().parents[1]
src = (ROOT / "tools" / "build_gap_mt.py").read_text(encoding="utf-8")

pat = re.compile(r'"(\[img=30\]res://images/ui_icon/esc\.tres\[/img\][^"]*)"')
matches = pat.findall(src)
LOCS = ["en", "ja", "ko", "fr", "de", "es", "pt_BR", "it"]
assert len(matches) == 8, f"expect 8 blobs, got {len(matches)}"

out = {}
for loc, m in zip(LOCS, matches):
    real = m.replace("\\n", "\n").replace("\\t", "\t")
    ## 适配当前场景结构：行首 TAB 移除（当前 text 各行无行首 TAB）
    adapted = real.replace("\n\t[img=30]", "\n[img=30]")
    lines = adapted.split("\n")
    assert len(lines) == 11, f"{loc}: lines={len(lines)}"
    for i, ln in enumerate(lines):
        assert not ln.startswith("\t"), f"{loc} line {i+1} leading TAB"
        assert ln.count("\t") == 2, f"{loc} line {i+1} tabs={ln.count(chr(9))}"
        assert ln.startswith("[img=30]") and ln.endswith("[/img]") is False
    out[loc] = adapted
    print(f"{loc}: {len(adapted)} chars OK")

dst = ROOT / "locale" / "mt" / "gap"
dst.mkdir(parents=True, exist_ok=True)
(dst / "help_shortcut_key.json").write_text(json.dumps(out, ensure_ascii=False, indent=1), encoding="utf-8")
print(f"written: locale/mt/gap/help_shortcut_key.json")
