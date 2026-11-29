#!/usr/bin/env python3
"""Plasma XP - przegląd ikon używanych w systemie.

Zbiera nazwy ikon, których używają zainstalowane programy (pliki .desktop, powiadomienia,
aplety i moduły Plasmy, pliki QML i napisy w programach KDE), i sprawdza, skąd obecny motyw
ikon je weźmie: z ikon XP, z zapasowego Breeze, z hicolor/pixmaps, czy wcale.

Wyszukiwanie jak w KIconLoader (kiconthemes, kiconloader.cpp: addBaseThemes, findMatchingIcon):
motywy w kolejności dziedziczenia (najpierw w głąb, hicolor na końcu), w każdym motywie nazwa
skracana od końca po myślnikach, a "-symbolic" sprawdzane także bez przyrostka.

Użycie:  icon_audit.py [--theme NAZWA] [--app PROGRAM ...] [--verify N]
"""
import argparse
import configparser
import json
import os
import random
import re
import subprocess
import sys
from collections import Counter, defaultdict
from pathlib import Path

HOME = Path.home()
DATA_DIRS = [Path(os.environ.get("XDG_DATA_HOME", HOME / ".local/share"))] + [
    Path(p) for p in os.environ.get("XDG_DATA_DIRS", "/usr/local/share:/usr/share").split(":") if p]
for extra in (Path("/var/lib/flatpak/exports/share"), HOME / ".local/share/flatpak/exports/share"):
    if extra not in DATA_DIRS:
        DATA_DIRS.append(extra)
EXTS = (".png", ".svg", ".svgz", ".xpm")
XP_THEMES = {"Luna-XP", "Windows-XP", "XP-Luna"}
NAME_RE = re.compile(r"^[a-z0-9][a-z0-9_.+-]{1,80}$")
VALID_CONTEXTS = {"", "Devices", "MimeTypes", "Applications", "Actions", "Animations", "Categories", "Emblems",
                  "Emotes", "International", "Places", "Status"}


# ------------------------------------------------------------------ motywy
class Theme:
    def __init__(self, name):
        self.name = name
        self.dirs = [d / "icons" / name for d in DATA_DIRS if (d / "icons" / name / "index.theme").exists()]
        self.inherits = []
        self.files = {}
        if not self.dirs:
            return
        cp = configparser.ConfigParser(interpolation=None, strict=False)
        cp.optionxform = str
        cp.read(self.dirs[0] / "index.theme", encoding="utf-8")
        sec = cp["Icon Theme"] if cp.has_section("Icon Theme") else {}
        self.inherits = [x.strip() for x in sec.get("Inherits", "").split(",") if x.strip()]
        subdirs = [x.strip() for x in (sec.get("Directories", "") + "," + sec.get("ScaledDirectories", "")).split(",")
                   if x.strip()]
        # KIconThemeDir: katalog bez rozmiaru albo z nieznanym Context/Type jest pomijany
        subdirs = [d for d in subdirs if cp.has_section(d) and cp[d].get("Size", "0").strip() not in ("", "0")
                   and cp[d].get("Context", "").strip() in VALID_CONTEXTS
                   and cp[d].get("Type", "Threshold").strip() in ("Fixed", "Scalable", "Threshold")]
        for base in self.dirs:
            for sub in subdirs:
                d = base / sub
                if not d.is_dir():
                    continue
                for f in d.iterdir():
                    if f.suffix in EXTS and (f.exists() or f.is_symlink()):
                        if f.exists():   # zepsute dowiązania KIconLoader pomija
                            self.files.setdefault(f.stem, str(f))

    @property
    def valid(self):
        return bool(self.dirs)


def theme_chain(root):
    """Kolejność jak KIconLoaderPrivate::addBaseThemes: korzeń, dziedziczone w głąb (bez hicolor),
    motyw zapasowy (breeze), na końcu hicolor."""
    chain, seen = [], set()

    def add(name):
        if name in seen:
            return
        t = Theme(name)
        if not t.valid:
            return
        seen.add(name)
        chain.append(t)
        for inh in t.inherits:
            if inh != "hicolor":
                add(inh)
    add(root)
    add("breeze")
    add("hicolor")
    return chain


MEDIA = {"text", "application", "image", "audio", "inode", "video", "message", "model", "multipart",
         "x-content", "x-epoc"}


