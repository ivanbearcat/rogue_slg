# -*- coding: utf-8 -*-
"""reset-turn-restore task 4.2：重置移动 → 重置回合 文案改名与翻译同步。

覆盖（与 654140e 既有 i18n 流程同构）：
  1) config/config_table.xlsx「翻译」sheet：3 行（帮助 BBCode / 短标签 / 按键图例）
     key 改名 + 10 语列译文重写（写前自动备份）
  2) locale/mt/*.json 与 locale/mt/gap/*.json（8 语言）：3 个 key 原位改名换值
  3) locale/translations.csv：3 行 key 改名 + 10 列译文重写（csv 模块往返，
     与 export_loc.py 的 writer 方言一致，CRLF 行尾/内嵌 LF 保持）
"""
import csv
import json
import shutil
import sys
from datetime import datetime
from pathlib import Path

if hasattr(sys.stdout, "reconfigure"):
    sys.stdout.reconfigure(encoding="utf-8")
    sys.stderr.reconfigure(encoding="utf-8")

ROOT = Path(__file__).resolve().parents[1]
XLSX = ROOT / "config" / "config_table.xlsx"
CSV = ROOT / "locale" / "translations.csv"
MT_DIR = ROOT / "locale" / "mt"
LOCALES = ["zh_CN", "en", "ja", "ko", "zh_TW", "fr", "de", "es", "pt_BR", "it"]

OLD_TITLE = "重置移动"
NEW_TITLE = "重置回合"

## —— 短标签（按钮 tooltip / 帮助项标题 / 图例内标签）——
SHORT = {
    "zh_CN": "重置回合",
    "en": "Reset Turn",
    "ja": "ターンリセット",
    "ko": "턴 리셋",
    "zh_TW": "重置回合",
    "fr": "Réinit. tour",
    "de": "Runde zurücksetzen",
    "es": "Reiniciar turno",
    "pt_BR": "Redefinir turno",
    "it": "Reimposta turno",
}
## 各语言旧短标签（图例/帮助标题旧值内替换用）
OLD_SHORT = {
    "zh_CN": "重置移动",
    "en": "Reset Move",
    "ja": "移動リセット",
    "ko": "이동 리셋",
    "zh_TW": "重置移動",
    "fr": "Réinit. déplacement",
    "de": "Bewegung zurücksetzen",
    "es": "Reiniciar movimiento",
    "pt_BR": "Redefinir movimento",
    "it": "Reimposta movimento",
}

HR = "[hr color=#777777 height=1 width=100%]"

def help_entry(title, body, warn, shortcut):
    return ("[color=#FFD700][font_size=20]%s[/font_size][/color]\n%s\n%s\n"
            "[color=#FFB74D]%s[/color]\n[color=#FFD700]%s[/color]") % (title, HR, body, warn, shortcut)

