# Udostępnianie Plasma XP (GitHub, sklep KDE)

## 1. Zbuduj paczki

```bash
python3 tools/build.py
python3 tools/release.py 1.1
```

W `dist/` powstają:

| Plik | Co to jest |
|---|---|
| `plasma-xp-1.1.tar.gz` | pełny instalator: `install.sh`, gotowy `payload/`, źródła, licencja |
| `store/Windows-XP-Luna-global-theme.tar.gz` | motyw globalny (kolory, styl Plasmy, układ paska XP, ekran „witaj”) |
| `store/org.plasmaxp.start.plasmoid` | widżet: przycisk i menu Start XP |
| `store/org.plasmaxp.taskbar.plasmoid` | widżet: pasek zadań XP |
| `store/org.plasmaxp.traystart.plasmoid` | widżet: lewa krawędź obszaru powiadomień |
| `store/org.plasmaxp.clock.plasmoid` | widżet: zegar XP |
| `store/LunaXP-plasma-style.tar.gz` | styl Plasmy „LunaXP” |
| `store/LunaXP.colors` | schemat kolorów „LunaXP” |

Żadna paczka nie zawiera plików Microsoftu. Oryginalne grafiki, dźwięki, kursory, tapety i czcionki
XP pobiera dopiero `install.sh` (skrypt `xp-assets`) na komputer użytkownika. Dlatego możesz je
publikować bez łamania praw autorskich. Napisy w widżetach ze sklepu same wybierają język:
po polsku w polskim systemie, w innych systemach po angielsku.

## 2. Co da się zainstalować ze sklepu, a co tylko instalatorem

Plasma 6.8 nie pozwala, żeby motyw globalny ze sklepu podmienił powłokę pulpitu ani wgrał
dekorację okien w QML. Instalator dekoracji w sklepie (`window-decorations.knsrc`) obsługuje tylko
motywy Aurorae SVG. Stąd podział:

| Element | Sklep KDE | `install.sh` |
|---|---|---|
| Menu Start z wyszukiwaniem, pasek zadań, zasobnik, zegar | tak (widżety) | tak |
| Kolory, styl Plasmy, układ paska, ekran „witaj” | tak (motyw globalny) | tak |
| Oryginalne grafiki XP na przyciskach (Start, pasek, menu) | nie, wygląd zastępczy | tak |
| Ramki okien Luna, ekran blokady XP, okno „Wyłączanie komputera” | nie | tak |
| Ikony, kursory, dźwięki, tapety i czcionki XP | nie | tak |
| Ekran logowania i rozruchu | nie | tak (sudo) |

Pełne XP daje więc tylko instalator. Wersja ze sklepu to lżejszy wariant: wygląd i układ XP,
bez oryginalnych plików Microsoftu.

## 3. Gdzie co wrzucić

### GitHub (albo GitLab, Codeberg)

Wrzuć cały katalog projektu jako repozytorium. Do „Releases” dołącz `plasma-xp-1.1.tar.gz`.
Instrukcja dla użytkowników jest w README.md (`./install.sh`).

### store.kde.org

Załóż konto na store.kde.org, potem „Add Product” w kategoriach (nazwy kategorii pochodzą z plików
`/usr/share/knsrcfiles/*.knsrc` w Plasmie 6.8):

| Plik | Kategoria w sklepie |
|---|---|
| każdy `*.plasmoid` (4 osobne produkty albo jeden z czterema plikami) | **Plasma 6 Extensions** (Widżety Plasmy 6) |
| `LunaXP-plasma-style.tar.gz` | **Plasma Theme** |
| `LunaXP.colors` | **KDE Color Scheme KDE4** |
| `Windows-XP-Luna-global-theme.tar.gz` | **Global Themes (Plasma 6)** |
| `plasma-xp-1.1.tar.gz` (pełny instalator) | jako dodatkowy plik przy motywie globalnym, z opisem „pełna wersja: rozpakuj i uruchom `./install.sh`” |

Wrzuć najpierw widżety, styl i kolory, a motyw globalny na końcu.

### Automatyczne doinstalowanie widżetów razem z motywem globalnym

Po wrzuceniu widżetów, stylu i kolorów każdy produkt dostaje numer (w adresie, np.
`https://store.kde.org/p/2212345`). Dopisz je do `src/lookandfeel/org.plasmaxp.luna.desktop/metadata.json`
jako nowy klucz obok `"KPlugin"`:

```json
"X-KPackage-Dependencies": [
    "kns://plasmoids.knsrc/api.kde-look.org/NUMER_MENU_START",
    "kns://plasmoids.knsrc/api.kde-look.org/NUMER_PASKA_ZADAN",
    "kns://plasmoids.knsrc/api.kde-look.org/NUMER_ZASOBNIKA",
    "kns://plasmoids.knsrc/api.kde-look.org/NUMER_ZEGARA",
    "kns://plasma-themes.knsrc/api.kde-look.org/NUMER_STYLU",
    "kns://colorschemes.knsrc/api.kde-look.org/NUMER_KOLOROW"
]
```

Potem przebuduj (`tools/build.py`, `tools/release.py`) i wrzuć motyw globalny. Plasma zainstaluje
zależności przed motywem (obsługuje to KPackage w KDE Frameworks 6). Jeśli jakiejś zależności nie
da się pobrać, instalacja motywu się nie uda, więc wpisz tylko numery, które naprawdę istnieją.

## 4. Zrzuty ekranu

Sklep wymaga co najmniej jednego zrzutu ekranu. Zrób je po włączeniu XP (`xp-toggle on`):
pulpit z otwartym menu Start, okno Eksploratora (Dolphin), okno „Wyłączanie komputera”. Miniatury
w *Ustawienia → Motywy globalne* pochodzą z katalogu `contents/previews/` motywu globalnego
(`art/previews/` w tym projekcie). Teraz są tam tylko podglądy ekranu blokady i ekranu „witaj”.
Dołóż tam `preview.png` i `fullscreenpreview.jpg` ze zrzutu pulpitu.

## 5. Gotowy opis do sklepu

> **Windows XP (Luna) for KDE Plasma 6**
>
> Start button and Start menu (pinned and most used programs, All Programs, type-to-search,
> pin to Start menu / taskbar / desktop), blue XP taskbar with grouped window buttons, Quick Launch,
> notification area and clock, Luna colors and Plasma style.
>
> Full version (Luna window frames, XP lock screen, Turn Off Computer dialog, original icons,
> cursors, sounds, wallpapers and fonts downloaded during installation, login and boot screen):
> download `plasma-xp-<version>.tar.gz`, unpack and run `./install.sh`. Turn it off and back on at
> any time with "Windows XP: on / off" in the application menu.
>
> Tested on KDE neon, Plasma 6.8, Wayland. Not affiliated with Microsoft. "Windows" and "Windows XP"
> are trademarks of Microsoft Corporation.