def resolve(chain, name):
    """(motyw, znaleziona nazwa, ścieżka) albo None - kopia KIconLoaderPrivate::findMatchingIcon."""
    generic = name.endswith("-x-generic")
    symbolic = name.endswith("-symbolic")
    for t in chain:
        cur = name
        while cur:
            if cur in t.files:
                return t.name, cur, t.files[cur]
            if generic:
                break
            if symbolic:
                cur = cur[:-len("-symbolic")]
                if cur in t.files:
                    return t.name, cur, t.files[cur]
            i = cur.rfind("-")
            if i > 1:
                cur = cur[:i]
                if cur.endswith("-x"):
                    cur = cur[:-2]
                if symbolic:
                    cur += "-symbolic"
            else:
                if cur in MEDIA:
                    cur += "-x-generic"
                    generic = True
                else:
                    cur = ""
    for d in DATA_DIRS:
        for ext in EXTS:
            p = d / "pixmaps" / (name + ext)
            if p.exists():
                return "pixmaps", name, str(p)
    return None


# ------------------------------------------------------------------ nazwy ikon w systemie
def known_names():
    names = set()
    for d in DATA_DIRS:
        icons = d / "icons"
        if icons.is_dir():
            for f in icons.glob("*/**/*"):
                if f.suffix in EXTS:
                    names.add(f.stem)
        pix = d / "pixmaps"
        if pix.is_dir():
            names.update(f.stem for f in pix.iterdir() if f.suffix in EXTS)
    return names


def desktop_icons(refs):
    places = []
    for d in DATA_DIRS:
        places += [(d / "applications", "programy (.desktop)"), (d / "kservices6", "usługi KDE")]
    places += [(Path("/etc/xdg/autostart"), "autostart"), (HOME / ".config/autostart", "autostart"),
               (Path("/var/lib/snapd/desktop/applications"), "programy snap")]
    for d, label in places:
        if not d.is_dir():
            continue
        for f in d.rglob("*.desktop"):
            try:
                text = f.read_text(encoding="utf-8", errors="replace")
            except OSError:
                continue
            m = re.search(r"^Icon=(.+)$", text, re.M)
            if not m:
                continue
            icon = m.group(1).strip()
            if "/" in icon:
                continue
            kind = "Ustawienia systemowe (moduły)" if f.name.startswith("kcm_") or "X-KDE-KCM" in text else label
            refs[icon].add((kind, f.stem))


def notify_icons(refs):
    for d in DATA_DIRS:
        nd = d / "knotifications6"
        if nd.is_dir():
            for f in nd.glob("*.notifyrc"):
                text = f.read_text(encoding="utf-8", errors="replace")
                for m in re.finditer(r"^IconName=(.+)$", text, re.M):
                    refs[m.group(1).strip()].add(("powiadomienia", f.stem))


def plasma_metadata(refs):
    for d in DATA_DIRS:
        pd = d / "plasma"
        if not pd.is_dir():
            continue
        for f in pd.glob("*/*/metadata.json"):
            try:
                icon = json.loads(f.read_text(encoding="utf-8")).get("KPlugin", {}).get("Icon", "")
            except (OSError, ValueError):
                continue
            if icon and "/" not in icon:
                refs[icon].add(("aplety i dodatki Plasmy", f.parent.name))


def kcm_icons(refs):
    """Ikony modułów Ustawień systemowych i Centrum informacji: pole "Icon" w metadanych wtyczek
    (CBOR w sekcji QTMETADATA plików plasma/kcms/**.so)."""
    for so in Path("/usr/lib/x86_64-linux-gnu/qt6/plugins/plasma/kcms").rglob("*.so"):
        try:
            data = so.read_bytes()
        except OSError:
            continue
        start = data.find(b"QTMETADATA")
        j = data.find(b"\x64Icon", start if start >= 0 else 0)
        if j < 0:
            continue
        b = data[j + 5]
        if b >> 5 != 3:
            continue
        n, k = b & 0x1f, j + 6
        if n == 24:
            n, k = data[k], k + 1
        icon = data[k:k + n].decode("utf-8", "replace")
        if icon and "/" not in icon:
            refs[icon].add(("Ustawienia systemowe (moduły)", so.stem))


