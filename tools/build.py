#!/usr/bin/env python3
"""Buduje katalog payload/ z generatorów i źródeł w src/.

Uruchom: python3 tools/build.py   (wymaga Pythona 3 + PIL + numpy; tylko dla autora,
gotowy payload/ jest dołączony do repozytorium, więc instalator go nie potrzebuje)
"""
import glob
import os
import shutil
import subprocess
import sys

from xpcommon import ROOT, LOCAL, SYSTEM

TOOLS = os.path.dirname(os.path.abspath(__file__))
SRC = os.path.join(ROOT, "src")
ART = os.path.join(ROOT, "art")

GENERATORS = ["gen_images.py", "gen_colors.py", "gen_decoration.py", "gen_plasmatheme.py"]
OPTIONAL_GENERATORS = []  # tapety, kursory, dźwięki i ekran rozruchu to oryginały pobierane przez xp-assets

# obrazki z art/ kopiowane do poszczególnych pakietów QML
PLASMOID_IMAGES = {
    "org.plasmaxp.start": ["flag.svg", "logoff.svg", "turnoff.svg", "allprograms.svg", "user.svg"],
}


def run_generators(skip_slow):
    gens = GENERATORS + ([] if skip_slow else OPTIONAL_GENERATORS)
    for g in gens:
        path = os.path.join(TOOLS, g)
        if not os.path.exists(path):
            continue
        print(f"== {g}")
        subprocess.run([sys.executable, path], cwd=TOOLS, check=True)


def copytree(src, dst):
    if os.path.isdir(dst):
        shutil.rmtree(dst)
    shutil.copytree(src, dst)


def build_qml_packages():
    strings = os.path.join(SRC, "shared", "strings.js")
    # plazmoidy
    for pkg in sorted(glob.glob(os.path.join(SRC, "plasmoids", "*"))):
        name = os.path.basename(pkg)
        dst = os.path.join(LOCAL, "plasma", "plasmoids", name)
        copytree(pkg, dst)
        os.makedirs(os.path.join(dst, "contents", "code"), exist_ok=True)
        shutil.copy(strings, os.path.join(dst, "contents", "code", "strings.js"))
        for img in PLASMOID_IMAGES.get(name, []):
            os.makedirs(os.path.join(dst, "contents", "images"), exist_ok=True)
            shutil.copy(os.path.join(ART, img), os.path.join(dst, "contents", "images", img))
        print("plazmoid:", name)
    # powłoka, wygląd i motywy ekranów (jeśli istnieją)
    simple = [
        ("shell", os.path.join(LOCAL, "plasma", "shells")),
        ("lookandfeel", os.path.join(LOCAL, "plasma", "look-and-feel")),
        ("wallpaper", os.path.join(LOCAL, "plasma", "wallpapers")),
    ]
    for sub, dest_root in simple:
        for pkg in sorted(glob.glob(os.path.join(SRC, sub, "*"))):
            dst = os.path.join(dest_root, os.path.basename(pkg))
            copytree(pkg, dst)
            if sub == "wallpaper":
                os.makedirs(os.path.join(dst, "contents", "code"), exist_ok=True)
            for codedir in glob.glob(os.path.join(dst, "contents", "*", "code")) + glob.glob(os.path.join(dst, "contents", "code")):
                shutil.copy(strings, os.path.join(codedir, "strings.js"))
            print(sub + ":", os.path.basename(pkg))
    for pkg in sorted(glob.glob(os.path.join(SRC, "sddm", "*"))):
        dst = os.path.join(SYSTEM, "sddm", "themes", os.path.basename(pkg))
        copytree(pkg, dst)
        shutil.copy(strings, os.path.join(dst, "strings.js"))
        print("sddm:", os.path.basename(pkg))

    # wspólne komponenty QML (tło ekranu powitalnego itd.)
    shared_qml = glob.glob(os.path.join(SRC, "shared", "qml", "*.qml"))
    targets = glob.glob(os.path.join(LOCAL, "plasma", "look-and-feel", "*", "contents", "splash")) + \
        glob.glob(os.path.join(LOCAL, "plasma", "shells", "*", "contents", "lockscreen")) + \
        glob.glob(os.path.join(LOCAL, "plasma", "shells", "*", "contents", "logout")) + \
        glob.glob(os.path.join(LOCAL, "plasma", "wallpapers", "*", "contents", "ui")) + \
        glob.glob(os.path.join(SYSTEM, "sddm", "themes", "*"))
    for t in targets:
        for q in shared_qml:
            shutil.copy(q, t)
    # obrazki wspólne dla ekranów
    for t in targets:
        img = os.path.join(t, "images")
        os.makedirs(img, exist_ok=True)
        for name in ("flag.svg", "flag-noshadow.svg", "turnoff.svg", "standby.svg", "restart.svg",
                     "logoff.svg", "switchuser.svg", "user.svg"):
            shutil.copy(os.path.join(ART, name), img)


