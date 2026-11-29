# Plasma XP

**Plasma XP robi z pulpitu KDE Plasma 6 na Linuksie Windows XP.** Chodzi nie tylko o wygląd, ale też
o to, jak się go używa: zielony przycisk start i menu Start jak w XP, pasek zadań, zegar w zasobniku,
ekran logowania, okno „Wyłącz komputer”, dźwięki i tapeta Bliss. Jednym kliknięciem wyłączasz XP
i wraca Twój zwykły pulpit.

> Claude AI slop, vibecoded 100% for fun.

## Czym to się różni od motywów „Windows XP” ze sklepu KDE

- **Motyw ze sklepu zmienia tylko kolory, ikony i ramki okien.** Pasek zadań, menu, ekran logowania
  i blokady zostają z Plasmy, bo zwykły motyw nie może ich podmienić. W Plasma XP te części są napisane
  od nowa, na wzór XP: menu Start z „Wszystkimi programami”, wyszukiwaniem i przypinaniem, pasek zadań
  grupujący okna jak w XP (z Kaskadowo, Sąsiadująco i Win+M), zegar z kalendarzem, ekran powitalny przy
  logowaniu, ekran blokady i okna wyłączania komputera.
- **Oryginalne grafiki, ikony, kursory, dźwięki i czcionki z Windows XP**, a nie przerysowane podróbki.
  Pobiera je instalator, w repozytorium ich nie ma.
- **Włączasz i wyłączasz bez odinstalowania.** XP i zwykła Plasma mają osobno zapamiętane ustawienia,
  więc po wyłączeniu XP wraca dokładnie Twój pulpit.

## Jak to działa w skrócie

