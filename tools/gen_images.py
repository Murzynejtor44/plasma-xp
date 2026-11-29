#!/usr/bin/env python3
"""Ikony i obrazki używane przez plazmoidy, ekran blokady, SDDM i Plymouth.

Wszystko rysowane wektorowo od zera (SVG) - styl XP, bez plików Microsoftu.
"""
import math
import os
from xpcommon import ROOT, write

ART = os.path.join(ROOT, "art")  # wspólne źródła, kopiowane przez build.py do pakietów


# --------------------------------------------------------------------- flaga
def wave_pane(x0, y0, x1, y1, amp, phase, n=14):
    """Czworokąt z falującą górną i dolną krawędzią (jak powiewająca flaga)."""
    def wy(x, y):
        t = (x - 4) / 26.0
        return y + amp * math.sin(t * math.pi * 1.15 + phase) - 2.2 * t

    top = [(x0 + (x1 - x0) * i / n, None) for i in range(n + 1)]
    pts = [(x, wy(x, y0)) for x, _ in top]
    pts += [(x, wy(x, y1)) for x, _ in reversed(top)]
    d = "M" + " L".join(f"{x:.2f},{y:.2f}" for x, y in pts) + " Z"
    return d


def flag_svg(size=32, shadow=True):
    gap = 1.6
    mx, my = 17.0, 16.0
    panes = [
        (4.0, 4.5, mx - gap / 2, my - gap / 2, "#f65314", "#fb8c5a"),    # czerwony
        (mx + gap / 2, 4.5, 29.5, my - gap / 2, "#7cbb00", "#a8dc3c"),   # zielony
        (4.0, my + gap / 2, mx - gap / 2, 27.5, "#00a1f1", "#5fcbff"),   # niebieski
        (mx + gap / 2, my + gap / 2, 29.5, 27.5, "#ffbb00", "#ffd95a"),  # żółty
    ]
    defs, body = [], []
    for i, (x0, y0, x1, y1, c, c2) in enumerate(panes):
        defs.append(f'<linearGradient id="p{i}" x1="0" y1="0" x2="1" y2="1">'
                    f'<stop offset="0" stop-color="{c2}"/><stop offset="1" stop-color="{c}"/></linearGradient>')
        d = wave_pane(x0, y0, x1, y1, 1.3, 0.2)
        if shadow:
            body.append(f'<path d="{d}" transform="translate(0.7,0.9)" fill="#000" fill-opacity="0.35"/>')
        body.append(f'<path d="{d}" fill="url(#p{i})" stroke="#000" stroke-opacity="0.18" stroke-width="0.4"/>')
    return (f'<svg xmlns="http://www.w3.org/2000/svg" width="{size}" height="{size}" viewBox="0 0 32 32">'
            f'<defs>{"".join(defs)}</defs>{"".join(body)}</svg>\n')


# --------------------------------------------------------------- ikony XP
def tile_icon(c1, c2, glyph, size=32, rim="#ffffff"):
    """Błyszczący zaokrąglony kwadrat z białym symbolem (styl okien Wyloguj/Wyłącz)."""
    return f'''<svg xmlns="http://www.w3.org/2000/svg" width="{size}" height="{size}" viewBox="0 0 32 32">
<defs>
 <linearGradient id="b" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="{c1}"/><stop offset="1" stop-color="{c2}"/></linearGradient>
 <radialGradient id="h" cx="0.3" cy="0.22" r="0.7"><stop offset="0" stop-color="#fff" stop-opacity="0.65"/><stop offset="1" stop-color="#fff" stop-opacity="0"/></radialGradient>
</defs>
<rect x="1.5" y="2" width="29" height="29" rx="5" fill="#000" fill-opacity="0.25"/>
<rect x="1" y="1" width="29" height="29" rx="5" fill="url(#b)" stroke="{rim}" stroke-opacity="0.9" stroke-width="1.4"/>
<rect x="2" y="2" width="27" height="27" rx="4" fill="url(#h)"/>
<g fill="none" stroke="#ffffff" stroke-width="3" stroke-linecap="round" stroke-linejoin="round">{glyph}</g>
</svg>
'''