## —— 帮助界面 BBCode 长文案（源文本即 KEY，改写为全量恢复语义）——
HELP_NEW = {
    "zh_CN": help_entry(
        "重置回合",
        "把战场恢复到回合开始时的全量状态：英雄与史莱姆的位置、能量与赋能、金币与金币技能、血瓶与生命、骰面与颜色、得分与毛收入等全部回滚。",
        "只有尚未攻击时才能重置；本回合无变化时按下无任何改变。",
        "快捷键：R"),
    "en": help_entry(
        "Reset Turn",
        "Restores the battlefield to its full state at the start of the turn: hero and Slime positions, Energy and empowerment, coins and coin skills, potions and HP, dice faces and colors, score and gross income are all rolled back.",
        "You can only reset before attacking; pressing with no changes this turn causes no change.",
        "Shortcut: R"),
    "ja": help_entry(
        "ターンリセット",
        "戦場をターン開始時の全状態に戻します：英雄とスライムの位置、エネルギーと付与、コインとコインスキル、ポーションとHP、サイコロの目と色、スコアと総収入などをすべてロールバックします。",
        "リセットできるのは未攻撃の時だけです。このターンに変化がない場合は押しても何も変わりません。",
        "ショートカット：R"),
    "ko": help_entry(
        "턴 리셋",
        "전장을 턴 시작 시의 전체 상태로 되돌립니다: 영웅과 슬라임 위치, 에너지와 부여, 코인과 코인 스킬, 물약과 HP, 주사위 눈과 색, 점수와 총수익이 모두 롤백됩니다.",
        "공격하기 전에만 리셋할 수 있으며, 이번 턴에 변화가 없으면 눌러도 아무 변화가 없습니다.",
        "단축키: R"),
    "zh_TW": help_entry(
        "重置回合",
        "把戰場恢復到回合開始時的全量狀態：英雄與史萊姆的位置、能量與賦能、金幣與金幣技能、血瓶與生命、骰面與顏色、得分與毛收入等全部回滾。",
        "只有尚未攻擊時才能重置；本回合無變化時按下無任何改變。",
        "快捷鍵：R"),
    "fr": help_entry(
        "Réinitialiser le tour",
        "Restaure le champ de bataille dans son état complet au début du tour : positions du héros et des slimes, énergie et énergisation, pièces et compétences à pièces, potions et PV, faces et couleurs des dés, score et recettes brutes — tout est annulé.",
        "On ne peut réinitialiser qu'avant d'avoir attaqué ; appuyer sans aucun changement ce tour ne modifie rien.",
        "Raccourci : R"),
    "de": help_entry(
        "Runde zurücksetzen",
        "Stellt das Schlachtfeld auf den vollständigen Zustand bei Rundenbeginn zurück: Positionen von Held und Slimes, Energie und Energisieren, Münzen und Münz-Skills, Tränke und LP, Würfel- und Farben sowie Augen, Punkte und Bruttoeinnahmen werden vollständig zurückgerollt.",
        "Nur vor dem Angriff zurücksetzbar; ohne Änderungen in dieser Runde bewirkt das Drücken nichts.",
        "Tastenkürzel: R"),
    "es": help_entry(
        "Reiniciar turno",
        "Restaura el campo de batalla a su estado completo al inicio del turno: posiciones del héroe y los slimes, energía y energización, monedas y habilidades de moneda, pociones y HP, caras y colores de los dados, puntuación e ingresos brutos: todo se revierte.",
        "Solo se puede reiniciar antes de atacar; si no hay cambios este turno, pulsarlo no altera nada.",
        "Atajo: R"),
    "pt_BR": help_entry(
        "Redefinir turno",
        "Restaura o campo de batalha ao estado completo do início do turno: posições do herói e dos slimes, energia e energização, moedas e habilidades de moeda, poções e HP, faces e cores dos dados, pontuação e receita bruta — tudo é revertido.",
        "Só é possível redefinir antes de atacar; sem mudanças no turno, pressionar não altera nada.",
        "Atalho: R"),
    "it": help_entry(
        "Reimposta turno",
        "Riporta il campo di battaglia allo stato completo dell'inizio del turno: posizioni di eroe e slime, energia ed energizzazione, monete e abilità-moneta, pozioni e HP, facce e colori dei dadi, punteggio e entrate lorde: tutto viene annullato.",
        "Si può reimpostare solo prima di aver attaccato; senza cambiamenti in questo turno, premerlo non altera nulla.",
        "Scorciatoia: R"),
}

## 旧帮助条目各语言正文首行（识别旧 key 用；zh_CN/zh_TW 共用中文 key）
OLD_HELP_KEY_MARK = "恢复英雄与场上史莱姆到移动前的位置"


def is_legend(k: str) -> bool:
    return "\t\t" + OLD_TITLE in k or any("\t\t" + v in k for v in OLD_SHORT.values())


def is_help(k: str) -> bool:
    return OLD_HELP_KEY_MARK in k


def is_short(k: str) -> bool:
    return k.strip() == OLD_TITLE or any(k.strip() == v for v in OLD_SHORT.values())


def legend_replace(s: str, loc: str) -> str:
    return s.replace("\t\t" + OLD_SHORT[loc], "\t\t" + SHORT[loc])


