#!/usr/bin/env python3
"""Schemat kolorów KDE "Luna XP" (kolory systemowe Windows XP Luna)."""
import os
from xpcommon import LOCAL, write


def rgb(h):
    h = h.lstrip("#")
    return ",".join(str(int(h[i:i + 2], 16)) for i in (0, 2, 4))


def group(name, bg, alt, fg, inactive="#aca899", active="#0054e3", link="#0000ff", visited="#800080",
          negative="#c00000", neutral="#b07800", positive="#008000", focus="#316ac5", hover="#f8b330"):
    return f"""[{name}]
BackgroundAlternate={rgb(alt)}
BackgroundNormal={rgb(bg)}
DecorationFocus={rgb(focus)}
DecorationHover={rgb(hover)}
ForegroundActive={rgb(active)}
ForegroundInactive={rgb(inactive)}
ForegroundLink={rgb(link)}
ForegroundNegative={rgb(negative)}
ForegroundNeutral={rgb(neutral)}
ForegroundNormal={rgb(fg)}
ForegroundPositive={rgb(positive)}
ForegroundVisited={rgb(visited)}
"""


def scheme():
    parts = [
        """[ColorEffects:Disabled]
Color=172,168,153
ColorAmount=0
ColorEffect=0
ContrastAmount=0.55
ContrastEffect=1
IntensityAmount=0.1
IntensityEffect=2

[ColorEffects:Inactive]
ChangeSelectionColor=false
Color=112,111,110
ColorAmount=0
ColorEffect=0
ContrastAmount=0
ContrastEffect=0
Enable=false
IntensityAmount=0
IntensityEffect=0
""",
        group("Colors:Window", "#ece9d8", "#f1efe2", "#000000"),
        group("Colors:View", "#ffffff", "#f5f4ee", "#000000"),
        group("Colors:Button", "#f4f3ee", "#ece9d8", "#000000"),
        group("Colors:Selection", "#316ac5", "#c1d2ee", "#ffffff", inactive="#e0e8f6", active="#ffffff",
              link="#ffffcc", visited="#e0c0ff"),
        group("Colors:Tooltip", "#ffffe1", "#fffff0", "#000000"),
        group("Colors:Header", "#ece9d8", "#f1efe2", "#000000"),
        group("Colors:Header][Inactive", "#ece9d8", "#f1efe2", "#000000"),
        group("Colors:Complementary", "#004e98", "#0054e3", "#ffffff", inactive="#d8e4f8", active="#ffffff",
              link="#ffffcc", visited="#e0c0ff", focus="#ffffff", hover="#f8b330"),
        """[General]
ColorScheme=LunaXP
Name=Luna XP
Name[pl]=Luna XP
shadeSortColumn=false

[KDE]
contrast=4

[WM]
activeBackground=0,84,227
activeBlend=61,149,255
activeForeground=255,255,255
inactiveBackground=122,150,223
inactiveBlend=157,185,235
inactiveForeground=216,228,248
""",
    ]
    return "\n".join(parts)


if __name__ == "__main__":
    path = write(os.path.join(LOCAL, "color-schemes", "LunaXP.colors"), scheme())
    print("kolory:", path)
