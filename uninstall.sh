#!/usr/bin/env bash
# =============================================================================
#  Plasma XP - odinstalowanie. Przywraca ustawienia sprzed pierwszej instalacji.
#  Użycie:  ./uninstall.sh            (wszystko, zapyta o sudo dla części systemowej)
#           ./uninstall.sh --no-system
# =============================================================================
set -uo pipefail

HERE="$(cd "$(dirname "$(readlink -f "$0")")" && pwd)"
DATA="${XDG_DATA_HOME:-$HOME/.local/share}"
CONF="${XDG_CONFIG_HOME:-$HOME/.config}"
STATE="$DATA/plasma-xp"
BACKUP="$STATE/backup"
DO_SYSTEM=1
[ "${1:-}" = "--no-system" ] && DO_SYSTEM=0

c_blue=$'\e[1;34m'; c_green=$'\e[1;32m'; c_yellow=$'\e[1;33m'; c_off=$'\e[0m'
step() { printf '\n%s==>%s %s\n' "$c_blue" "$c_off" "$*"; }
ok()   { printf '    %s✓%s %s\n' "$c_green" "$c_off" "$*"; }
warn() { printf '    %s!%s %s\n' "$c_yellow" "$c_off" "$*"; }

[ -d "$STATE" ] || { echo "Plasma XP nie jest zainstalowana (brak $STATE)."; exit 0; }

step "Przywracanie ustawień"
BIN="$HOME/.local/bin"
if [ "$(kreadconfig6 --file plasmashellrc --group Shell --key ShellPackage)" != org.plasmaxp.desktop ] && [ -d "$STATE/profiles" ]; then
    ok "wygląd XP był już wyłączony (xp-toggle) - zostawiam Twoje obecne ustawienia"
elif [ -x "$BIN/xp-toggle" ] && XP_TOGGLE_QUIET=1 "$BIN/xp-toggle" off >/dev/null; then
    ok "ustawienia zwykłej Plasmy"
elif [ -f "$BACKUP/.complete" ]; then
    (cd "$BACKUP/config" && find . -type f -print0) | while IFS= read -r -d '' f; do
        mkdir -p "$CONF/$(dirname "$f")"
        cp -a "$BACKUP/config/$f" "$CONF/$f"
    done
    # pliki, których wcześniej nie było - usuń
    while IFS= read -r f; do
        [ -n "$f" ] && rm -f "$CONF/$f"
    done < "$BACKUP/missing"
    if [ -f "$BACKUP/gtkrc-2.0.home" ]; then cp -a "$BACKUP/gtkrc-2.0.home" "$HOME/.gtkrc-2.0"; fi
    ok "ustawienia sprzed instalacji"
else
    warn "brak kopii zapasowej - przywracam tylko powłokę Plasmy"
    kwriteconfig6 --file plasmashellrc --group Shell --key ShellPackage --delete
fi

step "Usuwanie plików Plasma XP"
qdbus6 org.kde.KWin /Scripting org.kde.kwin.Scripting.unloadScript plasmaxp-minimizeall >/dev/null 2>&1
kwriteconfig6 --file kwinrc --group Plugins --key plasmaxp-minimizeallEnabled --delete
# skróty Win+M / Win+Shift+M z listy skrótów KDE
for a in "PlasmaXP Minimize All" "PlasmaXP Undo Minimize All"; do
    qdbus6 org.kde.kglobalaccel /kglobalaccel org.kde.KGlobalAccel.unregister kwin "$a" >/dev/null 2>&1
done
# ustawienia paneli powłoki XP w plasmashellrc ([PlasmaViews][Panel N] z shell=org.plasmaxp.desktop)
if [ -f "$CONF/plasmashellrc" ] && command -v python3 >/dev/null; then
    python3 - "$CONF/plasmashellrc" <<'PY'
import re, sys
path = sys.argv[1]
lines = open(path, encoding="utf-8").read().split("\n")
sections, cur = [], ["", []]
for ln in lines:
    if ln.startswith("["):
        sections.append(cur)
        cur = [ln, []]
    cur[1].append(ln)
sections.append(cur)
xp = set()
for head, body in sections:
    m = re.fullmatch(r"\[PlasmaViews\]\[(Panel \d+)\]", head)
    if m and "shell=org.plasmaxp.desktop" in body:
        xp.add(m.group(1))
def is_xp(head):
    m = re.match(r"\[PlasmaViews\]\[(Panel \d+)\]", head)
    return bool(m and m.group(1) in xp)