def main():
    ## ---------- 1) xlsx「翻译」sheet ----------
    ## 列序：A=keys（=zh_CN 源文本），B..K 依次为 zh_CN/en/ja/ko/zh_TW/fr/de/es/pt_BR/it
    from openpyxl import load_workbook
    wb0 = load_workbook(XLSX, read_only=True)
    ws0 = wb0["翻译"]
    targets = {}  # row idx -> kind（命中旧 key 或已改名的新 key 均算，支持幂等重写）
    for i, row in enumerate(ws0.iter_rows(min_row=2, values_only=True), start=2):
        k = str(row[0]) if row[0] is not None else ""
        kind = None
        if is_help(k) or "重置回合" in k and "快捷键：R" in k and "font_size" in k:
            kind = "help"
        elif is_legend(k) or ("\t\t重置回合" in k and "r.tres" in k):
            kind = "legend"
        elif is_short(k) or k.strip() == "重置回合":
            kind = "short"
        if kind:
            targets[i] = kind
    wb0.close()
    print("xlsx 命中行:", targets)
    assert set(targets.values()) == {"help", "legend", "short"}, "xlsx 三类行未全部命中"

    bak = XLSX.with_name(f"config_table.backup-{datetime.now():%Y%m%d-%H%M%S}.xlsx")
    shutil.copy2(XLSX, bak)
    print(f"已备份: {bak.name}")

    wb = load_workbook(XLSX)
    ws = wb["翻译"]
    for idx, kind in targets.items():
        if kind == "help":
            ws.cell(row=idx, column=1).value = HELP_NEW["zh_CN"]
        elif kind == "short":
            ws.cell(row=idx, column=1).value = SHORT["zh_CN"]
        ## 图例 key 为全块文本（含 \t\t），逐语言替换标签即可
        for col, loc in enumerate(LOCALES, start=2):
            if kind == "help":
                ws.cell(row=idx, column=col).value = HELP_NEW[loc]
            elif kind == "short":
                ws.cell(row=idx, column=col).value = SHORT[loc]
            else:
                ws.cell(row=idx, column=col).value = legend_replace(str(ws.cell(row=idx, column=col).value), loc)
    wb.save(XLSX)
    print("xlsx 写入完成")

    ## ---------- 2) mt json（8 语言 + gap 8 语言）----------
    ## 文件为"以中文 key 为键的 dict"，key = zh_CN 源文本，value = 该语言译文。
    ## 与原文件格式一致：indent=1 + LF 行尾（Path.write_text 在 Windows 会把 \n
    ## 转 \r\n，用二进制写保住 LF，避免全文件行尾 diff 噪声）
    for sub in ["", "gap"]:
        for loc in ["en", "ja", "ko", "fr", "it", "de", "es", "pt_BR"]:
            p = MT_DIR / sub / f"{loc}.json"
            data = json.loads(p.read_text(encoding="utf-8"))
            out = {}
            n = 0
            for k, v in data.items():
                if is_help(k) or ("重置回合" in k and "快捷键：R" in k and "font_size" in k):
                    out[HELP_NEW["zh_CN"]] = HELP_NEW[loc]
                    n += 1
                elif is_legend(k) or ("\t\t重置回合" in k and "r.tres" in k):
                    out[legend_replace(k, "zh_CN")] = legend_replace(v, loc)
                    n += 1
                elif is_short(k) or k.strip() == "重置回合":
                    out[SHORT["zh_CN"]] = SHORT[loc]
                    n += 1
                else:
                    out[k] = v
            assert n == 3, f"{p.name}: 仅改名 {n}/3 个 key"
            text = json.dumps(out, ensure_ascii=False, indent=1)
            with open(p, "wb") as f:
                f.write(text.encode("utf-8"))
            print(f"{p.name}: 3 key 改名完成")

    ## ---------- 3) translations.csv 往返 ----------
    with open(CSV, "r", encoding="utf-8", newline="") as f:
        rows = list(csv.reader(f))
    header = rows[0]
    assert header == ["keys"] + LOCALES, f"csv 表头不符: {header}"
    hits = 0
    for r in rows[1:]:
        if not r:
            continue
        k = r[0]
        if is_help(k) or ("重置回合" in k and "快捷键：R" in k and "font_size" in k):
            ## 列序：r[0]=keys（=zh_CN 源文本），r[1..10] 依次为 zh_CN..it
            r[:] = [HELP_NEW["zh_CN"]] + [HELP_NEW[loc] for loc in LOCALES]
            hits += 1
        elif is_legend(k) or ("\t\t重置回合" in k and "r.tres" in k):
            r[0] = legend_replace(r[0], "zh_CN")
            for i, loc in enumerate(LOCALES, start=1):
                r[i] = legend_replace(r[i], loc)
            hits += 1
        elif is_short(k) or k.strip() == "重置回合":
            r[:] = [SHORT["zh_CN"]] + [SHORT[loc] for loc in LOCALES]
            hits += 1
    assert hits == 3, f"csv 仅命中 {hits}/3 行"
    with open(CSV, "w", encoding="utf-8", newline="") as f:
        w = csv.writer(f)
        w.writerows(rows)
    print("csv 写入完成（3 行改名）")


if __name__ == "__main__":
    main()
