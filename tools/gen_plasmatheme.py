#!/usr/bin/env python3
"""Motyw pulpitu Plasmy "Luna XP" (desktoptheme).

Każda ramka jest budowana jako 9-slice z warstw (zaokrąglonych prostokątów
wciętych o k pikseli). Geometria każdego elementu mieści się dokładnie
w jego obszarze, więc KSvg poprawnie wylicza granice elementów.
"""
import json
import os
import shutil
from xpcommon import LOCAL, TASKBAR, TASKBAR_ZUNE, svg_stops, write

THEME = os.path.join(LOCAL, "plasma", "desktoptheme", "LunaXP")

_defs = []
_grad_id = [0]


def vgrad(stops, y1, y2, x=0):
    """Pionowy gradient w układzie współrzędnych dokumentu."""
    _grad_id[0] += 1
    gid = f"g{_grad_id[0]}"
    _defs.append(f'<linearGradient id="{gid}" gradientUnits="userSpaceOnUse" x1="{x}" y1="{y1}" x2="{x}" y2="{y2}">'
                 f'{svg_stops(stops)}</linearGradient>')
    return f"url(#{gid})"


def fill_attr(f):
    if isinstance(f, tuple):  # (kolor, krycie)
        return f'fill="{f[0]}" fill-opacity="{f[1]}"'
    return f'fill="{f}"'


def corner_path(k, R, B, corner):
    """Ścieżka warstwy k (wcięcie) w narożniku o promieniu R, rozmiar kafla B, w lokalnych współrzędnych 0..B."""
    r = R - k
    if r <= 0:
        pts = {"tl": f"M{k},{k} H{B} V{B} H{k} Z", "tr": f"M0,{k} H{B - k} V{B} H0 Z",
               "bl": f"M{k},0 H{B} V{B - k} H{k} Z", "br": f"M0,0 H{B - k} V{B - k} H0 Z"}
        return pts[corner]
    if corner == "tl":
        return f"M{k},{B} V{R} A{r},{r} 0 0 1 {R},{k} H{B} V{B} Z"
    if corner == "tr":
        return f"M0,{k} H{B - R} A{r},{r} 0 0 1 {B - k},{R} V{B} H0 Z"
    if corner == "bl":
        return f"M{k},0 H{B} V{B - k} H{R} A{r},{r} 0 0 1 {k},{B - R} Z"
    return f"M0,0 H{B - k} V{B - R} A{r},{r} 0 0 1 {B - R},{B - k} H0 Z"


def nine(prefix, ox, oy, W, H, B, R, layers, center_fill=None):
    """Zwraca SVG elementów 9-slice.

    layers: lista wypełnień od zewnątrz; warstwa k to prostokąt wcięty o k px.
    Ostatnia warstwa (lub center_fill) wypełnia środek.
    """
    p = f"{prefix}-" if prefix else ""
    out = []
    cw, ch = W - 2 * B, H - 2 * B
    # narożniki
    for corner, (cx, cy) in {"topleft": (0, 0), "topright": (W - B, 0),
                             "bottomleft": (0, H - B), "bottomright": (W - B, H - B)}.items():
        key = {"topleft": "tl", "topright": "tr", "bottomleft": "bl", "bottomright": "br"}[corner]
        parts = []
        for k, f in enumerate(layers[:B]):
            parts.append(f'<path d="{corner_path(k, R, B, key)}" {fill_attr(f)}/>')
        if len(layers) <= B and center_fill is None:
            pass
        out.append(f'<g id="{p}{corner}" transform="translate({ox + cx},{oy + cy})">'
                   f'<rect x="0" y="0" width="{B}" height="{B}" fill="none"/>{"".join(parts)}</g>')
    # krawędzie
    edges = {
        "top": lambda k: (B, k, cw, B - k),
        "bottom": lambda k: (B, H - B, cw, B - k),
        "left": lambda k: (k, B, B - k, ch),
        "right": lambda k: (W - B, B, B - k, ch),
    }
    for name, geo in edges.items():
        parts = []
        for k, f in enumerate(layers[:B]):
            x, y, w, h = geo(k)
            parts.append(f'<rect x="{ox + x}" y="{oy + y}" width="{w}" height="{h}" {fill_attr(f)}/>')
        x, y, w, h = geo(0)
        out.append(f'<g id="{p}{name}"><rect x="{ox + x}" y="{oy + y}" width="{w}" height="{h}" fill="none"/>'
                   f'{"".join(parts)}</g>')
    cf = center_fill if center_fill is not None else layers[-1]
    out.append(f'<rect id="{p}center" x="{ox + B}" y="{oy + B}" width="{cw}" height="{ch}" {fill_attr(cf)}/>')
    return "\n".join(out)


