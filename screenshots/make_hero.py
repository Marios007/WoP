"""Hero images (1440x720) that explain the widget, in English and German, in the look of the
hero of the Pregnancy watch face.
Usage: python screenshots/make_hero.py   (needs Pillow and Microsoft Edge to render the page)
Uses the framed watches in screenshots/ConnectIQ/3.2, writes ConnectIQ/3.2/store/Hero*_1440x720.png"""
import math, os, pathlib, subprocess, tempfile
from PIL import Image, ImageChops, ImageFilter

ROOT = pathlib.Path(__file__).resolve().parent
SHOTS = ROOT / "ConnectIQ" / "3.2"
EDGE = r"C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe"
INK, LINE, BACK = "#FFFFFF", "#A79FBD", "#0D0916"
ICONS = ROOT.parent / "resources" / "drawables" / "IconSize"
# week and illustration, left to right along the bottom
ROW = [(4, "Poppy"), (7, "blueberry"), (8, "raspberry"), (12, "plum"), (15, "lemon"), (17, "avocado2"), (20, "sweet_potato"),
       (23, "broccoli"), (28, "pineapple"), (31, "banana"), (37, "jackfruit"), (39, "pumpkin"), (40, "watermelon")]

# "at": ends of the label lines on the display, beside the texts of this language
TEXT = {
    "Hero_1440x720.png": dict(
        lang="en", main="Main_ENG_fenix9", size="Size_ENG_forerunner265", baby="Baby_Main_ENG_venu4",
        title="Your pregnancy<br>at a glance",
        ring="Trimester ring", today="Today", days="Days to go", due="Due date",
        week="Current<br>week", tri="Trimester",
        page2="Your baby’s size<br>and weight", born="After the birth:<br>baby mode", week_n="Week {}",
        at=dict(days=(0.172, 0.675), due=(0.256, 0.79), week=(0.915, 0.42), tri=(0.785, 0.515))),
    "Hero_DEU_1440x720.png": dict(
        lang="de", main="Main_DEU_fenix9", size="Size_DEU_forerunner265", baby="Baby_Main_DEU_venu4",
        title="Deine Schwangerschaft<br>auf einen Blick",
        ring="Trimester-Ring", today="Heute", days="Tage bis<br>zum Termin", due="Geburtstermin",
        week="Aktuelle<br>Woche", tri="Trimester",
        page2="Größe und Gewicht<br>deines Babys", born="Nach der Geburt:<br>Baby-Modus", week_n="{}. SSW",
        at=dict(days=(0.162, 0.675), due=(0.236, 0.79), week=(0.846, 0.374), tri=(0.74, 0.515))),
}

# large watch: center of the display on the page, center of the display in the framed image, its diameter
CX, CY, SCALE = 520, 288, 0.86
FENIX = (319, 435, 454)
D = FENIX[2] * SCALE


def at(u, v):
    """point on the display, (0, 0) = top left, (1, 1) = bottom right"""
    return CX + (u - 0.5) * D, CY + (v - 0.5) * D


def arc(r, a, b, color, width):
    p = [(CX + r * math.sin(math.radians(t)), CY - r * math.cos(math.radians(t))) for t in (a, b)]
    return (f'<path d="M {p[0][0]:.1f} {p[0][1]:.1f} A {r} {r} 0 {int(b - a > 180)} 1 {p[1][0]:.1f} {p[1][1]:.1f}" '
            f'fill="none" stroke="{color}" stroke-width="{width}"/>')