def build_misc():
    shared = os.path.join(SRC, "shared")
    # podglądy w Ustawieniach systemowych
    prev = os.path.join(ART, "previews")
    for lnf in glob.glob(os.path.join(LOCAL, "plasma", "look-and-feel", "*", "contents")):
        os.makedirs(os.path.join(lnf, "previews"), exist_ok=True)
        for f in glob.glob(os.path.join(prev, "*")):
            shutil.copy(f, os.path.join(lnf, "previews"))
    # wspólny układ paska zadań: powłoka XP + pakiet wyglądu (dla obu nazw powłok)
    layout = os.path.join(shared, "layout.js")
    shell = os.path.join(LOCAL, "plasma", "shells", "org.plasmaxp.desktop", "contents")
    if os.path.isdir(shell):
        shutil.copy(layout, os.path.join(shell, "layout.js"))
    for lnf in glob.glob(os.path.join(LOCAL, "plasma", "look-and-feel", "*", "contents")):
        os.makedirs(os.path.join(lnf, "layouts"), exist_ok=True)
        for name in ("org.plasmaxp.desktop-layout.js", "org.kde.plasma.desktop-layout.js"):
            shutil.copy(layout, os.path.join(lnf, "layouts", name))
    # skrypty KWin (Win+M: minimalizuj wszystko)
    for pkg in sorted(glob.glob(os.path.join(SRC, "kwin", "scripts", "*"))):
        copytree(pkg, os.path.join(LOCAL, "kwin", "scripts", os.path.basename(pkg)))
        print("skrypt KWin:", os.path.basename(pkg))
    # skrypty, skróty .desktop, profil Konsoli
    copytree(os.path.join(SRC, "bin"), os.path.join(ROOT, "payload", "bin"))
    for f in glob.glob(os.path.join(ROOT, "payload", "bin", "*")):
        os.chmod(f, 0o755)
    copytree(os.path.join(SRC, "applications"), os.path.join(LOCAL, "applications"))
    kon = os.path.join(LOCAL, "konsole")
    os.makedirs(kon, exist_ok=True)
    for f in ("XP-Cmd.profile", "XP-Cmd.colorscheme"):
        shutil.copy(os.path.join(SRC, "konsole", f), os.path.join(kon, f))
    xpdata = os.path.join(LOCAL, "plasma-xp")
    os.makedirs(xpdata, exist_ok=True)
    shutil.copy(os.path.join(SRC, "konsole", "cmdrc"), os.path.join(xpdata, "cmdrc"))
    shutil.copy(os.path.join(ART, "user.png"), os.path.join(xpdata, "user.png"))


def main():
    skip_slow = "--fast" in sys.argv
    run_generators(skip_slow)
    build_qml_packages()
    build_misc()
    print("gotowe:", os.path.join(ROOT, "payload"))


if __name__ == "__main__":
    main()
