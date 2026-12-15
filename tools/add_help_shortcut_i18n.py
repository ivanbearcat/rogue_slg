# -*- coding: utf-8 -*-
"""一次性（test-suite-hygiene B2）：登记 main.tscn 帮助快捷键列表 KEY 到翻译表。

- key 精确取自 scenes/main.tscn 的 help_ui/Panel/shorcut_key/Label text
  （与 test/check_help_shortcut_alignment.gd 同款运行时解析口径，不硬编码）
- locale/translations.csv 追加一行：key + zh_CN(同文) + 9 语言译文（UTF-8 无 BOM，
  行结束符与全文件 CRLF 口径一致；字段内换行保持 LF——CSV 导入器对引号字段内
  \r 会剥离归一，这是场景文本此前查表永不命中的根因，场景侧已同步归一为 LF）
- config_table.xlsx「翻译」sheet 追加一行（keys/zh_CN/9 语列/备注），回读校验
- 译文来源：tools/build_gap_mt.py 中该 blob 的 8 语既有译文（行首 TAB 按当前
  场景结构适配移除，经 locale/mt/gap/help_shortcut_key.json 落盘核对）；
  zh_TW 按 fill_loc.py 惯例由 OpenCC s2twp 从中文 key 预转换
- 写前逐条校验（与 merge_gap_mt/check_mt 同口径）：换行数、BBCode 标签数、
  逐行 img 资源路径一致；写前备份；回读断言

用法：py -3.14 -X utf8 tools/add_help_shortcut_i18n.py [--dry]
运行前请关闭 Excel/WPS。
"""
import csv
import io
import json
import re
import shutil
import sys
from datetime import datetime
from pathlib import Path

from openpyxl import load_workbook

if hasattr(sys.stdout, "reconfigure"):
    sys.stdout.reconfigure(encoding="utf-8")

ROOT = Path(__file__).resolve().parents[1]
TSCN = ROOT / "scenes" / "main.tscn"
CSV_PATH = ROOT / "locale" / "translations.csv"
XLSX = ROOT / "config" / "config_table.xlsx"
MT_BLOB = ROOT / "tools" / "help_shortcut_key_blob.json"
DRY = "--dry" in sys.argv

TAG = re.compile(r"\[/?[a-z_]+[^\]]*")
NOTE = "主场景帮助页快捷键列表（test-suite-hygiene B2 补登）"


## key 解析：与 check_help_shortcut_alignment.gd 完全同口径
def read_scene_text() -> str:
    src = TSCN.read_text(encoding="utf-8", newline="")
    marker = '[node name="Label" type="RichTextLabel" parent="help_ui/Panel/shorcut_key"'
    node_idx = src.find(marker)
    assert node_idx >= 0, "scene marker not found"
    t_idx = src.find('text = "', node_idx)
    start = t_idx + len('text = "')
    i = start
    while i < len(src):
        c = src[i]
        if c == "\\":
            i += 2
            continue
        if c == '"':
            break
        i += 1
    raw = src[start:i]
    return raw.replace("\\n", "\n").replace("\\t", "\t").replace('\\"', '"').replace("\\\\", "\\")


def validate(key: str, loc: str, val: str) -> None:
    assert "\r" not in val, f"{loc}: 译文含 CR"
    assert key.count("\n") == val.count("\n"), f"{loc}: 换行数不一致"
    kt, vt = TAG.findall(key), TAG.findall(val)
    assert len(kt) == len(vt), f"{loc}: BBCode 标签数不一致 {len(kt)} vs {len(vt)}"
    kl, vl = key.split("\n"), val.split("\n")
    for i, (a, b) in enumerate(zip(kl, vl)):
        assert not b.startswith("\t"), f"{loc} 行{i + 1} 行首 TAB"
        ## img 资源路径逐行一致（译文只改说明文字，不改图标引用）
        ka = re.findall(r"\[img=\d+\](res://[^]]+)\[/img\]", a)
        kb = re.findall(r"\[img=\d+\](res://[^]]+)\[/img\]", b)
        assert ka == kb, f"{loc} 行{i + 1} img 路径不一致"


