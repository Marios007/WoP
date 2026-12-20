"""Builds the German -> Chinese translation sheet from the string resources.

Writes translation/Uebersetzung_DE_ZH.csv (all keys, file order) and
translation/Uebersetzung_DE_ZH.png (grouped by screen, rendered with headless Edge).

Usage: python translation/make_translation_table.py
"""
import csv
import html
import os
import subprocess
import tempfile
import time
import xml.etree.ElementTree as ET

from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT_DIR = os.path.join(ROOT, "translation")
VERSION = "3.1"
EDGE = r"C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe"

# keys that need no translation
SKIP = {"dateSeparator"}

SECTIONS = [
    ("App-Name", ["AppName", "AppNameAbout"]),
    ("Glance (Kurzansicht in der Widget-Liste)", [
        "glance_title", "glance_left", "glance_left1", "glance_today", "glance_over", "glance_over1",
        "glance_invalid", "glance_baby", "glance_babyDays", "glance_babyDay1", "glance_babyAge",
        "glance_babyYears", "glance_babyYear1", "glance_babyMonths"]),
    ("Menü auf der Uhr", [
        "menu_name", "set_birthday", "set_lmp", "wop_Settings", "trimester2_settings",
        "trimester3_settings", "info", "about_by", "weekLabel"]),
    ("Hauptseite (Schwangerschaft)", [
        "weekFormat", "text_top", "demoHint", "text_countdown1", "text_countdown2", "text_countdown3",
        "text_wrong_date1", "text_wrong_date2", "text_wrong_date3", "trimester1", "trimester2",
        "trimester3", "text_due_today", "text_overdue_days", "text_overdue_day"]),
    ("Datum und Datumsauswahl", [
        "datePickerTitle", "lmpPickerTitle", "dateFormat"] + ["month%02d" % m for m in range(1, 13)] + [
        "SettingsDayTitle", "SettingsMonthTitle", "SettingsYearTitle"]),
    ("Einstellungen in der Connect IQ App (Handy) und Erklärtexte", [
        "group1Title", "group1Description", "group3Title", "group3Description", "group2Title",
        "group2Description", "SettingsAreaTitle", "SettingsArea0", "SettingsArea1", "SettingsArea0Text",
        "SettingsArea1Text", "SettingsTri2", "SettingsTri3", "groupBabyTitle", "groupBabyDescription",
        "SettingsBornTitle"]),
    ("Seite 2/3: Größe, Gewicht, Vergleich mit Obst/Gemüse",
        ["text_top_page2", "firstLine"] + ["size%d" % i for i in range(44)]),
    ("Einrichtung beim ersten Start", [
        "setupTitle", "setupWelcome", "setupWelcomeText", "setupHint", "setupDueSub", "setupLmpSub",
        "setupLater", "setupLaterSub", "setupDoneTitle", "setupRestart"]),
    ("Baby-Modus (nach der Geburt)", [
        "menu_born", "birthDate", "backToPregnancy", "newPregnancy", "newPregnancyYes",
        "newPregnancyYesSub", "newPregnancyCancel", "bornQuestion", "bornYes", "bornYesSub", "bornNotYet",
        "bornNotYetSub", "bornMenuHint", "babyTop", "babyDaysOld", "babyDayOld", "babyToday", "unitDay",
        "unitDays", "unitWeek", "unitWeeks", "unitMonth", "unitMonths", "unitYear", "unitYears", "bornOn",
        "bornAfterDue", "bornAfterDue1", "bornBeforeDue", "bornBeforeDue1", "bornOnDue"]),
    ("Name des Babys", [
        "babyName", "nameNotSet", "nameTitle", "nameEnter", "nameEnterSub", "nameLater", "nameLaterSub",
        "nameInApp", "babyTopName", "bornOnName", "welcomeName"]),
]

CSS = """
body { margin: 0; padding: 20px; width: 1460px; background: #fff; color: #000;
       font-family: 'Segoe UI', 'Microsoft YaHei', sans-serif; }
h1 { font-size: 31px; margin: 10px 0 8px 0; }
.note { color: #666; font-size: 17px; line-height: 25px; margin-bottom: 33px; }
table { width: 100%; border-collapse: collapse; margin-bottom: 8px; table-layout: fixed; }
th.sec { background: #ffe2c8; text-align: left; font-size: 23px; padding: 4px 10px; }
tr.head th { background: #ebebeb; text-align: left; font-size: 23px; padding: 3px 8px 0 8px; }
td { border-bottom: 1px solid #d2d2d2; vertical-align: top; font-size: 23px; padding: 6px 8px 5px 8px; }
td.nr { padding-top: 12px; border-right: 1px solid #d2d2d2; }
td.de { border-right: 1px solid #d2d2d2; }
td.zh { padding-top: 29px; }
.id { color: #a1a1a1; font-size: 17px; line-height: 23px; display: block; }
.txt { white-space: pre-wrap; line-height: 31px; }
"""