POWER = '<path d="M10.2 9.8 A8 8 0 1 0 20.8 9.8"/><path d="M15.5 6.5 V15"/>'
RESTART = '<path d="M21.5 11 A7.5 7.5 0 1 0 22.5 18"/><path d="M22.5 6.5 V12 H17" />'
KEY = ('<circle cx="11" cy="15.5" r="4.2"/><path d="M15 15.5 H24.5 M21 15.5 V19.5 M24 15.5 V18.5"/>')
SWITCH = ('<path d="M8 11.5 H22 M18.5 8 L22 11.5 L18.5 15"/><path d="M24 20 H10 M13.5 16.5 L10 20 L13.5 23.5"/>')
ARROW = '<path d="M11.5 8.5 L20 15.5 L11.5 22.5" fill="#ffffff" stroke-width="1.5"/>'


def icons():
    return {
        "turnoff.svg": tile_icon("#f0754a", "#c22d12", POWER),
        "standby.svg": tile_icon("#ffd35c", "#e08a00", POWER),
        "restart.svg": tile_icon("#7dd46a", "#2c8a1c", RESTART),
        "logoff.svg": tile_icon("#ffc14d", "#de7a00", KEY),
        "switchuser.svg": tile_icon("#79b2f7", "#2257c9", SWITCH),
        "allprograms.svg": tile_icon("#6ccb4f", "#2f8d1e", ARROW, size=20),
    }


# ----------------------------------------------------------- obraz użytkownika
def user_picture():
    """Prosty pejzaż (niebo, wzgórze, słońce) jako domyślny obraz konta."""
    return '''<svg xmlns="http://www.w3.org/2000/svg" width="96" height="96" viewBox="0 0 96 96">
<defs>
 <linearGradient id="sky" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#2f6fd6"/><stop offset="0.7" stop-color="#8fc0f2"/><stop offset="1" stop-color="#cfe6fb"/></linearGradient>
 <linearGradient id="hill" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#6cc43a"/><stop offset="1" stop-color="#2e7d17"/></linearGradient>
 <radialGradient id="sun" cx="0.5" cy="0.5" r="0.5"><stop offset="0" stop-color="#fffbd0"/><stop offset="0.6" stop-color="#ffd84a"/><stop offset="1" stop-color="#ffb000" stop-opacity="0"/></radialGradient>
</defs>
<rect width="96" height="96" fill="url(#sky)"/>
<circle cx="70" cy="26" r="16" fill="url(#sun)"/>
<ellipse cx="30" cy="30" rx="16" ry="6" fill="#fff" fill-opacity="0.85"/>
<ellipse cx="40" cy="27" rx="10" ry="6" fill="#fff" fill-opacity="0.9"/>
<path d="M-4 70 C20 52 52 50 100 66 L100 100 L-4 100 Z" fill="url(#hill)"/>
<path d="M-4 84 C30 72 62 76 100 86 L100 100 L-4 100 Z" fill="#3f9a22" fill-opacity="0.7"/>
</svg>
'''


def main():
    write(os.path.join(ART, "flag.svg"), flag_svg())
    write(os.path.join(ART, "flag-noshadow.svg"), flag_svg(shadow=False))
    for name, svg in icons().items():
        write(os.path.join(ART, name), svg)
    write(os.path.join(ART, "user.svg"), user_picture())
    render_png(os.path.join(ART, "user.svg"), os.path.join(ART, "user.png"), 96)
    print("grafiki:", ART)


def render_png(svg, png, size):
    """Renderuje SVG do PNG przez Qt (tylko przy budowaniu)."""
    try:
        import sys
        from PyQt6.QtGui import QGuiApplication, QImage, QPainter
        from PyQt6.QtSvg import QSvgRenderer
        from PyQt6.QtCore import QRectF
    except ImportError:
        print("  (brak PyQt6 - pomijam", png, ")")
        return
    os.environ.setdefault("QT_QPA_PLATFORM", "offscreen")
    app = QGuiApplication.instance() or QGuiApplication(sys.argv)
    img = QImage(size, size, QImage.Format.Format_ARGB32)
    img.fill(0)
    p = QPainter(img)
    QSvgRenderer(svg).render(p, QRectF(0, 0, size, size))
    p.end()
    img.save(png)


if __name__ == "__main__":
    main()