out = [ln for head, body in sections if not is_xp(head) for ln in body]
text = re.sub(r"\n{3,}", "\n\n", "\n".join(out))
open(path, "w", encoding="utf-8").write(text)
PY
fi
if [ -f "$STATE/manifest" ]; then
    while IFS= read -r f; do
        case "$f" in "$HOME"/*) rm -f "$f" ;; esac
    done < "$STATE/manifest"
fi
if [ -f "$STATE/dirs" ]; then
    while IFS= read -r d; do
        case "$d" in "$HOME"/*) rm -rf "$d" ;; esac
    done < "$STATE/dirs"
fi
if [ -f "$STATE/desktop-icons" ]; then
    while IFS= read -r f; do
        case "$f" in "$HOME"/*) rm -f "$f" ;; esac
    done < "$STATE/desktop-icons"
fi
for d in plasma/plasmoids/org.plasmaxp.start plasma/plasmoids/org.plasmaxp.taskbar plasma/plasmoids/org.plasmaxp.clock \
         plasma/plasmoids/org.plasmaxp.traystart plasma/shells/org.plasmaxp.desktop \
         plasma/look-and-feel/org.plasmaxp.luna.desktop plasma/desktoptheme/LunaXP plasma/desktoptheme/LunaXPDark plasma/wallpapers/org.plasmaxp.welcome \
         kwin/decorations/kwin4_decoration_qml_luna kwin/scripts/plasmaxp-minimizeall wallpapers/Bliss-XP wallpapers/Azul-XP wallpapers/Luna-XP \
         icons/XP-Cursors icons/XP-Luna icons/Luna-XP icons/Windows-XP "wallpapers/Windows XP" sounds/WindowsXP fonts/plasma-xp "themes/Windows XP Luna"; do
    rm -rf "${DATA:?}/$d"
done
rm -f "$CONF/plasma-org.plasmaxp.desktop-appletsrc" "$DATA/color-schemes/LunaXP.colors" "$DATA/color-schemes/ZuneXP.colors" "$DATA/color-schemes/LunaXPDark.colors" "$DATA/color-schemes/ZuneXPDark.colors"
rm -f "$CONF/autostart/plasmaxp-check.desktop" "$CONF/autostart/plasmaxp-startup-sound.desktop" "$CONF/plasma-workspace/shutdown/plasmaxp-logoff-sound.sh"
fc-cache -f >/dev/null 2>&1
ok "usunięto"

if [ "$DO_SYSTEM" = 1 ] && { [ -d /var/lib/plasma-xp ] || [ -f /etc/sddm.conf.d/zz-plasma-xp.conf ] || [ -f /etc/plasmalogin.conf.d/zz-plasma-xp.conf ]; }; then
    step "Część systemowa (ekran logowania i rozruchu) - wymaga sudo"
    sudo bash "$HERE/system/uninstall-system.sh" || warn "nie udało się usunąć części systemowej"
fi

# KWin potrafi zostawić na ekranie "ducha" zamkniętego panelu po restarcie plasmashell -
# przeładowanie efektów animujących zamykanie okien usuwa takie pozostałości.
kwin_clear_ghosts() {
    local e loaded
    loaded="$(qdbus6 org.kde.KWin /Effects org.kde.kwin.Effects.loadedEffects 2>/dev/null)"
    for e in scale fade glide squash slidingpopups fadingpopups fullscreen maximize dialogparent frozenapp \
             windowaperture login logout sessionquit; do
        if grep -qx "$e" <<< "$loaded"; then
            qdbus6 org.kde.KWin /Effects org.kde.kwin.Effects.unloadEffect "$e" >/dev/null 2>&1
        fi
    done
    qdbus6 org.kde.KWin /KWin reconfigure >/dev/null 2>&1
}

step "Przeładowanie pulpitu"
command -v kbuildsycoca6 >/dev/null && kbuildsycoca6 >/dev/null 2>&1
qdbus6 org.kde.KWin /KWin reconfigure >/dev/null 2>&1
if systemctl --user is-active --quiet plasma-plasmashell.service; then
    systemctl --user restart plasma-plasmashell.service
else
    (kquitapp6 plasmashell >/dev/null 2>&1; sleep 1; setsid -f plasmashell >/dev/null 2>&1) || true
fi
sleep 4
kwin_clear_ghosts
rm -rf "$STATE"
# Wygląd programów GTK wraca przy następnym logowaniu (skrypt w plasma-workspace/env sam się
# potem usuwa). Bez zaległej zmiany skrypt nie jest potrzebny.
[ -d "$DATA/plasma-xp-gtk-pending" ] || rm -f "$CONF/plasma-workspace/env/plasmaxp-gtk.sh"
ok "gotowe - wyloguj się i zaloguj ponownie, aby wszystko (także programy GTK) wróciło do poprzedniego wyglądu"