def hints(prefix, ox, oy, top, bottom, left, right, kind="margin"):
    p = f"{prefix}-" if prefix else ""
    z = 1e-8

    def r(name, w, h, dx):
        return f'<rect id="{p}hint-{name}-{kind}" x="{ox + dx}" y="{oy}" width="{w if w > 0 else z}" height="{h if h > 0 else z}" fill="none"/>'
    return "\n".join([r("top", 1, top, 0), r("bottom", 1, bottom, 2), r("left", left, 1, 4), r("right", right, 1, 6)])


def shadow_nine(prefix, ox, oy, sizes, alpha=0.32):
    """Miękki cień: rozmiary (top, right, bottom, left) w px wokół ramki."""
    t, rgt, b, lft = sizes
    p = f"{prefix}-" if prefix else ""
    W = lft + 10 + rgt
    H = t + 10 + b
    out = []

    def lin(x1, y1, x2, y2):
        _grad_id[0] += 1
        gid = f"g{_grad_id[0]}"
        _defs.append(f'<linearGradient id="{gid}" gradientUnits="userSpaceOnUse" x1="{x1}" y1="{y1}" x2="{x2}" y2="{y2}">'
                     f'<stop offset="0" stop-color="#000" stop-opacity="{alpha}"/>'
                     f'<stop offset="1" stop-color="#000" stop-opacity="0"/></linearGradient>')
        return f"url(#{gid})"

    def rad(cx, cy, r):
        _grad_id[0] += 1
        gid = f"g{_grad_id[0]}"
        _defs.append(f'<radialGradient id="{gid}" gradientUnits="userSpaceOnUse" cx="{cx}" cy="{cy}" r="{max(r, 0.01)}">'
                     f'<stop offset="0" stop-color="#000" stop-opacity="{alpha}"/>'
                     f'<stop offset="1" stop-color="#000" stop-opacity="0"/></radialGradient>')
        return f"url(#{gid})"

    X0, Y0 = ox, oy
    cx0, cy0 = X0 + lft, Y0 + t           # lewy górny róg "okna"
    cx1, cy1 = cx0 + 10, cy0 + 10         # prawy dolny róg okna
    z = 1e-8
    out.append(f'<rect id="{p}top" x="{cx0}" y="{Y0}" width="10" height="{t or z}" fill="{lin(0, cy0, 0, Y0) if t else "none"}"/>')
    out.append(f'<rect id="{p}bottom" x="{cx0}" y="{cy1}" width="10" height="{b or z}" fill="{lin(0, cy1, 0, cy1 + b) if b else "none"}"/>')
    out.append(f'<rect id="{p}left" x="{X0}" y="{cy0}" width="{lft or z}" height="10" fill="{lin(cx0, 0, X0, 0) if lft else "none"}"/>')
    out.append(f'<rect id="{p}right" x="{cx1}" y="{cy0}" width="{rgt or z}" height="10" fill="{lin(cx1, 0, cx1 + rgt, 0) if rgt else "none"}"/>')
    out.append(f'<rect id="{p}topleft" x="{X0}" y="{Y0}" width="{lft or z}" height="{t or z}" fill="{rad(cx0, cy0, max(t, lft)) if t and lft else "none"}"/>')
    out.append(f'<rect id="{p}topright" x="{cx1}" y="{Y0}" width="{rgt or z}" height="{t or z}" fill="{rad(cx1, cy0, max(t, rgt)) if t and rgt else "none"}"/>')
    out.append(f'<rect id="{p}bottomleft" x="{X0}" y="{cy1}" width="{lft or z}" height="{b or z}" fill="{rad(cx0, cy1, max(b, lft)) if b and lft else "none"}"/>')
    out.append(f'<rect id="{p}bottomright" x="{cx1}" y="{cy1}" width="{rgt or z}" height="{b or z}" fill="{rad(cx1, cy1, max(b, rgt)) if b and rgt else "none"}"/>')
    out.append(f'<rect id="{p}center" x="{cx0}" y="{cy0}" width="10" height="10" fill="none"/>')
    out.append(hints(prefix + "-hint" if False else prefix, X0, Y0 + H + 2, t, b, lft, rgt))
    return "\n".join(out), W, H


