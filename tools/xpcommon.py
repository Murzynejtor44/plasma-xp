"""Wspólne stałe i pomocniki dla generatorów grafiki Plasma XP.

Kolory odtworzone na podstawie wyglądu motywu Luna (Windows XP).
Wszystkie grafiki są rysowane od zera przez te skrypty - żadnych plików Microsoftu.
"""
import os

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
PAYLOAD = os.path.join(ROOT, "payload")
LOCAL = os.path.join(PAYLOAD, "local")      # trafia do ~/.local/share
SYSTEM = os.path.join(PAYLOAD, "system")    # trafia do /usr/share (sudo)

# Gradient paska tytułu aktywnego okna (pozycja 0..1, kolor)
TITLE_ACTIVE = [
    (0.00, "#0058ee"), (0.04, "#3593ff"), (0.06, "#288eff"), (0.08, "#127dff"),
    (0.10, "#036ffc"), (0.14, "#0262ee"), (0.20, "#0057e5"), (0.24, "#0054e3"),
    (0.56, "#0055eb"), (0.66, "#005bf5"), (0.76, "#026afe"), (0.86, "#0062ef"),
    (0.92, "#0052d6"), (0.94, "#0040ab"), (1.00, "#003092"),
]
TITLE_INACTIVE = [
    (0.00, "#7697e7"), (0.03, "#7e9ee3"), (0.06, "#94afe8"), (0.08, "#97b4e9"),
    (0.14, "#82a5e4"), (0.17, "#7c9fe2"), (0.25, "#7996de"), (0.56, "#7b99e1"),
    (0.81, "#82a9e9"), (0.89, "#80a5e7"), (0.94, "#7b96e1"), (0.97, "#7a93df"),
    (1.00, "#abbae3"),
]
# Pasek zadań
TASKBAR = [
    (0.00, "#1f2f86"), (0.03, "#3165c4"), (0.06, "#3682e5"), (0.10, "#4490e6"),
    (0.12, "#3883e5"), (0.15, "#2b71e0"), (0.18, "#2663da"), (0.20, "#235bd6"),
    (0.23, "#2258d5"), (0.38, "#2157d6"), (0.54, "#245ddb"), (0.86, "#2562df"),
    (0.89, "#245fdc"), (0.92, "#2158d4"), (0.95, "#1d4ec0"), (0.98, "#1941a5"),
    (1.00, "#1941a5"),
]
# Pasek zadań motywu Zune (xfce-winxp-tc themes/zune/gtk-3.0/styling/taskband.scss)
TASKBAR_ZUNE = [
    (0.00, "#000000"), (0.04, "#000000"), (0.05, "#858585"), (0.19, "#6f6f6f"),
    (0.53, "#545454"), (0.54, "#3d3d3d"), (1.00, "#292929"),
]
# Obszar powiadomień (zasobnik)
TRAY = [
    (0.00, "#0c59b9"), (0.06, "#139ee9"), (0.10, "#18b5f2"), (0.14, "#139beb"),
    (0.19, "#1290e8"), (0.63, "#0d8dea"), (0.81, "#0d9ff1"), (0.88, "#0f9eed"),
    (0.91, "#119be9"), (0.94, "#1392e2"), (0.97, "#137ed7"), (1.00, "#095bc9"),
]
# Ramka okna: kolumny od zewnątrz do środka
FRAME_ACTIVE_LEFT = ["#0831d9", "#166aee", "#0855dd", "#0055e5"]
FRAME_ACTIVE_RIGHT = ["#00138c", "#001ea0", "#003bda", "#0055e5"]
FRAME_INACTIVE_LEFT = ["#6582d0", "#8aa7ec", "#7d99e1", "#7a96df"]
FRAME_INACTIVE_RIGHT = ["#4a5fa8", "#5468b8", "#6f8ad8", "#7a96df"]

FACE = "#ece9d8"        # kolor "przycisku"/okna w Luna
HIGHLIGHT = "#316ac5"
TOOLTIP = "#ffffe1"
GRAYTEXT = "#aca899"


def svg_stops(stops, opacity=None):
    out = []
    for pos, col in stops:
        extra = f' stop-opacity="{opacity}"' if opacity is not None else ""
        out.append(f'<stop offset="{pos:.4f}" stop-color="{col}"{extra}/>')
    return "\n".join(out)


def qml_stops(stops, indent="            "):
    return "\n".join(f'{indent}GradientStop {{ position: {p:.3f}; color: "{c}" }}' for p, c in stops)


def write(path, text, mode="w"):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, mode) as f:
        f.write(text)
    return path


def hex2rgb(h):
    h = h.lstrip("#")
    return tuple(int(h[i:i + 2], 16) for i in (0, 2, 4))


def rgb2hex(r, g, b):
    return "#%02x%02x%02x" % (round(r), round(g), round(b))


def mix(a, b, t):
    ra, rb = hex2rgb(a), hex2rgb(b)
    return rgb2hex(*[x + (y - x) * t for x, y in zip(ra, rb)])