ASCII_RE = re.compile(rb"[a-z0-9][a-z0-9_.+-]{2,80}")
UTF16_RE = re.compile(rb"(?:[a-z0-9_.+-]\x00){3,81}")


def strings_in(path):
    try:
        data = path.read_bytes()
    except OSError:
        return set()
    out = {m.group().decode() for m in ASCII_RE.finditer(data)}
    out |= {m.group().decode("utf-16-le") for m in UTF16_RE.finditer(data)}
    return out


def code_icons(refs, universe):
    """Nazwy ikon w plikach QML/JS i w programach KDE (ELF). Napisy, które nie są nazwą żadnej
    ikony w systemie, są pomijane (to zwykły tekst)."""
    lib = Path("/usr/lib/x86_64-linux-gnu")
    targets = []
    for d in (Path("/usr/bin"), lib / "libexec", lib / "libexec/kf6"):
        if d.is_dir():
            targets += [(f, f.name) for f in d.iterdir() if f.is_file()]
    for pat in ("libKF6*.so.*", "libplasma*.so.*", "libkworkspace*.so.*", "libtaskmanager*.so.*",
                "libkwin*.so.*", "libnotificationmanager*.so.*", "libPlasma*.so.*"):
        targets += [(f, f.name.split(".so")[0]) for f in lib.glob(pat) if f.is_file() and not f.is_symlink()]
    for d in (lib / "qt6/plugins", lib / "qt6/qml"):
        if d.is_dir():
            targets += [(f, f.relative_to(d).parts[0] + "/" + f.stem) for f in d.rglob("*")
                        if f.is_file() and f.suffix in (".so", ".qml", ".js")]
    for d in DATA_DIRS:
        for sub in ("plasma", "kwin"):
            if (d / sub).is_dir():
                targets += [(f, sub + ":" + f.parts[-3] if len(f.parts) > 3 else f.name) for f in (d / sub).rglob("*")
                            if f.is_file() and f.suffix in (".qml", ".js")]
    for f, label in targets:
        if f.suffix not in (".qml", ".js"):
            try:
                with open(f, "rb") as fh:
                    head = fh.read(4)
                if head != b"\x7fELF":
                    continue
                if f.stat().st_size > 80_000_000:
                    continue
            except OSError:
                continue
        for s in strings_in(f):
            base = s[:-len("-symbolic")] if s.endswith("-symbolic") else s
            if (s in universe or base in universe) and NAME_RE.match(s) and not s.isdigit():
                refs[s].add(("kod programów KDE", label))


# ------------------------------------------------------------------ raport
CONTEXT_DIRS = {"actions", "apps", "applets", "categories", "devices", "emblems", "emotes", "mimetypes", "places",
                "status", "preferences", "animations", "notifications", "ui", "panel", "legacy", "symbolic"}


def context_of(path):
    for part in reversed(Path(path).parts[:-1]):
        if part in CONTEXT_DIRS:
            return part
    return "?"


def classify(chain_xp, chain_ref, name):
    r = resolve(chain_xp, name)
    ref = resolve(chain_ref, name)
    if r is None:
        return ("brak w obu" if ref is None else "BRAK (jest w Breeze)"), r, ref
    theme, found, path = r
    want = name[:-len("-symbolic")] if name.endswith("-symbolic") else name
    if "/Luna-XP/breeze/" in path:
        return "Breeze (zapasowe)", r, ref
    if theme in XP_THEMES:
        if found in (name, want, want + "-symbolic"):
            return "XP", r, ref
        return "XP przez skrót nazwy", r, ref
    if theme.startswith("breeze"):
        return "Breeze (zapasowe)", r, ref
    return "hicolor/inne", r, ref