def load(lang_dir):
    root = ET.parse(os.path.join(ROOT, lang_dir, "strings.xml")).getroot()
    return {s.get("id"): (s.text or "") for s in root.iter("string")}


def main():
    deu_root = ET.parse(os.path.join(ROOT, "resources-deu", "strings.xml")).getroot()
    order = [s.get("id") for s in deu_root.iter("string") if s.get("id") not in SKIP]
    de, zh = load("resources-deu"), load("resources-zhs")

    listed = [k for _, keys in SECTIONS for k in keys]
    missing = [k for k in order if k not in listed]
    unknown = [k for k in listed if k not in de]
    if missing or unknown:
        raise SystemExit("keys not assigned to a section: %s / unknown keys: %s" % (missing, unknown))

    with open(os.path.join(OUT_DIR, "Uebersetzung_DE_ZH.csv"), "w", encoding="utf-8-sig", newline="") as f:
        w = csv.writer(f, delimiter=";", lineterminator="\r\n")
        w.writerow(["ID", "Deutsch", "中文 (简体)", "Korrektur / 修改建议"])
        for k in order:
            w.writerow([k, de[k], zh[k], ""])

    parts = ["<!DOCTYPE html><html><head><meta charset='utf-8'><style>%s</style></head><body>" % CSS,
             "<h1>WoP-Widget %s – Übersetzung Deutsch → Chinesisch (vereinfacht)</h1>" % VERSION,
             "<div class='note'>Platzhalter: $1$ … $4$ werden durch Zahlen oder den Namen des Babys ersetzt "
             "und müssen erhalten bleiben.&nbsp; Grau: interne ID (nur zur Zuordnung).<br>"
             "Texte, die nach einer Zahl stehen (z. B. „ Tage “), beginnen mit einem Leerzeichen.&nbsp; "
             "Platz auf der Uhr ist knapp: kurze Formulierungen bevorzugen.</div>"]
    nr = 0
    for title, keys in SECTIONS:
        parts.append("<table><colgroup><col style='width:47px'><col style='width:665px'><col></colgroup>"
                     "<tr><th class='sec' colspan='3'>%s</th></tr>" % html.escape(title))
        parts.append("<tr class='head'><th>Nr.</th><th>Deutsch</th><th>中文 (简体)</th></tr>")
        prev = None
        for k in keys:
            # weeks with the same comparison as the week before are listed once
            if k.startswith("size") and de[k] == prev:
                continue
            prev = de[k] if k.startswith("size") else None
            nr += 1
            parts.append("<tr><td class='nr'>%d</td><td class='de'><span class='id'>%s</span>"
                         "<span class='txt'>%s</span></td><td class='zh'><span class='txt'>%s</span></td></tr>"
                         % (nr, k, html.escape(de[k]), html.escape(zh[k])))
        parts.append("</table>")
    parts.append("</body></html>")

    tmp = tempfile.mkdtemp()
    page = os.path.join(tmp, "table.html")
    shot = os.path.join(tmp, "table.png")
    with open(page, "w", encoding="utf-8") as f:
        f.write("".join(parts))
    # own profile, otherwise a running Edge takes over the call and no screenshot is written
    subprocess.run([EDGE, "--headless=new", "--disable-gpu", "--hide-scrollbars",
                    "--user-data-dir=" + os.path.join(tmp, "profile"),
                    "--force-device-scale-factor=1", "--window-size=1500,16000",
                    "--screenshot=" + shot, "file:///" + page.replace("\\", "/")],
                   stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    # msedge.exe may return before the headless browser has written the file
    for _ in range(120):
        if os.path.exists(shot) and os.path.getsize(shot) > 0:
            time.sleep(1)
            break
        time.sleep(0.5)

    im = Image.open(shot).convert("RGB")
    gray = im.convert("L")
    bottom = im.height - 1
    while bottom > 0 and min(gray.crop((0, bottom, im.width, bottom + 1)).getdata()) > 250:
        bottom -= 1
    im.crop((0, 0, 1500, min(im.height, bottom + 60))).save(os.path.join(OUT_DIR, "Uebersetzung_DE_ZH.png"))
    print("%d rows, image %dx%d" % (nr, 1500, bottom + 60))


if __name__ == "__main__":
    main()