def document(body, w, h):
    defs = "\n".join(_defs)
    _defs.clear()
    return (f'<?xml version="1.0" encoding="UTF-8"?>\n'
            f'<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}" viewBox="0 0 {w} {h}">\n'
            f'<defs>\n{defs}\n</defs>\n{body}\n</svg>\n')


# --------------------------------------------------------------------------- elementy
def panel_background(stops=TASKBAR):
    H = 30
    W = 40
    g = vgrad(stops, 0, H)
    body = nine("", 0, 0, W, H, 1, 0, [g], center_fill=g)
    body += "\n" + hints("", 0, H + 4, 0, 0, 0, 0)
    return document(body, 60, 50)


def dialog_background(center="#ffffff", border="#aca899", margin=3, shadow=(2, 5, 5, 2), alpha=0.30):
    W, H = 40, 40
    body = nine("", 0, 0, W, H, 1, 0, [border], center_fill=center)
    body += "\n" + hints("", 0, H + 4, margin, margin, margin, margin)
    sh, sw, shh = shadow_nine("shadow", 50, 0, shadow, alpha)
    body += "\n" + sh
    return document(body, 50 + sw + 4, max(H, shh) + 20)


def tooltip():
    return dialog_background(center="#ffffe1", border="#000000", margin=3, shadow=(1, 3, 3, 1), alpha=0.25)


def viewitem():
    parts = []
    y = 0
    for prefix, fill in (("hover", "#c1d2ee"), ("selected", "#98b5e2"), ("selected+hover", "#8aaadc"),
                         ("normal", None)):
        if fill is None:
            parts.append(nine(prefix, 0, y, 30, 20, 1, 0, [("#ffffff", 0)], center_fill=("#ffffff", 0)))
        else:
            parts.append(nine(prefix, 0, y, 30, 20, 1, 0, ["#316ac5"], center_fill=fill))
        parts.append(hints(prefix, 40, y, 3, 3, 4, 4))
        y += 30
    return document("\n".join(parts), 60, y)


def listitem():
    parts = []
    y = 0
    for prefix, border, fill in (("normal", ("#ffffff", 0), ("#ffffff", 0)), ("pressed", "#316ac5", "#98b5e2"),
                                 ("hover", "#316ac5", "#c1d2ee"), ("section", "#ece9d8", "#ece9d8")):
        parts.append(nine(prefix, 0, y, 30, 20, 1, 0, [border], center_fill=fill))
        parts.append(hints(prefix, 40, y, 3, 3, 4, 4))
        y += 30
    parts.append(f'<rect id="separator" x="0" y="{y}" width="30" height="1" fill="#aca899"/>')
    return document("\n".join(parts), 60, y + 10)