def main():
    ap = argparse.ArgumentParser()
    cur = subprocess.run(["kreadconfig6", "--file", "kdeglobals", "--group", "Icons", "--key", "Theme"],
                         capture_output=True, text=True).stdout.strip() or "breeze"
    ap.add_argument("--theme", default=cur)
    ap.add_argument("--app", action="append", default=[], help="pokaż ikony jednego programu (np. spectacle)")
    ap.add_argument("--verify", type=int, default=0, help="porównaj N losowych nazw z kiconfinder6")
    ap.add_argument("--list", default="", help="wypisz wszystkie nazwy danej kategorii")
    args = ap.parse_args()

    chain = theme_chain(args.theme)
    ref_chain = theme_chain("breeze")
    print(f"Motyw: {args.theme}  łańcuch: {' > '.join(t.name for t in chain)}")

    universe = known_names()
    refs = defaultdict(set)
    desktop_icons(refs)
    notify_icons(refs)
    plasma_metadata(refs)
    kcm_icons(refs)
    code_icons(refs, universe)
    names = sorted(refs)
    print(f"Nazwy ikon używane w systemie: {len(names)}\n")

    by_kind = defaultdict(list)
    per_source = defaultdict(Counter)
    detail = {}
    for n in names:
        kind, r, ref = classify(chain, ref_chain, n)
        detail[n] = (kind, r, ref)
        by_kind[kind].append(n)
        for src, _ in refs[n]:
            per_source[src][kind] += 1

    kinds = ["XP", "XP przez skrót nazwy", "Breeze (zapasowe)", "hicolor/inne", "BRAK (jest w Breeze)", "brak w obu"]
    print(f"{'miejsce':34}" + "".join(f"{k[:14]:>16}" for k in kinds))
    for src in sorted(per_source):
        print(f"{src:34}" + "".join(f"{per_source[src][k]:>16}" for k in kinds))
    print(f"{'RAZEM':34}" + "".join(f"{len(by_kind[k]):>16}" for k in kinds))

    missing = by_kind["BRAK (jest w Breeze)"]
    print(f"\nBrakujące tylko w motywie XP (Breeze je ma): {len(missing)}")
    for n in missing[:40]:
        print("  ", n, "<-", ", ".join(sorted({s for s, _ in refs[n]})))

    # ikona XP o krótszej nazwie zajmuje miejsce dokładnej ikony Breeze (KIconLoader skraca nazwę
    # w każdym motywie po kolei); inny kontekst (np. typ pliku "draw" dla narzędzia "draw-text")
    # zwykle znaczy, że ikona nie pasuje znaczeniem
    collapse = defaultdict(list)
    for n in by_kind["XP przez skrót nazwy"]:
        r, ref = detail[n][1], detail[n][2]
        if ref and ref[1] in (n, n.removesuffix("-symbolic")):
            collapse[(r[0], r[1], context_of(r[2]))].append((n, context_of(ref[2])))
    print(f"\nIkony XP dobrane przez skrócenie nazwy, choć Breeze ma dokładną: {sum(len(v) for v in collapse.values())}")
    for (theme, base, ctx), lst in sorted(collapse.items(), key=lambda kv: -len(kv[1]))[:40]:
        other = Counter(c for _, c in lst if c != ctx)
        print(f"  {theme}:{base} [{ctx}] <- {len(lst)} (inny kontekst: {sum(other.values())}) "
              f"np. {', '.join(n for n, _ in lst[:5])}")

    for app in args.app:
        mine = sorted(n for n in names if any(app in label for _, label in refs[n]))
        print(f"\nIkony programu '{app}': {len(mine)}")
        for n in mine:
            kind, r, _ = detail[n]
            print(f"  {n:40} {kind:24} {r[2] if r else '-'}")

    if args.list:
        for n in by_kind.get(args.list, []):
            kind, r, ref = detail[n]
            print(f"  {n:44} -> {r[0] + ':' + r[1] if r else '-':40} (Breeze: {ref[1] if ref else '-'})")

    if args.verify:
        sample = random.Random(1).sample(names, min(args.verify, len(names)))
        bad = 0
        for n in sample:
            out = subprocess.run(["kiconfinder6", n], capture_output=True, text=True).stdout.strip()
            r = resolve(chain, n)
            mine = r[2] if r else ""
            # ten sam motyw i ta sama nazwa pliku (rozmiar może się różnić)
            same = (Path(out).stem == Path(mine).stem and (("/" + r[0] + "/") in out if r else not out)) \
                if out or mine else True
            if not same:
                bad += 1
                print(f"  różnica: {n}: kiconfinder6={out or '-'}  audyt={mine or '-'}")
        print(f"\nZgodność z kiconfinder6: {len(sample) - bad}/{len(sample)}")


if __name__ == "__main__":
    sys.exit(main())
