#!/usr/bin/env python3
"""Składa paczki do udostępnienia (GitHub / sklep KDE) w katalogu dist/.

Uruchom:  python3 tools/release.py [wersja]      (najpierw: python3 tools/build.py)

  dist/plasma-xp-<wersja>.tar.gz        pełny instalator (install.sh + payload + źródła)
  dist/store/...                        osobne pakiety do kategorii sklepu KDE (opis w STORE.md)

Żadna paczka nie zawiera plików Microsoftu - grafiki, dźwięki i czcionki XP pobiera
dopiero instalator (xp-assets) na komputer użytkownika.
"""
import json
import os
import shutil
import sys
import tarfile
import zipfile

from xpcommon import ROOT, LOCAL

DIST = os.path.join(ROOT, "dist")
STORE = os.path.join(DIST, "store")
EXCLUDE_DIRS = {"__pycache__", "dist", ".git", "xp"}   # images/xp wypełnia dopiero xp-assets
PLASMOIDS = ["org.plasmaxp.start", "org.plasmaxp.taskbar", "org.plasmaxp.traystart", "org.plasmaxp.clock"]


def excluded(path):
    return any(part in EXCLUDE_DIRS for part in path.split(os.sep))


def add_tree(tar, src, arcname):
    for base, dirs, files in os.walk(src):
        dirs[:] = sorted(d for d in dirs if d not in EXCLUDE_DIRS)
        for f in sorted(files):
            full = os.path.join(base, f)
            tar.add(full, arcname=os.path.join(arcname, os.path.relpath(full, src)), recursive=False)


def set_auto_language(pkg_dir):
    """W paczkach ze sklepu język napisów wybiera się według języka systemu."""
    for base, _, files in os.walk(pkg_dir):
        if "strings.js" in files:
            p = os.path.join(base, "strings.js")
            with open(p, encoding="utf-8") as fh:
                lines = fh.read().splitlines(keepends=True)
            lines = ['var lang = "auto";\n' if l.startswith("var lang = ") else l for l in lines]
            with open(p, "w", encoding="utf-8") as fh:
                fh.writelines(lines)


def set_version(pkg_dir, version):
    meta = os.path.join(pkg_dir, "metadata.json")
    with open(meta, encoding="utf-8") as fh:
        data = json.load(fh)
    data["KPlugin"]["Version"] = version
    with open(meta, "w", encoding="utf-8") as fh:
        json.dump(data, fh, ensure_ascii=False, indent=4)
        fh.write("\n")


def staged(src, name, version=None):
    """Kopia pakietu w dist/.stage bez images/xp, z automatycznym językiem."""
    dst = os.path.join(DIST, ".stage", name)
    if os.path.isdir(dst):
        shutil.rmtree(dst)
    shutil.copytree(src, dst, ignore=lambda d, names: [n for n in names if n in EXCLUDE_DIRS])
    set_auto_language(dst)
    if version and os.path.exists(os.path.join(dst, "metadata.json")):
        set_version(dst, version)
    return dst


def make_plasmoid(pkg, version):
    """.plasmoid = zip z metadata.json w katalogu głównym (format widżetów Plasmy)."""
    src = staged(os.path.join(LOCAL, "plasma", "plasmoids", pkg), pkg, version)
    out = os.path.join(STORE, pkg + ".plasmoid")
    with zipfile.ZipFile(out, "w", zipfile.ZIP_DEFLATED) as z:
        for base, _, files in os.walk(src):
            for f in sorted(files):
                full = os.path.join(base, f)
                z.write(full, os.path.relpath(full, src))
    return out


def make_targz(src, arcname, out):
    with tarfile.open(out, "w:gz") as tar:
        add_tree(tar, src, arcname)
    return out


def main():
    version = sys.argv[1] if len(sys.argv) > 1 else "1.0"
    if not os.path.isdir(os.path.join(LOCAL, "plasma", "plasmoids")):
        sys.exit("brak payload/ - uruchom najpierw: python3 tools/build.py")
    if os.path.isdir(DIST):
        shutil.rmtree(DIST)
    os.makedirs(STORE)
    made = []

    # pełny instalator
    full = os.path.join(DIST, f"plasma-xp-{version}.tar.gz")
    with tarfile.open(full, "w:gz") as tar:
        top = f"plasma-xp-{version}"
        for f in ("install.sh", "uninstall.sh", "README.md", "STORE.md", "LICENSE"):
            if os.path.exists(os.path.join(ROOT, f)):
                tar.add(os.path.join(ROOT, f), arcname=os.path.join(top, f))
        for d in ("payload", "system", "src", "tools", "art"):
            if os.path.isdir(os.path.join(ROOT, d)):
                add_tree(tar, os.path.join(ROOT, d), os.path.join(top, d))
    made.append(full)

    # pakiety do sklepu KDE
    for pkg in PLASMOIDS:
        made.append(make_plasmoid(pkg, version))
    lnf = staged(os.path.join(LOCAL, "plasma", "look-and-feel", "org.plasmaxp.luna.desktop"),
                 "org.plasmaxp.luna.desktop", version)
    made.append(make_targz(lnf, "org.plasmaxp.luna.desktop", os.path.join(STORE, "Windows-XP-Luna-global-theme.tar.gz")))
    style = staged(os.path.join(LOCAL, "plasma", "desktoptheme", "LunaXP"), "LunaXP")
    made.append(make_targz(style, "LunaXP", os.path.join(STORE, "LunaXP-plasma-style.tar.gz")))
    colors = os.path.join(LOCAL, "color-schemes", "LunaXP.colors")
    shutil.copy2(colors, STORE)
    made.append(os.path.join(STORE, "LunaXP.colors"))

    shutil.rmtree(os.path.join(DIST, ".stage"))
    for m in made:
        print(f"{os.path.getsize(m) // 1024:>6} KB  {os.path.relpath(m, ROOT)}")


if __name__ == "__main__":
    main()