def button():
    """Przycisk XP: zaokrąglony (r=3), ciemnoniebieska obwódka, biało-beżowy gradient."""
    W, H, B, R = 40, 23, 3, 3
    parts = []
    y = 0

    def face(top="#ffffff", mid="#f3f2ec", bottom="#d6d0c5"):
        return vgrad([(0, top), (0.55, mid), (0.85, "#ecebe5"), (1, bottom)], y, y + H)

    # normal
    f = face()
    parts.append(nine("normal", 0, y, W, H, B, R, ["#003c74", f, f], center_fill=f))
    parts.append(hints("normal", W + 10, y, 4, 4, 6, 6))
    y += H + 6
    # hover: pomarańczowy pierścień
    f = face()
    ring = vgrad([(0, "#fff0cf"), (0.5, "#fdd889"), (1, "#f8b330")], y, y + H)
    parts.append(nine("hover", 0, y, W, H, B, R, ["#003c74", ring, ring], center_fill=f))
    parts.append(hints("hover", W + 10, y, 4, 4, 6, 6))
    y += H + 6
    # pressed
    pf = vgrad([(0, "#cdcac3"), (0.15, "#e3e2da"), (1, "#eeede5")], y, y + H)
    parts.append(nine("pressed", 0, y, W, H, B, R, ["#003c74", pf, pf], center_fill=pf))
    parts.append(hints("pressed", W + 10, y, 4, 4, 6, 6))
    y += H + 6
    # focus: niebieski pierścień
    f = face()
    ring = vgrad([(0, "#cee7ff"), (0.5, "#98c0f4"), (1, "#69a1eb")], y, y + H)
    parts.append(nine("focus", 0, y, W, H, B, R, ["#003c74", ring, f], center_fill=f))
    parts.append(hints("focus", W + 10, y, 4, 4, 6, 6))
    y += H + 6
    # przyciski narzędziowe (płaskie) - jak na paskach narzędzi Eksploratora
    tf = vgrad([(0, "#ffffff"), (1, "#e3e3db")], y, y + H)
    parts.append(nine("toolbutton-hover", 0, y, W, H, B, R, ["#cecec3", tf, tf], center_fill=tf))
    parts.append(hints("toolbutton-hover", W + 10, y, 4, 4, 6, 6))
    y += H + 6
    tp = vgrad([(0, "#dcdcd2"), (1, "#ebebe4")], y, y + H)
    parts.append(nine("toolbutton-pressed", 0, y, W, H, B, R, ["#9d9d92", tp, tp], center_fill=tp))
    parts.append(hints("toolbutton-pressed", W + 10, y, 4, 4, 6, 6))
    y += H + 6
    tfo = vgrad([(0, "#ffffff"), (1, "#e3e3db")], y, y + H)
    parts.append(nine("toolbutton-focus", 0, y, W, H, B, R, ["#316ac5", tfo, tfo], center_fill=tfo))
    parts.append(hints("toolbutton-focus", W + 10, y, 4, 4, 6, 6))
    y += H + 6
    # brak cienia pod przyciskami
    parts.append(nine("shadow", 0, y, W, H, B, R, [("#000", 0)] * 3, center_fill=("#000", 0)))
    parts.append(hints("shadow", W + 10, y, 0, 0, 0, 0))
    y += H + 6
    return document("\n".join(parts), W + 20, y)


def lineedit():
    W, H = 40, 22
    parts = []
    y = 0
    for prefix, border in (("base", "#7f9db9"), ("hover", "#7f9db9"), ("focus", "#316ac5")):
        if prefix == "base":
            parts.append(nine(prefix, 0, y, W, H, 1, 0, [border], center_fill="#ffffff"))
        else:
            parts.append(nine(prefix, 0, y, W, H, 1, 0, [border], center_fill=("#ffffff", 0)))
        parts.append(hints(prefix, W + 10, y, 3, 3, 3, 3))
        y += H + 6
    return document("\n".join(parts), W + 20, y)


def frame():
    W, H = 30, 30
    parts = []
    y = 0
    for prefix, layers, cf in (("plain", ["#aca899"], ("#ffffff", 0)),
                               ("sunken", ["#7f9db9"], ("#ffffff", 0)),
                               ("raised", ["#ffffff", "#aca899"], ("#ffffff", 0))):
        B = len(layers)
        parts.append(nine(prefix, 0, y, W, H, B, 0, layers, center_fill=cf))
        parts.append(hints(prefix, W + 10, y, 2, 2, 2, 2))
        y += H + 6
    return document("\n".join(parts), W + 20, y)


def line():
    body = ('<rect id="horizontal-line" x="0" y="0" width="10" height="1" fill="#aca899"/>\n'
            '<rect id="vertical-line" x="20" y="0" width="1" height="10" fill="#aca899"/>')
    return document(body, 30, 12)


def plasmoidheading():
    W, H = 40, 30
    parts = []
    hg = vgrad([(0, "#f7f6f1"), (1, "#ece9d8")], 0, H)
    parts.append(nine("header", 0, 0, W, H, 1, 0, [("#ffffff", 0)], center_fill=hg))
    # dolna krawędź nagłówka - linia
    parts[-1] = parts[-1].replace('<g id="header-bottom">', '<g id="header-bottom"><rect x="1" y="29" width="38" height="1" fill="#aca899"/>')
    fg = vgrad([(0, "#ece9d8"), (1, "#f7f6f1")], 40, 40 + H)
    parts.append(nine("footer", 0, 40, W, H, 1, 0, [("#ffffff", 0)], center_fill=fg))
    parts[-1] = parts[-1].replace('<g id="footer-top">', '<g id="footer-top"><rect x="1" y="40" width="38" height="1" fill="#aca899"/>')
    parts.append(hints("", 50, 0, 4, 4, 6, 6))
    return document("\n".join(parts), 70, 80)