def no_white(name, tmp):
    """the device frames are made for a white page: clear the white gaps between the strap and the lugs"""
    im = Image.open(SHOTS / f"{name}.png").convert("RGBA")
    w, h = im.size
    *rgb, a = im.split()

    def brighter(limit):
        """mask of the pixels with all three channels above the limit"""
        mask = Image.new("L", im.size, 255)
        for c in rgb:
            mask = ImageChops.multiply(mask, Image.eval(c, lambda v: 255 * (v > limit)))
        return mask

    white = brighter(251)
    white.paste(0, (0, h // 5, w, h * 7 // 10))  # only above and below the case,
    white.paste(0, (w * 3 // 10, 0, w * 7 // 10, h))  # not the lettering in the middle
    # with the gray pixels at the edge of a gap
    gap = ImageChops.multiply(white.filter(ImageFilter.MaxFilter(5)), brighter(150))
    im.putalpha(ImageChops.subtract(a, gap))
    out = pathlib.Path(tmp) / f"{name}.png"
    im.save(out)
    return out


def page(t, tmp):
    # the ring once more, large and pale, as background
    back = "".join(arc(620, a + 1, b - 1, c, 150) for a, b, c in
                   [(0, 108, "#2B1122"), (108, 252, "#1F1231"), (252, 360, "#101E30")])
    lines, labels = [], []

    def call(text, side, y, target):
        tx, ty = at(*target)
        x = 212 if side == "left" else 836
        lines.append(f'<path d="M {x} {y} L {tx:.1f} {ty:.1f}" stroke="{LINE}" stroke-width="2.5"/>'
                     f'<circle cx="{tx:.1f}" cy="{ty:.1f}" r="5" fill="{LINE}"/>')
        pos = f"right: {1440 - x + 12}px; text-align: right" if side == "left" else f"left: {x + 12}px"
        labels.append(f'<div class="label" style="top: {y}px; {pos}">{text}</div>')

    call(t["ring"], "left", 116, (0.145, 0.165))
    call(t["today"], "left", 226, (-0.022, 0.449))
    call(t["days"], "left", 346, t["at"]["days"])
    call(t["due"], "left", 456, t["at"]["due"])
    call(t["week"], "right", 232, t["at"]["week"])
    call(t["tri"], "right", 346, t["at"]["tri"])

    # the illustrations in a band at the bottom, growing week by week
    n, cells = len(ROW), []
    sizes = [62 + 40 * k / (n - 1) for k in range(n)]
    gap = (1440 - 2 * 36 - sum(sizes)) / (n - 1)
    x = 36
    for (week, icon), size in zip(ROW, sizes):
        cells.append(f'<img src="{(ICONS / (icon + ".svg")).as_uri()}" style="left: {x:.1f}px; top: {674 - size:.1f}px; width: {size:.1f}px; height: {size:.1f}px">'
                     f'<div class="week" style="left: {x + size / 2 - 60:.1f}px">{t["week_n"].format(week)}</div>')
        x += size + gap

    def watch(name, cx, cy, height=None):
        """@param height height of the image on the page; the large watch is placed by its display"""
        src = no_white(name, tmp)
        w, h = Image.open(src).size
        if height is None:
            left, top, scale = cx - FENIX[0] * SCALE, cy - FENIX[1] * SCALE, SCALE
        else:
            scale = height / h
            left, top = cx - w * scale / 2, cy - height / 2
        return (f'<img src="{src.as_uri()}" style="left: {left:.1f}px; top: {top:.1f}px; '
                f'width: {w * scale:.1f}px; height: {h * scale:.1f}px">')

    return f"""<!doctype html><html lang="{t['lang']}"><meta charset="utf-8">
<link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Figtree:wght@600;700&display=swap">
<style>
body {{ margin: 0; width: 1440px; height: 720px; overflow: hidden; position: relative; background: {BACK};
       font-family: Figtree, 'Segoe UI', sans-serif; color: {INK}; }}
svg, img {{ position: absolute; }}
svg {{ left: 0; top: 0; }}
.label {{ position: absolute; transform: translateY(-50%); font-size: 27px; line-height: 1.15; font-weight: 600; white-space: nowrap; }}
.band {{ position: absolute; left: 0; top: 556px; width: 1440px; height: 164px; background: #000000; }}
.week {{ position: absolute; top: 682px; width: 120px; text-align: center; font-size: 18px; line-height: 1.2; font-weight: 600; color: #C9C3D8; }}
.under {{ width: 240px; top: 516px; text-align: center; font-size: 24px; }}
h1 {{ position: absolute; left: 848px; top: 30px; margin: 0; font-size: 44px; line-height: 1.08; font-weight: 700; letter-spacing: -0.01em; }}
</style>
<svg width="1440" height="720">{back}</svg>
{watch(t['main'], CX, CY)}
{watch(t['size'], 1090, 314, 332)}
{watch(t['baby'], 1320, 314, 332)}
<svg width="1440" height="720" fill="none">{''.join(lines)}</svg>
<div class="band"></div>
{''.join(cells)}
{''.join(labels)}
<h1>{t['title']}</h1>
<div class="label under" style="left: 970px">{t['page2']}</div>
<div class="label under" style="left: 1200px">{t['born']}</div>
</html>"""


for name, t in TEXT.items():
    with tempfile.TemporaryDirectory(ignore_cleanup_errors=True) as tmp:
        html = pathlib.Path(tmp) / "hero.html"
        html.write_text(page(t, tmp), encoding="utf-8")
        out = SHOTS / "store" / name
        out.parent.mkdir(parents=True, exist_ok=True)
        subprocess.run([EDGE, "--headless=new", "--disable-gpu", f"--user-data-dir={tmp}\\edge", "--hide-scrollbars",
                        "--allow-file-access-from-files", "--virtual-time-budget=5000", "--window-size=1440,720",
                        f"--screenshot={out}", html.as_uri()], check=True, capture_output=True, timeout=60)
        print(out, os.path.getsize(out))