def main() -> None:
    key = read_scene_text()
    print(f"key: {len(key)} 字符 / {key.count(chr(10)) + 1} 行（含 CR: {chr(13) in key}）")
    assert "\r" not in key, "key 含 CR——场景侧 EOL 归一未生效，请先跑 _normalize_help_text_eol.py"

    blob = json.loads(MT_BLOB.read_text(encoding="utf-8")) if MT_BLOB.exists() else None
    assert blob is not None, f"缺 {MT_BLOB.name}——译文 blob 已随 tools/ 落盘（见 _extract_blob.py 历史）"
    import opencc
    conv = opencc.OpenCC("s2twp")
    trans = {"zh_CN": key, "zh_TW": conv.convert(key)}
    for loc in ["en", "ja", "ko", "fr", "de", "es", "pt_BR", "it"]:
        trans[loc] = blob[loc]
        validate(key, loc, trans[loc])
    validate(key, "zh_TW", trans["zh_TW"])
    print("9 语译文校验通过（换行/标签/逐行 img 路径/无行首 TAB）")

    ## —— CSV 追加 ——
    header = ["keys", "zh_CN", "en", "ja", "ko", "zh_TW", "fr", "de", "es", "pt_BR", "it"]
    raw = CSV_PATH.read_bytes()
    has_bom = raw.startswith(b"\xef\xbb\xbf")
    text = raw.decode("utf-8-sig")
    if key in {r[0] for r in csv.reader(io.StringIO(text)) if r}:
        print("CSV 已存在该 key，跳过 CSV 写入")
    else:
        bak = CSV_PATH.with_name(f"translations.backup-{datetime.now():%Y%m%d-%H%M%S}.csv")
        if not DRY:
            shutil.copy2(CSV_PATH, bak)
            print(f"已备份: {bak.name}")
        buf = io.StringIO()
        w = csv.writer(buf, lineterminator="\r\n", quoting=csv.QUOTE_MINIMAL)
        ## 只写数据行（表头早已在第 1 行，不重复）
        w.writerow([key] + [trans[c] for c in header[1:]])
        row_text = buf.getvalue()
        if DRY:
            print("（试运行，CSV 未写盘）")
        else:
            if not text.endswith("\n"):
                text += "\r\n"
            CSV_PATH.write_bytes(
                (b"\xef\xbb\xbf" if has_bom else b"")
                + (text + row_text).encode("utf-8")
            )
            ## 回读（python 口径；Godot get_csv_line 口径由 check 脚本复验）
            got = [r for r in csv.reader(io.StringIO(CSV_PATH.read_text(encoding="utf-8-sig"))) if r and r[0] == key]
            assert got and got[0][1] == key, "CSV 回读不一致"
            print("CSV 追加完成，回读一致")

    ## —— Excel 追加 ——
    bak = XLSX.with_name(f"config_table.backup-{datetime.now():%Y%m%d-%H%M%S}.xlsx")
    if not DRY:
        shutil.copy2(XLSX, bak)
        print(f"已备份: {bak.name}")
    wb = load_workbook(XLSX)
    ws = wb["翻译"]
    header2 = [c.value for c in ws[1]]
    ci = {name: header2.index(name) + 1 for name in header}
    last = max((r for r in range(1, ws.max_row + 1) if ws.cell(r, ci["keys"]).value not in (None, "")), default=1)
    ## 已存在该 key 的行（近似旧 blob 行不算）：更新该行的 10 个语列，
    ## 并删除后续同 key 的重复行（此前失败运行可能已追加过）
    existing_rows = [r for r in range(2, last + 1) if ws.cell(r, ci["keys"]).value == key]
    if existing_rows and not DRY:
        keep = existing_rows[0]
        for name in header[1:]:
            ws.cell(keep, ci[name], trans[name])
        if "备注" in header2:
            ws.cell(keep, header2.index("备注") + 1, NOTE)
        ## 删除重复行（从后往前删避免行号漂移）
        for r in reversed(existing_rows[1:]):
            ws.delete_rows(r, 1)
        print(f"Excel 已存在该 key：更新第 {keep} 行 10 语列" + (f"，删除重复行 {existing_rows[1:]}" if len(existing_rows) > 1 else ""))
        try:
            wb.save(XLSX)
        except PermissionError:
            print("保存失败：config_table.xlsx 正被 Excel/WPS 占用，请关闭后重跑")
            sys.exit(1)
        ## 回读校验：直接按更新行号取行（近似旧 blob 行不算）
        wb2 = load_workbook(XLSX, read_only=True)
        ws2 = wb2["翻译"]
        for r in ws2.iter_rows(min_row=keep, max_row=keep, values_only=True):
            got = r
            break
        assert str(got[ci["keys"] - 1] or "") == key, "Excel 回读未找到 key"
        for name in header[1:]:
            assert str(got[ci[name] - 1] or "") == trans[name], f"Excel 回读不一致: {name}"
        print(f"Excel 更新完成（第 {keep} 行），回读 10 列一致")
        sys.exit(0)
    if not DRY:
        row = last + 1
        ws.cell(row, ci["keys"], key)
        for name in header[1:]:
            ws.cell(row, ci[name], trans[name])
        if "备注" in header2:
            ws.cell(row, header2.index("备注") + 1, NOTE)
        try:
            wb.save(XLSX)
        except PermissionError:
            print("保存失败：config_table.xlsx 正被 Excel/WPS 占用，请关闭后重跑")
            sys.exit(1)
        ## 回读校验（与 add_gap_keys.py 同口径）：直接按写入行号取行，
        ## 避免命中历史上残留的旧 blob 行（key 近似但为旧布局译文）
        wb2 = load_workbook(XLSX, read_only=True)
        ws2 = wb2["翻译"]
        for r in ws2.iter_rows(min_row=row, max_row=row, values_only=True):
            got = r
            break
        assert str(got[ci["keys"] - 1] or "") == key, "Excel 回读未找到 key"
        for name in header[1:]:
            assert str(got[ci[name] - 1] or "") == trans[name], f"Excel 回读不一致: {name}"
        print(f"Excel 追加完成（第 {row} 行），回读 10 列一致")
    else:
        print(f"（试运行，Excel 未写盘，目标行 = {last + 1}）")


if __name__ == "__main__":
    main()
