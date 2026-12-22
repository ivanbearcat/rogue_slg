# -*- coding: utf-8 -*-
"""一次性（add-run-history-ui 5.2）：历史面板新增界面文案 KEY 补登翻译表。

- 3 个 key：暂无记录 / 胜 / 败（源文本即 KEY，历史面板动态行由
  scripts/ui/history_ui.gd 以 tr() 取值；「历史记录」「关闭」两 key 已存在不重复登记）
- locale/translations.csv 追加 3 行：key + zh_CN(同文) + 9 语言译文
  （UTF-8 无 BOM，行结束符与全文件 CRLF 口径一致）
- config_table.xlsx「翻译」sheet 追加对应行（keys/10 语列/备注），回读校验
- zh_TW 按 fill_loc.py 惯例由 OpenCC s2twp 从中文 key 预转换
- 写前备份；回读断言；已存在 key 则跳过（幂等）

用法：python -X utf8 tools/add_history_ui_i18n.py [--dry]
运行前请关闭 Excel/WPS。写盘后执行：Godot --headless --import 重建 .translation。
"""
import csv
import io
import shutil
import sys
from datetime import datetime
from pathlib import Path

from openpyxl import load_workbook

if hasattr(sys.stdout, "reconfigure"):
    sys.stdout.reconfigure(encoding="utf-8")

ROOT = Path(__file__).resolve().parents[1]
CSV_PATH = ROOT / "locale" / "translations.csv"
XLSX = ROOT / "config" / "config_table.xlsx"
DRY = "--dry" in sys.argv

NOTE = "run-history 历史面板文案（add-run-history-ui 5.2 补登）"

## key -> 9 语译文（源文本即 KEY，zh_CN 与 key 同文）
TRANSLATIONS = {
    "暂无记录": {
        "en": "No Records Yet",
        "ja": "まだ記録がありません",
        "ko": "기록이 없습니다",
        "fr": "Aucun enregistrement",
        "de": "Keine Einträge",
        "es": "Sin registros",
        "pt_BR": "Nenhum registro",
        "it": "Nessun record",
    },
    "胜": {
        "en": "Win",
        "ja": "勝ち",
        "ko": "승",
        "fr": "Victoire",
        "de": "Sieg",
        "es": "Victoria",
        "pt_BR": "Vitória",
        "it": "Vittoria",
    },
    "败": {
        "en": "Loss",
        "ja": "負け",
        "ko": "패",
        "fr": "Défaite",
        "de": "Niederlage",
        "es": "Derrota",
        "pt_BR": "Derrota",
        "it": "Sconfitta",
    },
}

HEADER = ["keys", "zh_CN", "en", "ja", "ko", "zh_TW", "fr", "de", "es", "pt_BR", "it"]


def main() -> None:
    import opencc
    conv = opencc.OpenCC("s2twp")

    ## 组装 3 行 10 语译文（zh_TW 由中文 key 预转换）
    rows = []
    for key, locs in TRANSLATIONS.items():
        assert "\r" not in key and "\n" not in key, f"{key}: key 含换行"
        trans = {"zh_CN": key, "zh_TW": conv.convert(key)}
        trans.update(locs)
        for loc, val in trans.items():
            assert "\r" not in val, f"{key}/{loc}: 译文含 CR"
        rows.append([key] + [trans[c] for c in HEADER[1:]])

    ## —— CSV 追加 ——
    raw = CSV_PATH.read_bytes()
    has_bom = raw.startswith(b"\xef\xbb\xbf")
    assert not has_bom, "translations.csv 应保持无 BOM 口径"
    text = raw.decode("utf-8-sig")
    existing = {r[0] for r in csv.reader(io.StringIO(text)) if r}
    new_rows = [row for row in rows if row[0] not in existing]
    if not new_rows:
        print("CSV 三个 key 均已存在，跳过 CSV 写入")
    elif not DRY:
        bak = CSV_PATH.with_name(f"translations.backup-{datetime.now():%Y%m%d-%H%M%S}.csv")
        shutil.copy2(CSV_PATH, bak)
        print(f"已备份: {bak.name}")
        buf = io.StringIO()
        w = csv.writer(buf, lineterminator="\r\n", quoting=csv.QUOTE_MINIMAL)
        for row in new_rows:
            w.writerow(row)
        row_text = buf.getvalue()
        if not text.endswith("\n"):
            text += "\r\n"
        CSV_PATH.write_bytes((text + row_text).encode("utf-8"))
        ## 回读（python 口径；Godot get_csv_line 口径由探针复验）
        got = {r[0]: r for r in csv.reader(io.StringIO(CSV_PATH.read_text(encoding="utf-8-sig"))) if r}
        for row in new_rows:
            assert got[row[0]][1] == row[0], "CSV 回读不一致（zh_CN 列应与 key 同文）"
        print(f"CSV 追加 {len(new_rows)} 行完成，回读一致: {[r[0] for r in new_rows]}")
    else:
        print(f"（试运行，CSV 未写盘，将追加 {[r[0] for r in new_rows]}）")

    ## —— Excel 追加 ——
    bak = XLSX.with_name(f"config_table.backup-{datetime.now():%Y%m%d-%H%M%S}.xlsx")
    if not DRY:
        shutil.copy2(XLSX, bak)
        print(f"已备份: {bak.name}")
    wb = load_workbook(XLSX)
    ws = wb["翻译"]
    header2 = [c.value for c in ws[1]]
    ci = {name: header2.index(name) + 1 for name in HEADER}
    assert "备注" in header2, "翻译 sheet 缺备注列"
    last = max((r for r in range(1, ws.max_row + 1) if ws.cell(r, ci["keys"]).value not in (None, "")), default=1)
    todo = [row for row in rows if row[0] not in
            {str(ws.cell(r, ci["keys"]).value) for r in range(2, last + 1)}]
    if not todo:
        print("Excel 三个 key 均已存在，跳过 Excel 写入")
    elif not DRY:
        row_no = last
        for row in todo:
            row_no += 1
            ws.cell(row_no, ci["keys"], row[0])
            for name in HEADER[1:]:
                ws.cell(row_no, ci[name], row[HEADER.index(name)])
            ws.cell(row_no, header2.index("备注") + 1, NOTE)
        try:
            wb.save(XLSX)
        except PermissionError:
            print("保存失败：config_table.xlsx 正被 Excel/WPS 占用，请关闭后重跑")
            sys.exit(1)
        ## 回读校验：按写入行号取行（与 add_gap_keys.py 同口径）
        wb2 = load_workbook(XLSX, read_only=True)
        ws2 = wb2["翻译"]
        got = {}
        for r in ws2.iter_rows(min_row=last + 1, max_row=row_no, values_only=True):
            got[str(r[0])] = r
        for row in todo:
            assert row[0] in got, f"Excel 回读未找到 key: {row[0]}"
            for name in HEADER[1:]:
                assert str(got[row[0]][ci[name] - 1] or "") == row[HEADER.index(name)], \
                    f"Excel 回读不一致: {row[0]}/{name}"
        print(f"Excel 追加 {len(todo)} 行完成（第 {last + 1}-{row_no} 行），回读 10 列一致")
    else:
        print(f"（试运行，Excel 未写盘，目标行 = {last + 1} 起，{len(todo)} 行）")


if __name__ == "__main__":
    main()