def widget_background():
    return dialog_background(center="#ffffff", border="#7f9db9", margin=6, shadow=(2, 4, 4, 2), alpha=0.25)


FILES = {
    "widgets/panel-background.svg": panel_background,
    "opaque/widgets/panel-background.svg": panel_background,
    "translucent/widgets/panel-background.svg": panel_background,
    "solid/widgets/panel-background.svg": panel_background,
    "dialogs/background.svg": dialog_background,
    "opaque/dialogs/background.svg": dialog_background,
    "translucent/dialogs/background.svg": dialog_background,
    "solid/dialogs/background.svg": dialog_background,
    "widgets/tooltip.svg": tooltip,
    "opaque/widgets/tooltip.svg": tooltip,
    "translucent/widgets/tooltip.svg": tooltip,
    "solid/widgets/tooltip.svg": tooltip,
    "widgets/background.svg": widget_background,
    "translucent/widgets/background.svg": widget_background,
    "solid/widgets/background.svg": widget_background,
    "widgets/viewitem.svg": viewitem,
    "widgets/listitem.svg": listitem,
    "widgets/button.svg": button,
    "widgets/lineedit.svg": lineedit,
    "widgets/frame.svg": frame,
    "widgets/line.svg": line,
    "widgets/plasmoidheading.svg": plasmoidheading,
}


def main():
    if os.path.isdir(THEME):
        shutil.rmtree(THEME)
    for rel, fn in FILES.items():
        write(os.path.join(THEME, rel), fn())
    meta = {
        "KPlugin": {
            "Authors": [{"Name": "Plasma XP"}],
            "Category": "",
            "Description": "Windows XP Luna",
            "Id": "LunaXP",
            "License": "GPL",
            "Name": "Luna XP",
            "Version": "1.0",
        },
        "X-Plasma-API-Minimum-Version": "6.0",
    }
    write(os.path.join(THEME, "metadata.json"), json.dumps(meta, indent=4) + "\n")
    write(os.path.join(THEME, "plasmarc"), """[ContrastEffect]
enabled=false

[BlurBehindEffect]
enabled=false

[AdaptiveTransparency]
enabled=false

[Wallpaper]
defaultWallpaperTheme=Bliss
defaultFileSuffix=.jpg
defaultWidth=1920
defaultHeight=1080
""")
    # Motyw dla ciemnych aplikacji: tylko tło paska XP. Brakujące grafiki (okienka, podpowiedzi,
    # przyciski) KSvg bierze z motywu domyślnego Breeze, który ciemnieje razem ze schematem.
    # Osobna nazwa, bo przy brakującym pliku KSvg najpierw szuka motywu o tej samej nazwie
    # w kolejnych katalogach (np. kopia LunaXP w /usr/local/share dla ekranu logowania).
    dark = os.path.join(os.path.dirname(THEME), "LunaXPDark")
    if os.path.isdir(dark):
        shutil.rmtree(dark)
    for rel, fn in FILES.items():
        if rel.endswith("panel-background.svg"):
            write(os.path.join(dark, rel), fn())
    dmeta = json.loads(json.dumps(meta))
    dmeta["KPlugin"].update({"Id": "LunaXPDark", "Name": "Luna XP (ciemny)", "Description": "Windows XP Luna - tryb ciemny"})
    write(os.path.join(dark, "metadata.json"), json.dumps(dmeta, indent=4) + "\n")
    shutil.copy(os.path.join(THEME, "plasmarc"), os.path.join(dark, "plasmarc"))
    # tło paska dla obu wariantów (xp-variant podmienia widgets/panel-background.svg)
    for name, stops in (("luna", TASKBAR), ("zune", TASKBAR_ZUNE)):
        write(os.path.join(LOCAL, "plasma-xp", "variants", name, "panel-background.svg"), panel_background(stops))
    print("motyw plasmy:", THEME)


if __name__ == "__main__":
    main()