Instalator kopiuje do Twojego katalogu domowego własny pulpit Plasmy z panelem XP, elementy paska
(start, pasek zadań, zasobnik, zegar), ramki okien, kolory i ekrany. Oryginalne zasoby XP pobiera
z projektu [xfce-winxp-tc](https://github.com/rozniak/xfce-winxp-tc) (ok. 115 MB). Przełącznik
„Windows XP: włącz / wyłącz” zapisuje bieżące ustawienia i wczytuje ustawienia drugiego trybu.
Z hasłem sudo (można pominąć) zmienia też ekran logowania (na SDDM z motywem XP) i ekran rozruchu.
`./uninstall.sh` cofa wszystko.

## Wymagania

- KDE Plasma 6 na Waylandzie. Sprawdzane na KDE neon z Plasmą 6.8. X11 i inne dystrybucje są niesprawdzone.
- Internet podczas instalacji (ok. 115 MB do pobrania).
- sudo tylko do ekranu logowania i rozruchu (bez nich: `./install.sh --no-system`).
- Python 3 i curl (w KDE neon i Ubuntu są od razu).

## Co dokładnie się zmienia

| Element | Co dostajesz |
|---|---|
| Rozruch | ekran Plymouth: czarne tło, falująca flaga, trzy niebieskie bloczki w ramce |
| Logowanie | ekran powitalny XP w SDDM: kafelki kont, pole hasła z zieloną strzałką, dymek przy błędnym haśle i włączonym Caps Lock, „Wyłącz komputer” |
| Po zalogowaniu | niebiesko-pomarańczowy ekran „witaj” |
| Pasek zadań | zielony przycisk **start**, Szybkie uruchamianie, niebieskie przyciski okien (grupowanie jak w XP, miganie, strzałki ▲▼ przy nadmiarze okien, Kaskadowo / Sąsiadująco, Win+M), jasnoniebieski obszar powiadomień z zegarem (kliknięcie: kalendarz z sekundami, weekendami i świętami) |
| Menu Start | nagłówek z obrazem konta, Internet / Poczta, najczęściej używane programy, „Wszystkie programy” z menu kaskadowymi, wyszukiwanie po wpisaniu tekstu, niebieska prawa kolumna (Moje dokumenty, Mój komputer, Panel sterowania, Uruchom…), Wyloguj / Wyłącz komputer |
| Okna | dekoracja Luna w QML: gradientowy pasek tytułu, zaokrąglone rogi, Trebuchet MS z cieniem, przyciski minimalizuj/maksymalizuj/zamknij |
| Kolory i czcionki | schemat Luna (#ECE9D8, zaznaczenie #316AC5, żółte podpowiedzi), Tahoma 8 pt, tytuły Trebuchet MS |
| Wyłączanie | okna „Wyłączanie komputera” (Stan wstrzymania / Wyłącz / Uruchom ponownie, Shift = Hibernacja) i „Wylogowywanie”, z przygaszeniem ekranu |
| Blokada (Win+L) | ekran powitalny XP z logo, kafelkiem użytkownika i dymkiem przy błędnym haśle |
| Reszta | oryginalne tapety (Bliss, Azul, Autumn i 17 innych), kursory, dźwięki, ikony Luna i czcionki z Windows XP, motyw GTK, „Wiersz polecenia”, okno „Uruchamianie” rozumiejące `notepad`, `calc`, `cmd`, `taskmgr`… |

## Instalacja

Pobierz `plasma-xp-<wersja>.tar.gz` z [Releases](https://github.com/Murzynejtor44/plasma-xp/releases)
i rozpakuj albo sklonuj repozytorium:

```bash
git clone https://github.com/Murzynejtor44/plasma-xp.git
```

Potem:

```bash
cd plasma-xp
./install.sh
```

Instalator pyta o język (polski albo angielski) i potem o hasło `sudo`. Hasło jest potrzebne tylko
do ekranu logowania, ekranu rozruchu i opcjonalnych programów (Pasjans, Saper, Paint, KWrite).
Po instalacji **wyloguj się i zaloguj ponownie**.

Opcje:

| Opcja | Działanie |
|---|---|
| `--no-system` | tylko część użytkownika, bez sudo (bez SDDM i Plymouth) |
| `--system-only` | tylko część systemowa |
| `--lang en` | angielskie napisy |
| `--yes` | bez pytań (domyślne odpowiedzi) |
| `--no-apps` | nie proponuj doinstalowania Pasjansa, Sapera itd. |

Instalator potrzebuje internetu. Pobiera gotowe pliki (nic nie jest generowane):

- **oryginalne zasoby Windows XP** z projektu [rozniak/xfce-winxp-tc](https://github.com/rozniak/xfce-winxp-tc)
  (wersja przypięta do commitu): czcionki (Tahoma, Trebuchet MS, Franklin Gothic, Lucida Console…),
  ikony Luna, kursory, dźwięki, tapety, grafiki przycisku Start, paska zadań, menu Start, ramek okien,
  ekranu powitalnego i ekranu startowego. Robi to skrypt `xp-assets` (możesz go uruchomić ponownie
  w dowolnej chwili),
- motyw GTK „Windows XP Luna” i zapasowe ikony z projektu B00merang (GPL).

Bez internetu interfejs zadziała, ale bez oryginalnych grafik (zastępczy, rysowany wygląd).

## Menu Start: wyszukiwanie i przypinanie

- **Wyszukiwanie.** Naciśnij Win (albo kliknij **start**) i zacznij pisać. Lewa kolumna zamienia
  się w wyniki: programy, ustawienia, pliki, kalkulator. Enter uruchamia zaznaczony wynik,
  strzałki zmieniają wybór, Esc czyści pole.
- **Przypinanie.** Kliknij program prawym przyciskiem myszy (w menu Start, w „Wszystkie programy”
  albo w wynikach wyszukiwania):
  - **Przypnij do menu Start**: program trafia na górę lewej kolumny,
  - **Przypnij do paska zadań**: ikona trafia do paska Szybkie uruchamianie obok przycisku start
    (tak przypinało się programy w XP),
  - **Utwórz skrót na pulpicie**.
- Programy możesz też przeciągnąć z menu Start na pulpit albo na pasek Szybkie uruchamianie.
- Okno otwartego programu przypniesz prawym przyciskiem na jego przycisku na pasku zadań
  (**Przypnij do paska zadań**). Ikonę odepniesz prawym przyciskiem na niej (**Usuń program
  uruchamiający** albo po angielsku *Remove Launcher*) albo z menu Start (**Odepnij od paska zadań**).
- Ustawienia menu Start i paska zadań: prawy przycisk na przycisku start albo na pasku zadań,
  potem **Konfiguruj…**.

## Wygląd: Luna albo Zune, jasne albo ciemne aplikacje

Dwa niezależne wybory. W menu programów: **„Windows XP: wygląd”** (okienko wyboru), w terminalu:

```bash
xp-variant luna dark
```

- **Luna** (niebieski, domyślny) albo **Zune**: czarny motyw, który Microsoft wydał dla Windows XP
  w 2006 r. (pomarańczowy przycisk Start, czarny pasek, ciemne menu Start i ramki okien;
  oryginalne grafiki i kolory).
- **jasne** (kolory XP) albo **ciemne aplikacje**: tryb ciemny programów KDE/Qt, okienek Plasmy
  (powiadomienia, zasobnik), programów GTK oraz przeglądarek i programów Electron. Pasek, menu Start
  i ramki okien zostają w wybranym motywie XP.

## Wyłączanie i włączanie bez odinstalowania

W menu programów (w XP: Wszystkie programy, w zwykłej Plasmie: menu aplikacji) jest pozycja
**„Windows XP: włącz / wyłącz”**. Jedno kliknięcie przełącza między XP a Twoim zwykłym pulpitem
Plasmy; prawy przycisk myszy daje osobne „Włącz” i „Wyłącz”. To samo z terminala:

```bash
xp-toggle off
```

```bash
xp-toggle on
```

Przełącznik zmienia tylko ustawienia (powłokę pulpitu z panelami, kolory, czcionki, ikony, kursory,
dekorację okien, efekty, ekran „witaj”, dźwięki, GTK), więc trwa kilka sekund. Każdy tryb pamięta
własne ustawienia: to, co zmienisz w zwykłej Plasmie, wróci po ponownym wyłączeniu XP. Pliki XP
zostają na dysku. Czcionki tytułów okien i wygląd programów GTK (Firefox, GIMP, Claude Desktop
i inne) zmieniają się dopiero po ponownym zalogowaniu: zmiana motywu GTK w trakcie pracy potrafi
wysypać działające programy GTK, więc przełącznik odkłada ją do następnego logowania.

Samo wybranie innego motywu w *Ustawienia → Wygląd → Motywy globalne* nie wyłączy XP w całości,
bo Plasma nie pozwala motywowi globalnemu podmienić powłoki (pasek zadań, menu Start, ekran
blokady). Do tego służy przełącznik.

## Ekran logowania (SDDM)

Plasma Login, menedżer logowania w nowym KDE neon, nie pozwala zmienić układu ekranu (tylko tło),
dlatego część systemowa przełącza logowanie na **SDDM** z motywem `plasma-xp`: wierną kopią
ekranu powitalnego Windows XP (według LogonUI z xfce-winxp-tc, z oryginalnymi grafikami):

- po lewej logo XP i „Aby rozpocząć, kliknij nazwę użytkownika”, po prawej kafelki kont,
- kliknięcie kafelka (albo strzałki ↑/↓) pokazuje „Wpisz hasło”, pole hasła i zieloną strzałkę,
  pozostałe konta przygasają,
- błędne hasło: dymek „Czy nie pamiętasz hasła?”, włączony Caps Lock: dymek z ostrzeżeniem,
- „Wyłącz komputer” w lewym dolnym rogu otwiera okno Stan wstrzymania / Wyłącz / Uruchom ponownie.

Pliki: `/usr/share/sddm/themes/plasma-xp` i `/etc/sddm.conf.d/zz-plasma-xp.conf`. Poprzedni
menedżer logowania zapamiętuje `/var/lib/plasma-xp/display-manager-previous`, a `./uninstall.sh`
go przywraca (domyślnie Plasma Login). Zmiana menedżera działa od następnego uruchomienia
komputera. Plasma Login dostaje dalej tło i wygląd XP, gdybyś do niego wrócił ręcznie.
Opcje motywu (skala, animowane logo, ekran „Proszę czekać…”) są w `theme.conf` motywu.

Ekran logowania bez wylogowania: menu Start → Wyloguj → **Przełącz użytkownika**.

## Odinstalowanie

```bash
./uninstall.sh
```

Deinstalator przywraca konfigurację sprzed pierwszej instalacji (kopia leży w
`~/.local/share/plasma-xp/backup`), usuwa zainstalowane pliki, skróty Win+M i ustawienia paneli XP,
a z sudo przywraca też poprzedni ekran logowania i rozruchu. Wygląd programów GTK wraca przy
następnym logowaniu (mały skrypt w `~/.config/plasma-workspace/env` robi to i sam się usuwa).

## Pliki z Twojego własnego XP

Repozytorium nie zawiera plików Microsoftu: pobiera je dopiero instalator, na Twój komputer, do
prywatnego użytku. Bliss instaluje się w wysokiej rozdzielczości (4089×2726, oficjalna kolekcja
Microsoft Design „Nostalgic”), pozostałe tapety XP mają oryginalne 800×600. Jeśli masz własną kopię
Windows XP (dysk, maszynę wirtualną, płytę), użyj importera:

```bash
xp-import /media/dysk_xp/WINDOWS
```

```bash
xp-import ~/Pobrane/WindowsXP.iso
```

Importer podmienia dźwięki (start, wylogowanie, błędy, „ding”, sprzęt, kosz…), kopiuje tapety
(i ustawia Bliss, jeśli ją znajdzie) oraz czcionki (oryginalna Tahoma, Trebuchet, Franklin Gothic,
Lucida Console). Wszystko trafia tylko do Twojego katalogu domowego.

## Skróty klawiszowe

| Skrót | Działanie |
|---|---|
| Win | menu Start |
| Win+R | Uruchom (KRunner) |
| Win+E | menedżer plików |
| Win+D | pokaż pulpit |
| Win+L | zablokuj (ekran powitalny XP) |
| Ctrl+Alt+Del | okno „Wyłączanie komputera” |

## Jak to działa (dla ciekawych)

- **Powłoka `org.plasmaxp.desktop`.** Plasma XP rejestruje własny pakiet powłoki Plasmy
  (`plasmashellrc → [Shell] ShellPackage`). Brakujące elementy dziedziczy po
  `org.kde.plasma.desktop`, ale ma własny ekran blokady, własne okno wylogowania i własny,
  osobny układ paneli (`plasma-org.plasmaxp.desktop-appletsrc`). Twój poprzedni układ paneli
  zostaje nietknięty.
- **Własne plazmoidy.** W Plasmie panel i okienka dzielą kolor tekstu, a w XP pasek zadań
  ma biały tekst, a menu czarny. Dlatego przycisk Start z menu, pasek zadań, zegar i tło
  zasobnika to osobne plazmoidy `org.plasmaxp.*`. Menu „Wszystkie programy” korzysta z modeli
  apletu Kicker.
- **Dekoracja okien** to motyw QML dla KWin (`kwin4_decoration_qml_luna`), dzięki czemu
  tekst tytułu może mieć cień jak w XP.
- **Motyw ikon `Luna-XP`** łączy ikony XP z xfce-winxp-tc i z projektu B00merang. Ikon, których
  XP nie miał, dostarcza Breeze (przy ciemnych aplikacjach Breeze Dark). Dzięki
  `FollowsColorScheme=true` programy KDE kolorują te ikony według schematu kolorów, więc nie są
  ciemne na ciemnym tle. Jeśli krótsza ikona XP zastąpiłaby ikonę o innym znaczeniu (np. ikona
  typu pliku „draw” zamiast narzędzi rysowania w Spectacle albo ogólna ikona „system” zamiast
  „Uruchom ponownie”), motyw podaje ikonę Breeze. Moduły Ustawień systemowych mają ikony apletów
  Panelu sterowania XP (Data i godzina, Opcje zasilania, Dźwięki, Mysz, Drukarki...; pulpity
  wirtualne i przełącznik okien - ikona XP PowerToys). Kategorie programów (np. w Discover) mają
  osobne ikony XP: gry - kontroler gier, Internet - globus, programowanie - wiersz polecenia. W menu
  Start, jak w XP, każda grupa programów ma tę samą ikonę folderu. Skąd biorą się ikony używane przez programy,
  pokazuje `python3 tools/icon_audit.py` (opcja `--app spectacle` pokazuje jeden program).
- **Bezpieczny ekran blokady.** Jeśli po aktualizacji Plasmy zmieni się API ekranu blokady,
  automatycznie ładuje się standardowy ekran Plasmy. Dodatkowo `xp-check` przy logowaniu wyłącza
  ekran blokady XP po zmianie wersji Plasmy, dopóki nie uruchomisz ponownie `install.sh`.
  Awaryjnie możesz zawsze odblokować sesję z konsoli tekstowej (Ctrl+Alt+F3):
  `loginctl unlock-sessions`.

## Udostępnianie (GitHub, sklep KDE)

`python3 tools/release.py` składa w `dist/` pełny instalator i osobne pakiety do sklepu KDE
(widżety, motyw globalny, styl Plasmy, kolory). Co gdzie wrzucić, opisuje [STORE.md](STORE.md).

## Budowanie pakietu (dla autorów)

Gotowy katalog `payload/` jest już w repozytorium. Żeby go odtworzyć (potrzebne Python 3 i PyQt6):

```bash
python3 tools/build.py
```

## Znane ograniczenia

- Przyciski, pola i paski przewijania w aplikacjach Qt używają stylu Breeze w kolorach Luna. Plasma
  6.8 nie ma w repozytoriach neona Kvantum, a silnik Union jest dopiero zapowiedzią technologii.
- Dolphin zastępuje Eksploratora: ma pasek menu, edytowalny pasek adresu i panel Miejsca, ale nie
  ma niebieskiego panelu zadań z XP.
- Czcionki tytułów okien i motyw programów GTK zmieniają się dopiero po ponownym zalogowaniu.
- Niektóre programy (np. oparte na Electronie) same rysują ikonę w zasobniku i wysyłają gotowy
  obrazek. Motyw ikon nie może jej zmienić.

## Licencje

Kod Plasma XP: GPL-2.0-or-later. Skopiowane i zmodyfikowane komponenty apletu Kicker:
GPL-2.0-or-later (KDE). Pobierane oryginalne grafiki, dźwięki i czcionki Windows XP: (C) Microsoft
Corp., udostępnione w projekcie xfce-winxp-tc. Zapasowe ikony: B00merang-Artwork/Windows-XP
(GPL-2.0). Motyw GTK: B00merang-Project/Windows-XP (GPL-3.0). „Windows” i „Windows XP” to znaki towarowe Microsoft Corporation. Plasma XP to
nieoficjalny motyw fanowski, niezwiązany z Microsoftem.
