# LINGMOUI-AUDIT — M54 Task 1: techniczny audyt LingmoUI

**Milestone:** M54 — TuxonUI: Visual Language & Design System Foundation
**Zadanie:** Task 1 — LingmoUI Technical Audit
**Data:** 2026-12-18
**Host audytu:** `kitaro`, Debian GNU/Linux 13 (trixie), kernel 6.12.122+deb13-amd64, Qt 6.8.2
**Charakter:** audyt read-only — bez instalacji pakietów, bez zmian systemowych, bez modyfikacji źródeł LingmoUI, bez commitów
**Materiał roboczy:** `build/m54-task1-lingmoui-audit/` (harness, testowe pliki QML, zrzuty ekranu, `SOURCES.txt`)

> **Uwaga publikacyjna (TuxonUI):** materiał roboczy wymieniony w raporcie (`build/m54-task1-lingmoui-audit/`, harness, pliki `screenshots/*.png`, scratchpad) pozostał lokalnie w środowisku roboczym audytu i **nie jest częścią tego repozytorium**. Raport nie jest opinią prawną.

---

## 1. Executive Summary

**Odpowiedź na główne pytanie:** LingmoUI **nie zawiera komponentów, które warto bezpośrednio przenieść (REUSE)** do TuxonUI.
Zawiera natomiast kilka **wzorców projektowych wartych zaadaptowania koncepcyjnie** (bez kopiowania kodu).

Najważniejsze ustalenia (wszystkie poparte źródłem w dalszej części):

1. **LingmoUI nie jest oryginalnym toolkitem.** To złożenie trzech cudzych projektów:
   - `src/` (główny moduł QML `LingmoUI`, 72 pliki) to **przemianowany port FluentUI** (zhuzichu520/FluentUI, licencja MIT) — `Flu*` → `Lingmo*`; część plików różni się od oryginału o 2–4 linie. 71 z 72 plików nie ma żadnego nagłówka copyright.
   - `LingmoStyle/` (styl Qt Quick Controls) to **kopia stylu Qt „Universal”**: 37 z 51 plików jest identycznych (poza białymi znakami) z plikami Qt 6.8.2 zainstalowanymi w Debianie.
   - `Compatible/` to **dawny FishUI z Cutefish OS**; w commicie `79ea258` (2023-10-06) nagłówki „Copyright (C) 2021 CutefishOS Team” zamieniono na „LingmoOS Team”.
2. **Projekt jest w praktyce martwy.** Ostatnia zmiana kodu: 2025-05-05 (tag `3.1.3-2`); później tylko dwie zmiany w dokumentacji (2025-05-18, 2026-10-19 — README wygenerowany skryptem).
3. **Ryzyko licencyjne jest poważne:** licencja GPL-3.0 dla całości (przy MIT-owym rdzeniu), pusty `debian/copyright`, przepisane prawa autorskie Cutefish oraz font ikon `FluentIcons.ttf` z metadaną **„© 2021 Microsoft Corporation”** i kodami znaków odpowiadającymi nazewnictwu Segoe MDL2/Fluent Icons (`GlobalNavButton = 0xe700`, `ChromeClose = 0xe8bb`).
4. **Architektura jest sprzeczna z zasadami Tuxona:** `LingmoTheme` uruchamia **stały timer 1 Hz** (`startTimer(1000)`) — zmierzone runtime: **20 wybudzeń w 20 s bezczynności** wobec 0 dla czystego okna QtQuick. Blur „Acrylic” to rozmycie obrazka tapety wewnątrz sceny, nie blur kompozytora. Okna używają CSD (własny pasek tytułu), a Tuxon ma dekoracje po stronie Wayfire.
5. **Brak rzeczywistego systemu tokenów.** Jest częściowy (`LingmoTheme`, `LingmoAccentColor`, `LingmoTextStyle`, `LingmoUnits`), ale komponenty go omijają: **232 literały kolorów** w `src/Controls` wobec 60 odwołań do kolorów motywu; 103 rozgałęzienia `LingmoTheme.dark ? … : …` w samych kontrolkach.
6. **Upstreamowy build nie przechodzi na Debianie 13 bez dodatkowych pakietów** (`ECM` wymagany twardo, brak `extra-cmake-modules`, `qt6-5compat-dev`, `qt6-declarative-private-dev`, `libkf6globalaccel-dev`). Podzbiór (`src/` bez Hotkey/GraphicalEffects + `LingmoStyle`) zbudowałem w izolowanym harnessie i uruchomiłem offscreen: renderuje się, ale `LingmoStyle` zgłasza 3 błędy runtime, a Menu i Dialog mają widoczne błędy layoutu.

**Werdykt:** `RECOMMENDATION: REIMPLEMENT TUXONUI` dla całej biblioteki, uzupełnione o `RECOMMENDATION: ADAPT SELECTED PATTERNS` dla kilku koncepcji (bez kodu). Szczegóły w §13.

---

## 2. Audytowana wersja i źródła

### 2.1 Wersja lokalna a upstream

| Pozycja | Ustalenie | Źródło |
|---|---|---|
| LingmoUI zainstalowany lokalnie | **Brak.** Żadnego pakietu `lingmo*`/`fishui*` w dpkg ani w dostępnych repozytoriach APT; brak plików `*lingmo*` w systemie; poza dyskiem systemowym nie są zamontowane żadne inne systemy plików | `dpkg -l`, `apt-cache search -n lingmo`, `find / -xdev -iname '*lingmo*'`, `lsblk` |
| Pakiet w Debianie | **Brak** (`lingmoui` nieobecny w archiwum Debiana) | `qa.debian.org/madison.php?package=lingmoui` — pusta odpowiedź |
| Źródło audytu | `https://github.com/LingmoOS/LingmoUI`, gałąź `main` | `git clone` do scratchpadu |
| HEAD | `8f453a1ab3a57b4d470ccd8d7d33679b067f1540` (2026-10-19, „docs: rewrite README”) | `git log -1` |
| Ostatni tag | `3.1.3-2` (2025-05-05) | `git for-each-ref refs/tags` |
| Wersja wg plików | `debian/changelog`: `3.1.3`; `CMakeLists.txt`: `3.1.1`; `conf/version`: `LingmoUI 3.0.0` — **trzy niespójne numery** | wskazane pliki |
| Submoduł | `thirdparty/QHotkey` → `LingmoOS/QHotkey` @ `56facb3` (2025-03-15) | `.gitmodules`, `git ls-tree` |

**Ważne zastrzeżenie:** zadanie mówi o audycie „na starszym systemie, zgodnie z wcześniejszym ustaleniem”. Nie znalazłem na tym hoście żadnego wskazania, który to system: brak notatek, brak zainstalowanego LingmoUI, brak zamontowanych innych systemów. Audyt wykonałem na `kitaro` (Debian 13) na źródłach upstreamu. **Porównanie „wersja zainstalowana vs upstream” jest niemożliwe, bo wersji zainstalowanej nie ma.** Dla rekomendacji nie ma to znaczenia — wnioski wynikają z kodu, historii i testów runtime. Zob. §12, decyzja D9.

### 2.2 Aktywność projektu

Commity wg miesięcy (`git log --format=%cs`): szczyt aktywności 2024-09…2025-04 (31/17/49/13/11/17/4/12), potem 2025-05: 2, a następnie jeden commit z 2026-10 (tylko README). 169 commitów w sumie; dwóch głównych autorów (71 + 68 commitów).
**Wniosek:** brak utrzymania od ~19 miesięcy. Bez upstreamu każda adaptacja oznaczałaby pełne przejęcie utrzymania.

### 2.3 Pochodzenie kodu (provenance) — SOURCE VERIFIED

| Moduł | Pochodzenie | Dowód |
|---|---|---|
| `src/` (`LingmoUI`) | FluentUI (zhuzichu520), MIT | `THIRD_PARTY_COPYING_INFO:4` („FluentUI - MIT license”); diff po zamianie `Lingmo`→`Flu` z FluentUI @ `7e33a2f`: `LingmoTextStyle.cpp` 4 linie różnicy, `LingmoControl.qml` 2, `LingmoPage.qml` 2, `LingmoSlider.qml` 4, `LingmoTextBox.qml` 4, `LingmoTextBoxMenu.qml` 5, `LingmoScrollBar.qml` 10, `LingmoMenuItem.qml` 8, `LingmoRouter.qml` 7 itd.; `LingmoNavigationView.qml` (1361 linii) — 576 linii różnicy |
| `src/` nagłówki | 71 z 72 plików bez copyright/SPDX | `grep -L -i copyright src/*.{cpp,h} src/Controls/*.qml` |
| `LingmoStyle/` | Qt Quick Controls „Universal” (The Qt Company) | 37/51 plików identycznych z `/usr/lib/x86_64-linux-gnu/qt6/qml/QtQuick/Controls/Universal/*.qml` (Qt 6.8.2); 41 plików z nagłówkiem `LicenseRef-Qt-Commercial OR LGPL-3.0-only OR GPL-2.0-only OR GPL-3.0-only`; 39 plików nadal `import QtQuick.Controls.Universal`; 12 plików zmienionych z `SPDX: GPL-3.0` (Elysia) |
| `Compatible/` | FishUI (Cutefish OS) + fragmenty KDE (Kirigami/Plasma: Marco Martin, Aleix Pol, Vlad Zahorodnii, Hugo Pereira Da Costa — Breeze/Oxygen shadow), Canonical/UBports, SortFilterProxyModel (Pierre-Yves Siret, MIT) | zliczenie nagłówków w `Compatible/**`; `git show 79ea258 -- src/thememanager.cpp`: `- Copyright (C) 2021 CutefishOS Team.` / `+ Copyright (C) 2021 LingmoOS Team.` oraz `- Author: cutefish` / `+ Author: lingmo` |
| `src/GraphicalEffects/` | port Qt5Compat.GraphicalEffects (BSD/FDL/GPL3-except) | `src/GraphicalEffects/LICENSE.*`, `README.md` |
| `thirdparty/QHotkey` | QHotkey (Felix Barz, BSD-3) z łatkami Lingmo | `LICENSE` w submodule |

---

## 3. Architektura projektu

```text
LingmoUI (repo)
├── src/                → moduł QML "LingmoUI" 3.1 + libLingmoUI3.so    [port FluentUI]
│   ├── *.cpp/h         → singletony C++: LingmoTheme, LingmoColor, LingmoTextStyle,
│   │                     LingmoTools, LingmoApp, LingmoFrameless, LingmoHotkey, LingmoRectangle
│   ├── Controls/       → 51 komponentów QML (Lingmo*)
│   ├── GraphicalEffects/ → moduł "LingmoUI.GraphicalEffects" (prywatne API Qt Quick)
│   ├── Font/FluentIcons.ttf, Image/*.png
├── LingmoStyle/        → moduł "QtQuick.Controls.LingmoStyle" 3.0         [kopia Qt Universal]
├── Compatible/         → moduł "LingmoUI.CompatibleModule" + "lingmo-style" [dawny FishUI]
│   └── platforms/{linux,mac,windows}/ → blur/shadow/window helpers (X11/KWin)
├── thirdparty/QHotkey  → globalne skróty (X11 / KGlobalAccel przez org.kde.KWin)
├── example/            → aplikacja demonstracyjna (Vulkan jako graphics API)
├── LingmoUIPy/, setup.py, pyproject.toml → wiązania Pythona (opcjonalne)
└── debian/             → pakiet binarny "lingmoui3"
```

Budowanie: CMake ≥ 3.25, `qt_add_qml_module`, globbing plików (`file(GLOB …)`) zamiast jawnych list. Instalacja do `QT_INSTALL_QML` wykrywanego przez ECM (`ecm_query_qt`) — stąd twarda zależność od ECM.
Pakietowanie: `debian/control` (jeden pakiet `lingmoui3`, sekcja `devel`, Standards-Version 4.5.1), `debian/rules` z `export QT_SELECT=5` (artefakt Qt5) i flagami `-DEMBED_TRANSLATIONS=ON -DBUILD_TESTING=ON`, których `CMakeLists.txt` nie obsługuje. `debian/copyright` zawiera tylko nagłówek (bez stanzy `Files:`/`License:`) — **niezgodny z Debian Policy**.

**Trzy równoległe biblioteki stylu w jednym repozytorium** (`src/`, `LingmoStyle/`, `Compatible/lingmo-style/`) dublują te same kontrolki (Button, TextField, CheckBox, Dialog, Menu, TabBar…) w trzech różnych implementacjach. To przeciwieństwo design systemu.

---

## 4. Zależności i technologia

### 4.1 Qt

| Element | Wartość | Źródło |
|---|---|---|
| Qt | 6, minimum 6.5.0 | `CMakeLists.txt`: `REQUIRED_QT_VERSION 6.5.0` |
| Moduły (wymagane) | Core, Widgets, Quick, QuickControls2, DBus, **Core5Compat**, GuiPrivate (Linux) | `CMakeLists.txt`, `src/CMakeLists.txt` |
| Core5Compat | linkowany, **nieużywany w kodzie** (0 trafień `QTextCodec/QRegExp/Qt5Compat`) | `grep` w `src/ Compatible/ LingmoStyle/` |
| Prywatne API Qt | `private/qquickitem_p.h`, `qquickimage_p.h`, `qquickshadereffectsource_p.h` (GraphicalEffects); `QtGui/private/qtx11extras_p.h` (Compatible) | `grep '#include <private'` |
| QML | Qt Quick 2/6 z importami bez wersji; Templates, Controls.Basic, Controls.impl, Controls.Universal | nagłówki plików QML |
| C++ | C++17 | `CMakeLists.txt` |

Prywatne API Qt oznacza **sprzężenie z dokładną wersją Qt** — każda aktualizacja Qt w Debianie wymaga rebuildu (i może zepsuć kompilację).

### 4.2 KDE Frameworks / Plasma / Lingmo / dystrybucja

| Zależność | Gdzie | Twarda? | Skutek dla Tuxona |
|---|---|---|---|
| **ECM** (extra-cmake-modules) | top-level `find_package(ECM REQUIRED)` | **tak** (build) | sprzeczne z zasadą „bez KDE Frameworks jako wymaganej zależności” (choć tylko build-time) |
| **KF6WindowSystem** | `Compatible/platforms/linux/*` (`KWindowShadow`, `KX11Extras`, `KWindowSystem`) | opcjonalna (warning) | cienie przez protokół KWin — Wayfire go nie implementuje |
| **KF6GlobalAccel / org.kde.KWin** | `QHotkey/qhotkey_linux.cpp:25-57` | build-dep w `debian/control` | globalne skróty działają tylko pod KWin |
| `org.kde.plasmashell` D-Bus | `LingmoTools::getWallpaperFilePath()` | runtime | tapeta tylko pod Plasmą |
| `com.lingmo.Settings` / `com.lingmo.Theme` D-Bus | `Compatible/thememanager.cpp:29-91`, `LingmoTools.cpp:352` | runtime (miękka) | motyw/akcent/font sterowane usługą Lingmo Desktop |
| `com.deepin.wm` D-Bus | `LingmoTools.cpp:322` | runtime | tapeta pod UOS/Deepin |
| X11/xcb (`_KDE_NET_WM_BLUR_BEHIND_REGION`, `_NET_WM_MOVERESIZE`) | `Compatible/platforms/linux/blurhelper/windowblur.cpp:103-133`, `windowhelper.cpp:58-111` | runtime | **na Waylandzie no-op** (`QX11Info::connection()` → `nullptr` → `return`) |
| Windows/macOS | `#ifdef Q_OS_WIN` ×8 w `LingmoFrameless.cpp`, `platforms/{mac,windows}` | — | ~60% złożoności `LingmoFrameless` dotyczy DWM Windows |

### 4.3 Rozdział: czysty Qt/QML vs infrastruktura Lingmo/KDE

| Warstwa | Czysto Qt/QML? |
|---|---|
| `src/Controls/*.qml` (poza Window/AppBar/Hotkey/Acrylic) + `LingmoTheme`/`Color`/`TextStyle`/`Units` | **tak** — potwierdzone harnessem (build bez ECM/KF6/GuiPrivate). `LingmoTheme` zachowuje jednak timer 1 Hz |
| `LingmoStyle/` | tak (czysty QML na Qt Universal) |
| `src/GraphicalEffects` | Qt, ale **prywatne API** |
| `LingmoFrameless`, `LingmoWindow`, `LingmoAppBar` | Qt, ale CSD i logika specyficzna dla Windows |
| `LingmoHotkey` + QHotkey | **KDE (KGlobalAccel/KWin)** lub X11 |
| `Compatible/` | **X11 + KF6WindowSystem + D-Bus Lingmo** |

---

## 5. Analiza komponentów QML

Legenda weryfikacji: **S** = SOURCE VERIFIED, **B** = BUILD VERIFIED (harness), **R** = RUNTIME VERIFIED (offscreen, Qt 6.8.2), **N** = NOT VERIFIED.

### 5.1 Komponenty z listy zadania

| Komponent | Odpowiednik w LingmoUI | Co robi / jak zaimplementowany | Zależności | Samodzielny? | Poza Lingmo? | Trudność adaptacji | Weryf. |
|---|---|---|---|---|---|---|---|
| **Button** | `LingmoButton`, `LingmoFilledButton`, `LingmoTextButton`, `LingmoIconButton`, `LingmoFilledIconButton` | dziedziczy `QtQuick.Controls.Basic.Button`; kolory jako **literały `Qt.rgba` w każdej kontrolce** z rozgałęzieniem `LingmoTheme.dark`; własna właściwość `disabled` dubluje `enabled`; tło `LingmoControlBackground` (gradientowy „bevel” 3 px), fokus `LingmoFocusRectangle`; ustawia `Accessible.role/name` | LingmoTheme, LingmoUnits, LingmoTextStyle | nie (singletony) | tak | średnia — prościej napisać od nowa na tokenach | S B R |
| **TextField** | `LingmoTextBox` (+`TextBoxBackground`, `TextBoxMenu`) | `TextField` + menu kontekstowe + przycisk czyszczenia; 4 literały kolorów placeholdera na stan | j.w. | nie | tak | średnia | S B R |
| **CheckBox** | `LingmoCheckBox` | `Button` z własnym wskaźnikiem (fontowa ikona `CheckboxComposite`), animacja 83/167 ms | j.w. + font ikon | nie | tak | średnia | S B R |
| **Switch** | **brak w `src/`**; `LingmoStyle/Switch.qml` = **niezmieniony Qt Universal** | — | Qt Universal | — | — | n/d | S R |
| **Slider** | `LingmoSlider` | `Slider` + tooltip wartości; 4 linie różnicy względem FluSlider | j.w. | nie | tak | niska | S B R |
| **ComboBox** | `LingmoStyle/ComboBox.qml` (zmodyfikowany Universal); `LingmoDropDownBox` to **przycisk z menu, nie ComboBox** | — | LingmoUI + Universal | nie | tak | — | S R (**błąd runtime**, §7.3) |
| **Menu** | `LingmoMenu`, `LingmoMenuItem` | `Menu` z cieniem `LingmoShadow`, animacja wejścia | j.w. | nie | tak | średnia | S B R (**tekst przycięty**, §7.3) |
| **Popup** | `LingmoPopup` | `Popup` z tłem i cieniem, animacja opacity | j.w. | nie | tak | niska | S B R |
| **Dialog** | `LingmoCustomDialog` | `LingmoPopup` z tytułem/treścią/3 przyciskami; API przez **callbacki w `property var onPositiveClickListener`** zamiast sygnałów (są też sygnały — podwójne API) | j.w. | nie | tak | średnia | S B R (**przycisk OK wychodzi poza padding**, §7.3) |
| **Card** | **brak**; najbliżej `LingmoFrame` (Rectangle z ramką i promieniem) | trywialne | LingmoTheme | nie | tak | trywialna | S B R |
| **ScrollView** | `LingmoStyle/ScrollView.qml` = **niezmieniony Universal**; `LingmoScrollBar` (FluentUI, 10 linii różnicy) | ScrollBar z rozszerzaniem przy hover | j.w. | nie | tak | niska | S B |
| **ListView/delegate** | brak własnego; `LingmoStyle/ItemDelegate.qml` = **niezmieniony Universal** | — | Qt Universal | — | — | n/d | S R |
| **ToolTip** | `LingmoTooltip` (FluentUI); `LingmoStyle/ToolTip.qml` = niezmieniony Universal | `ToolTip` z tłem i opóźnieniem | j.w. | nie | tak | niska | S B R |
| **Ikony** | `LingmoIcon` + `LingmoIconDef.h` (1403 kodów) + `Font/FluentIcons.ttf`; w `Compatible/` `Icon.qml` + `iconthemeprovider` (motyw XDG) | ikony jako glify fontu w PUA | font o niejasnej licencji | nie | tak, technicznie | — | S B R |
| **Nawigacja** | `LingmoNavigationView` (1361 linii QML, 50 animacji/Behavior), `LingmoPanelItem*`, `LingmoRouter`, `LingmoTabView` | panel nawigacji w stylu WinUI NavigationView: tryby Open/Compact/Minimal, stos stron; logika w JS; `LingmoTabView` przewija pasek **timerem 10 ms z `repeat: true`** (`LingmoTabView.qml:160-175`) | LingmoUI | nie | tak | wysoka | S B R |
| **Title bar / dekoracje** | `LingmoWindow` (407 l.), `LingmoAppBar` (283 l.), `LingmoFrameless` (959 l. C++) | **CSD**: `FramelessWindowHint` na Linuksie (`LingmoFrameless.cpp:459-463`), własne przyciski min/max/close, ruch/zmiana rozmiaru przez `startSystemMove/Resize` | LingmoUI, natywne event filtry (głównie Windows) | nie | tak | n/d — sprzeczne z SSD Tuxona | S B R |

### 5.2 Pozostałe istotne elementy

| Element | Opis | Uwagi |
|---|---|---|
| `LingmoAcrylic` | `ShaderEffectSource` z `target` → `FastBlur` (r=32) → warstwa luminosity → warstwa tint (0.65) → tekstura szumu (`noise.png`, 0.02) | blur **w scenie aplikacji** (z obrazka/elementu), nie przez kompozytor; kosztowny GPU przy każdym odświeżeniu źródła. Sam podział na warstwy (tint/luminosity/noise) jest dobrym wzorcem materiału |
| `LingmoInfoBar` | toasty sukces/info/warning/error z timerem | wzorzec użyteczny; w Tuxonie powiadomienia należą do powłoki |
| `LingmoProgressRing`, `LoadingButton`, `ProgressButton`, `Badge` | proste kontrolki | łatwe do napisania od nowa |
| `LingmoHotkey`, `LingmoHotkeyPicker` | rejestracja globalnych skrótów z poziomu aplikacji | w Tuxonie skróty globalne należą do kompozytora/powłoki (M53.5C-01) |
| `LingmoStyle/*` | styl Qt Quick Controls („natywny wygląd” dla zwykłych `Button`, `Switch` itp.) | **koncepcja słuszna** (TuxonUI powinno dostarczać styl QQC2), **implementacja nie** |

---

## 6. System wizualny

| Obszar | Ustalenie | Źródło |
|---|---|---|
| **Kolory / tokeny semantyczne** | `LingmoTheme` ma 16 kolorów semantycznych (`primaryColor`, `backgroundColor`, `dividerColor`, `windowBackgroundColor`, `fontPrimary/Secondary/TertiaryColor`, `itemHover/Press/CheckColor`, `frameColor`…), liczonych w C++ w `refreshColors()` | `LingmoTheme.h:16-36`, `LingmoTheme.cpp:41-67` |
| **…ale kontrolki ich nie używają** | `src/Controls`: 232 literały kolorów vs 60 odwołań do `LingmoTheme.*Color`; `LingmoStyle`: 137 vs 12. Np. `LingmoButton` definiuje własne `normalColor/hoverColor/disableColor/dividerColor/textColor` jako `Qt.rgba(62/255,…)` | `grep` (§ dowody) |
| **Dark/Light** | `darkMode` ∈ {Light, Dark, System}; „System” = luminancja `QPalette::Window` ≤ 50%; odświeżanie na `ApplicationPaletteChange/ThemeChange` (zdarzeniowo — dobrze) | `LingmoTheme.cpp:9-14, 68-87` |
| **Akcent** | 8 ramp akcentu × 7 stopni (`darkest…lightest`); Blue = `#0078D4` (`normal`) — dokładnie systemowy akcent Windows | `LingmoColor.cpp:85-93`, `LingmoAccentColor.h` |
| **Skala szarości** | `Grey10…Grey220` (23 stopnie) | `LingmoColor.h:17-38` |
| **Typografia** | rampa WinUI: Caption 12 / Body 13 / BodyStrong 13 DemiBold / Subtitle 20 / Title 28 / TitleLarge 40 / Display 68 px; **rozmiary w pikselach** (nie skalują się z ustawieniem fontu systemowego); na Windows rodzina zahardkodowana „微软雅黑” | `LingmoTextStyle.cpp:6-48` |
| **Skalowanie / spacing** | `LingmoUnits`: `gridUnit` = wysokość fontu, `smallSpacing = gridUnit/4`, `largeSpacing = 2×small`, rozmiary ikon 16/22/32/48/64/128 — **skopiowane z Kirigami Units** (komentarze wspominają KIconLoader); brak skali spacing poza dwoma stopniami | `src/Controls/LingmoUnits.qml` |
| **Radius** | tokeny `smallRadius 8`, `mediumRadius 10`, `bigRadius 12`, `hugeRadius 14`, `windowRadius 11` — ale w kodzie nadal literały (`radius: 4` ×17, `radius: 10` ×4…), a `LingmoStyle/Button.qml:92` odwołuje się do **nieistniejącego** `LingmoTheme.smallRadius` | `LingmoUnits.qml`, `grep 'radius: [0-9]'` |
| **Powierzchnie** | `windowBackground`, `windowActiveBackground`, `frame`, `frameActive` (alfa 0.8) — zalążek hierarchii, bez nazwanych poziomów elewacji | `LingmoTheme.cpp` |
| **Cienie / efekty** | `LingmoShadow` (warstwy Rectangle), `LingmoControlBackground` (gradientowy bevel), `LingmoAcrylic` (blur w scenie), `Compatible` — `KWindowShadow` (KWin) i `_KDE_NET_WM_BLUR_BEHIND_REGION` (X11) | odpowiednie pliki |
| **Poziomy jakości efektów** | **brak** (tylko bool `animationEnabled` i `blurBehindWindowEnabled`) — Tuxon wymaga Full/Balanced/Performance/Minimal | `LingmoTheme.h:35-36` |
| **Animacje** | czasy WinUI: 83 ms (×12), 167 ms (×16), 200 ms (×8), `Easing.OutCubic` (×22); **literały rozsiane po plikach, brak tokenów ruchu** | `grep duration/easing` |
| **Stany kontrolek** | normal/hover/pressed/disabled/focus obecne, ale definiowane per kontrolka; podwójne `disabled`+`enabled` | `LingmoButton.qml` itd. |
| **Ikony** | font PUA (§10.1) zamiast motywu ikon XDG (poza `Compatible`) | `LingmoIconDef.h` |
| **Dostępność / kontrast** | `Accessible.*` ustawione w 8 z 51 kontrolek (32 przypisania). Kontrast WCAG (obliczony): `fontTertiaryColor` jasny 153 na tle 237 → **2.43:1** (poniżej AA 4.5:1); `fontSecondary` 102/237 → 4.90:1 (AA ok); `primary` `#0066B4` na białym → 5.90:1 (ok); `dividerColor` 210/237 → 1.29:1 (poniżej 3:1 dla elementów nie-tekstowych) | `LingmoTheme.cpp:41-67`, obliczenia WCAG 2.x |

**Wniosek:** LingmoUI ma **zalążek tokenów** (kolory semantyczne, rampa akcentu, rampa typograficzna, radius), ale **nie ma design systemu** — komponenty w większości ignorują tokeny, brak tokenów ruchu, elewacji, spacingu, poziomów jakości. Wszystkie wartości wizualne to wartości WinUI/Windows 11, nie własna tożsamość.

---

## 7. Wyniki weryfikacji build/runtime

### 7.1 Build upstreamu (bez modyfikacji) — **NIE PRZECHODZI na tym hoście bez instalacji pakietów**

```text
$ cmake -S src/lingmoui -B build-upstream -DCMAKE_BUILD_TYPE=Release
CMake Error at CMakeLists.txt:31 (find_package):
  Could not find a package configuration file provided by "ECM" ...
-- Configuring incomplete, errors occurred!
```

Stan build-depends z `debian/control` na hoście (`dpkg-query`):

| Pakiet | Stan |
|---|---|
| cmake 3.31.6, libxcb*-dev, libxkbcommon-dev, **libkf6windowsystem-dev 6.13.0**, qt6-base-dev 6.8.2, qt6-base-private-dev, qt6-svg-dev, qt6-declarative-dev, qt6-tools-dev(-tools) | zainstalowane |
| **extra-cmake-modules** | **BRAK** |
| **qt6-5compat-dev** | **BRAK** |
| **qt6-declarative-private-dev** | **BRAK** |
| **libkf6globalaccel-dev** | **BRAK** |

Zgodnie z ograniczeniami zadania **nie instalowałem** tych pakietów. Pełny build upstreamu wymaga ich instalacji (`apt install`, root) — jest to opisane wymaganie, nie wykonana czynność.

### 7.2 Build podzbioru w izolowanym harnessie — BUILD VERIFIED (częściowo)

Aby uzyskać dane runtime bez zmian w systemie, zbudowałem w scratchpadzie własny `CMakeLists.txt` (kopia w `build/m54-task1-lingmoui-audit/harness/`), który kompiluje **niezmienione** pliki upstreamu:

- `src/*.cpp|h` (bez `LingmoHotkey`) + 50 plików `src/Controls/*.qml` (bez `LingmoHotkeyPicker`) jako moduł `LingmoUI` 3.1,
- `LingmoStyle/**/*.qml` jako moduł `QtQuick.Controls.LingmoStyle` 3.0,
- bez ECM, bez KF6, bez QHotkey, bez `Qt6::GuiPrivate` (w Qt 6.8.2 na Debianie brak `Qt6GuiPrivateConfig.cmake` — kod `src/` i tak go nie potrzebuje),
- `LingmoUI.GraphicalEffects` zastąpiony **shimem** (`qmldir` re-eksportujący zainstalowany `Qt5Compat.GraphicalEffects`) — to przybliżenie, nie oryginalny port.

Wynik: kompilacja **bez błędów**; filtr `grep 'warning: '` na wyjściu builda nie zwrócił ostrzeżeń.

### 7.3 Runtime — RUNTIME VERIFIED (offscreen)

Uruchomienie: `QT_QPA_PLATFORM=offscreen`, bez `WAYLAND_DISPLAY`/`DISPLAY`, `DBUS_SESSION_BUS_ADDRESS` wskazujący na nieistniejące gniazdo — **bez kontaktu z sesją użytkownika i bez D-Bus**. Host: własny program Qt (`host.cpp`) ładujący QML i zapisujący `grabWindow()` do PNG.

Zrzuty ekranu wymienione w tabeli należą do lokalnego materiału roboczego i nie są publikowane w tym repozytorium.

| Test | Wynik | Zrzut (lokalny) |
|---|---|---|
| Galeria `src/` (Button×5 wariantów, TextBox, CheckBox, Slider, ProgressRing, DropDownBox, LoadingButton, ProgressButton, Badge, Frame, Divider, Tooltip), **jasny** | ładuje się bez ostrzeżeń QML | `screenshots/lingmoui_light.png` |
| j.w., **ciemny** (`LingmoTheme.darkMode = Dark`) | ładuje się bez ostrzeżeń QML | `screenshots/lingmoui_dark.png` |
| `LingmoWindow` + `LingmoMenu` + `LingmoPopup` + `LingmoCustomDialog` + `showInfo()` (InfoBar) | ładuje się; **błędy wizualne:** tekst pozycji menu dochodzi do krawędzi/przycięty (`LingmoMenuItem A`), przycisk „OK” dialogu wychodzi poza prawy padding stopki; okno rysuje własny pasek tytułu (CSD) | `screenshots/popups.png` |
| `LingmoNavigationView` (tryb Open, 2 pozycje) | ładuje się bez ostrzeżeń | `screenshots/nav.png` |
| `QtQuick.Controls.LingmoStyle` na standardowych kontrolkach (Button, ToolButton, RoundButton, DelayButton, CheckBox, RadioButton, Switch, Slider, TextField, ComboBox, SpinBox, ProgressBar, BusyIndicator, Frame+ListView+ItemDelegate, Dial) | **3 błędy runtime:** `BusyIndicator.qml:22: ReferenceError: size is not defined`; `Button.qml:92:9: Unable to assign [undefined] to int` (×2; `LingmoTheme.smallRadius` nie istnieje); `ComboBox.qml:133:9: Unable to assign [undefined] to bool`. Wizualnie: mieszanka dwóch języków — kwadratowe TextField/SpinBox i akcent `#3E65FF` (Universal) obok zaokrąglonych CheckBox/ComboBox/Frame i akcentu `#0066B4` (Lingmo); przycisk `highlighted: true` nieodróżnialny od zwykłego | `screenshots/style_light.png` |
| **Wybudzenia w bezczynności** — 20 s okna po starcie, `voluntary_ctxt_switches` z `/proc/<pid>/task/*/status` | czyste okno QtQuick: **0**; to samo okno z `import LingmoUI` i jednym odwołaniem do `LingmoTheme`: **20** (= timer 1 Hz z `LingmoTheme.cpp:40`) | — |
| RSS (orientacyjnie, offscreen, trywialne okno) | 63.5 MB (czyste) vs 64.9 MB (z LingmoUI) | — |

**qmllint 6.8.2** (statycznie, bez zbudowanego modułu — stąd liczne `unresolved-type`/`import`): 0 błędów; ostrzeżenia: `LingmoStyle` 367, `src/Controls` 687 (w tym **514 `unqualified`** — dostęp do właściwości z zewnętrznego scope bez kwalifikacji, co blokuje kompilację QML do C++ przez `qmlcachegen`/`qmltc`), `Compatible/Controls` 229, `Compatible/lingmo-style` 273.

### 7.4 Podsumowanie poziomów weryfikacji

| Poziom | Zakres |
|---|---|
| **SOURCE VERIFIED** | provenance (FluentUI/Qt Universal/FishUI), licencje i nagłówki, zależności CMake/Debian, sprzężenia D-Bus/X11/KWin, API komponentów, tokeny, animacje, metadane fontów, aktywność repozytorium |
| **BUILD VERIFIED** | podzbiór: `src/` (bez Hotkey, z shimem GraphicalEffects) + `LingmoStyle`, Qt 6.8.2, harness poza drzewem źródeł |
| **BUILD FAILED** | upstream bez modyfikacji (brak ECM i 3 innych pakietów) |
| **RUNTIME VERIFIED** | offscreen: kontrolki z §7.3 w trybie jasnym/ciemnym, Menu/Popup/Dialog/InfoBar/Window/NavigationView, 3 błędy `LingmoStyle`, timer 1 Hz |
| **NOT VERIFIED** | moduł `Compatible/` (X11/KF6), oryginalny port `GraphicalEffects` (prywatne API), `LingmoHotkey`/QHotkey, aplikacja `example/`, zachowanie w realnej sesji Wayland/Wayfire (CSD, move/resize, blur), interakcja wejścia (hover/press/klawiatura), HiDPI/fractional scaling, czytnik ekranu, wiązania Pythona, build `.deb`, build na Debianie 14 |

---

## 8. Klasyfikacja REUSE / ADAPT / REIMPLEMENT / REJECT

„ADAPT” oznacza w tym audycie **adaptację wzorca/koncepcji** — nie kopiowanie kodu (powody w §10).

| # | Komponent / element | Klasyfikacja | Uzasadnienie techniczne |
|---|---|---|---|
| 1 | `LingmoTheme` — model kolorów semantycznych + tryb Light/Dark/System | **ADAPT** (wzorzec) | Dobry kształt API (nazwane role, przeliczanie w C++, reakcja na `ThemeChange`). Implementacja do odrzucenia: timer 1 Hz, polling tapety, wartości WinUI |
| 2 | `LingmoAccentColor` — rampa 7 stopni na akcent | **ADAPT** (wzorzec) | Rampa jest rozsądnym modelem dla akcentów; własna paleta Tuxona i reguły kontrastu |
| 3 | `LingmoTextStyle` — nazwana rampa typograficzna | **ADAPT** (wzorzec) | Nazwane style (Caption…Display) są właściwe; TuxonUI powinno skalować z fontem systemowym (pt/scale), nie sztywne px |
| 4 | Tokeny radius w `LingmoUnits` | **ADAPT** (wzorzec) | Idea skali promieni słuszna; wartości i wykonanie (literały w kontrolkach) nie |
| 5 | `LingmoUnits` (gridUnit/spacing/iconSizes) | **REIMPLEMENT** | Kopia Kirigami Units; tylko 2 stopnie spacingu; TuxonUI potrzebuje pełnej skali spacing/elevation/motion |
| 6 | `LingmoAcrylic` — warstwy materiału (blur + luminosity + tint + noise) | **ADAPT** (koncepcja warstw) / **REJECT** (implementacja) | Blur w scenie aplikacji jest kosztowny i dubluje blur Wayfire; Tuxon wymaga blur kompozytora z poziomami jakości |
| 7 | `LingmoControlBackground`, `LingmoShadow` | **REIMPLEMENT** | Prosta technika (bevel gradientem, cień warstwami); łatwiej napisać na tokenach elewacji |
| 8 | Button (wszystkie warianty) | **REIMPLEMENT** | Model stanów OK, ale zahardkodowane kolory, podwójne `disabled`/`enabled`, kod MIT→GPL bez nagłówków |
| 9 | TextBox / TextField | **REIMPLEMENT** | j.w.; 4 literały kolorów placeholdera |
| 10 | CheckBox | **REIMPLEMENT** | wskaźnik oparty o glif fontu o niejasnej licencji |
| 11 | Switch | **REJECT** | w `src/` nie istnieje; w `LingmoStyle` to niezmieniony Qt Universal |
| 12 | Slider | **REIMPLEMENT** | trywialny; brak wartości dodanej |
| 13 | ComboBox (`LingmoStyle/ComboBox`) | **REJECT** | błąd runtime (`ComboBox.qml:133`) |
| 14 | `LingmoDropDownBox` | **REIMPLEMENT** | to przycisk z menu, wzorzec wart posiadania |
| 15 | Menu / MenuItem | **REIMPLEMENT** | przycięty tekst w runtime |
| 16 | Popup | **REIMPLEMENT** | trywialny |
| 17 | `LingmoCustomDialog` | **REIMPLEMENT** | przepełnienie stopki w runtime; API przez `property var` callbacki |
| 18 | Card (`LingmoFrame`) | **REIMPLEMENT** | brak prawdziwego Card; trywialna ramka |
| 19 | ScrollView / `LingmoScrollBar` | **REIMPLEMENT** | ScrollView = Universal; ScrollBar z rozszerzaniem — wzorzec do odtworzenia |
| 20 | ListView delegate (`ItemDelegate`) | **REJECT** | niezmieniony Qt Universal |
| 21 | ToolTip | **REIMPLEMENT** | trywialny |
| 22 | `LingmoIcon` + `LingmoIconDef.h` + `FluentIcons.ttf` | **REJECT** | ryzyko licencyjne fontu (§10.1); Tuxon ma `tuxon-icons` i motywy XDG |
| 23 | `iconthemeprovider` (Compatible) — ikony z motywu XDG | **REIMPLEMENT** | właściwy kierunek (freedesktop icon theme), ale napisany pod FishUI/X11; Qt ma `QIcon::fromTheme` + `image://` |
| 24 | `LingmoNavigationView`, `LingmoPanelItem*` | **REJECT** (kod) / **REIMPLEMENT** (wzorzec nawigacji) | 1361 linii QML z logiką w JS — sprzeczne z „QML is presentation”; tryby Open/Compact/Minimal są przydatne dla aplikacji ustawień |
| 25 | `LingmoRouter` | **REJECT** | wielookienkowy router w JS; aplikacje Tuxona nie potrzebują tej abstrakcji na etapie M55 |
| 26 | `LingmoTabView` | **REJECT** | przewijanie timerem 10 ms `repeat: true` |
| 27 | `LingmoInfoBar` | **REIMPLEMENT** | wzorzec toastu w aplikacji przydatny; powiadomienia systemowe należą do powłoki |
| 28 | `LingmoProgressRing`, `LoadingButton`, `ProgressButton`, `Badge` | **REIMPLEMENT** | proste; brak przewagi kodu |
| 29 | `LingmoWindow`, `LingmoAppBar`, `LingmoFrameless` | **REJECT** | CSD + `FramelessWindowHint`; Tuxon ma dekoracje Wayfire (`wayfire-plugins/decoration`); 959 linii natywnej obsługi głównie pod Windows DWM |
| 30 | `LingmoHotkey`, `LingmoHotkeyPicker`, QHotkey | **REJECT** | KGlobalAccel przez `org.kde.KWin` lub X11; globalne skróty to odpowiedzialność kompozytora/powłoki |
| 31 | `src/GraphicalEffects` (port) | **REJECT** | prywatne API Qt Quick; Debian dostarcza `qml6-module-qt5compat-graphicaleffects`, a Qt ≥ 6.5 ma `MultiEffect` |
| 32 | `LingmoStyle` jako implementacja | **REJECT** | 37/51 plików = Qt Universal; 3 błędy runtime; niespójny wygląd |
| 33 | „Biblioteka dostarcza styl QQC2, by zwykłe kontrolki wyglądały natywnie” | **ADAPT** (wzorzec architektoniczny) | słuszne: TuxonUI powinno mieć własny styl Qt Quick Controls (np. na bazie `QtQuick.Templates`), obok komponentów `Tuxon*` |
| 34 | `Compatible/thememanager` — zmiana motywu przez sygnały D-Bus | **ADAPT** (wzorzec zdarzeniowy) / **REJECT** (kod) | push zamiast polling — dobry; ale usługa `com.lingmo.Settings`; Tuxon powinien użyć `org.freedesktop.portal.Settings` (`org.freedesktop.appearance`) lub własnej usługi |
| 35 | `Compatible/platforms/linux/*` (blur/shadow/window helper) | **REJECT** | X11 (`_KDE_NET_WM_BLUR_BEHIND_REGION`) i KWin (`KWindowShadow`) — na Wayfire nie działają |
| 36 | `Compatible/qqmlsortfilterproxymodel` | **REUSE — wyłącznie z oryginalnego upstreamu** (jeśli kiedyś potrzebny) | MIT, Pierre-Yves Siret; nie przez LingmoUI |
| 37 | `Compatible/wheelhandler`, `newiconitem`, `managedtexturenode` | **REJECT** | kopie fragmentów Kirigami/Plasma (LGPL) bez wartości dla TuxonUI; Qt Quick ma własne `WheelHandler`/`Image`/`QIcon::fromTheme` |
| 38 | `LingmoUIPy` (wiązania Pythona) | **REJECT** | poza zakresem Tuxona |
| 39 | Pakietowanie (`debian/`) | **REJECT** | pusty `debian/copyright`, `QT_SELECT=5`, nieobsługiwane flagi CMake, niespójne wersje |

**Bilans (wg klasyfikacji głównej, 39 pozycji):** REUSE z LingmoUI: **0** (#36 tylko z oryginalnego upstreamu MIT); ADAPT (wzorce, bez kodu): **7** (#1-4, #6, #33, #34); REIMPLEMENT: **16**; REJECT: **15** (w #24 wzorzec nawigacji do odtworzenia od zera).

---

## 9. Zgodność z architekturą Tuxon

| Kryterium | Ocena | Uzasadnienie |
|---|---|---|
| Debian 13 Trixie (Qt 6.8.2) | **częściowo** | podzbiór działa z Qt 6.8.2; pełny build wymaga ECM + 3 pakietów `-dev`; prywatne API Qt w GraphicalEffects |
| Debian 14 Forky (Qt 6.11.2 w `forky`/`sid` wg `qa.debian.org/madison`, `qt6-declarative 6.11.2+dfsg-5`) | **ryzyko, NOT VERIFIED** | kopia stylu Universal zamrożona na ~6.8; prywatne API Qt Quick; projekt nieutrzymywany — nikt nie dostosuje go do 6.11 |
| Qt Quick/QML | tak | ale 514 ostrzeżeń `unqualified` utrudnia kompilację QML (qmlcachegen/qmltc) |
| Wayland | **słabo** | CSD i `FramelessWindowHint`; blur/cienie tylko X11/KWin; hotkey tylko KWin |
| Brak zależności od Plasma/KDE | **nie** (upstream) | ECM wymagany przy budowaniu; KF6WindowSystem/KGlobalAccel; D-Bus `org.kde.plasmashell`, `org.kde.KWin` |
| Osobna biblioteka QML | technicznie tak | `qt_add_qml_module`, instalacja do `QT_INSTALL_QML` |
| Pakiet Debiana | **nie w obecnej formie** | `debian/copyright` niezgodny z Policy; mieszane licencje wymagające pełnej inwentaryzacji |
| Wydajność (idle ≈ 0, bez pollingu) | **nie** | timer 1 Hz w singletonie ładowanym przez każdą kontrolkę; timer 10 ms w TabView |
| Bezpieczeństwo/kiosk | neutralne | biblioteka UI nie egzekwuje polityk — zgodnie z zasadą „UI hiding is never enforcement” to i tak zadanie backendu |
| Tożsamość wizualna | **nie** | wartości 1:1 z WinUI/Windows 11 (`#0078D4`, 83/167 ms, rampa Caption…Display, NavigationView) — wbrew zasadzie „nie kopiujemy żadnego projektu 1:1” |

---

## 10. Ryzyka licencyjne i techniczne

### 10.1 Licencyjne

| ID | Ryzyko | Poziom | Dowód |
|---|---|---|---|
| L1 | **Font ikon `src/Font/FluentIcons.ttf`** — tabela `name`: „© 2025 Lingmo Community & © 2021 Microsoft Corporation”, utworzony w FontCreator 15; kody PUA i nazwy (`GlobalNavButton=0xe700`, `Wifi=0xe701`, `Settings=0xe713`, `ChromeClose=0xe8bb`) odpowiadają nazewnictwu Segoe MDL2/Segoe Fluent Icons. Te fonty Microsoftu nie są wydane na licencji open source. **Silna przesłanka, nie rozstrzygnięcie prawne.** | **wysoki** | odczyt tabeli `name` (skrypt Pythona), `LingmoIconDef.h:9-457` |
| L2 | Kod FluentUI (MIT) przelicencjonowany w agregacie na GPL-3.0, **bez nagłówków w 71/72 plikach**; nota MIT zachowana tylko w `THIRD_PARTY_COPYING_INFO` | średni | §2.3 |
| L3 | **Zamiana właściciela praw autorskich** Cutefish → Lingmo w `Compatible/` (commit `79ea258`) | średni (provenance/zaufanie) | `git show 79ea258` |
| L4 | `debian/copyright` bez stanz `Files:`/`License:` — pakiet nie spełnia Debian Policy | średni | `debian/copyright` |
| L5 | GPL-3.0 dla całości: użycie kodu LingmoUI wymusiłoby GPL-3 na TuxonUI i — przez import modułu QML — rodziłoby pytania o licencje aplikacji firm trzecich korzystających z TuxonUI | **wysoki** (decyzja architektoniczna) | `LICENSE`, README („'or later' not stated”) vs nagłówki FishUI („version 3 or later”) — niespójność |
| L6 | Mozaika licencji: MIT (FluentUI, SortFilterProxyModel), GPL-3 (FishUI/Lingmo), LGPL-3/GPL (Qt Universal), LGPL-2.0+ (Kirigami/Plasma), BSD/FDL/GPL3-except (GraphicalEffects), BSD-3 (QHotkey) | średni | §2.3 |

### 10.2 Techniczne

| ID | Ryzyko | Poziom |
|---|---|---|
| T1 | Brak utrzymania upstreamu od 2025-05 — pełny koszt utrzymania po stronie Tuxona | wysoki |
| T2 | Timer 1 Hz w `LingmoTheme` (zmierzony) — narusza zasadę „idle CPU ≈ 0, no polling” | wysoki |
| T3 | Prywatne API Qt Quick (GraphicalEffects) i Qt Gui (Compatible) — pęka przy aktualizacjach Qt | średni |
| T4 | Trzy równoległe implementacje tych samych kontrolek (`src/`, `LingmoStyle/`, `Compatible/lingmo-style/`) | średni |
| T5 | Błędy runtime w `LingmoStyle` (3) i błędy layoutu (Menu, Dialog) | średni |
| T6 | Logika w QML/JS (NavigationView 1361 l., Router, TabView) — wbrew „QML is presentation; C++ is application logic” | średni |
| T7 | CSD w `LingmoWindow` koliduje z dekoracjami Wayfire Tuxona | średni |
| T8 | Brak tokenów ruchu/elewacji/spacing i poziomów jakości efektów | średni |
| T9 | Niespójne numery wersji (3.0.0 / 3.1.1 / 3.1.3) i nieobsługiwane flagi w `debian/rules` | niski |

---

## 11. Rekomendacje dla dalszego M54

1. **Nie importować kodu LingmoUI do TuxonUI** — ani jako zależności, ani jako forka, ani fragmentami. Brak komponentu, którego koszt przepisania byłby wyższy niż koszt licencyjny i utrzymaniowy.
2. **Przenieść do TDL jako koncepcje (bez kodu)**: role kolorów semantycznych + Light/Dark/System; rampy akcentu; nazwaną rampę typograficzną; skalę radius; warstwowy model materiału (blur/luminosity/tint/noise) — realizowany przez **blur Wayfire**, a nie w scenie; dostarczanie własnego **stylu Qt Quick Controls** obok komponentów `Tuxon*`; zdarzeniową propagację motywu (push).
3. **Wymagania do architektury TuxonUI (wnioski z błędów LingmoUI):**
   - jedna implementacja każdej kontrolki; komponenty odwołują się **wyłącznie do tokenów** (do sprawdzenia lintem: zakaz literałów kolorów/czasów/promieni w kontrolkach);
   - tokeny także dla ruchu (czas/easing), elewacji, spacingu i **poziomów jakości efektów** Full/Balanced/Performance/Minimal;
   - **brak timerów w singletonach motywu**; zmiana motywu wyłącznie zdarzeniowo;
   - typografia skalowana z ustawieniem fontu systemowego;
   - bez prywatnego API Qt; kod QML czysty dla `qmllint` (bez `unqualified`), by umożliwić `qmlcachegen`;
   - ikony z motywu XDG (`tuxon-icons`), bez fontów ikon o niejasnym pochodzeniu;
   - okna aplikacji z dekoracjami po stronie serwera (Wayfire) jako domyślne;
   - kontrast WCAG AA jako kryterium akceptacji tokenów (w LingmoUI `fontTertiary` = 2.43:1).
4. **Jeśli właściciel chce odniesienia kodowego** do wzorców Fluent-like w QML, właściwym źródłem jest **oryginalny FluentUI (MIT)**, nie LingmoUI — ale tylko jako lektura referencyjna; jego wartości wizualne to WinUI, a font ikon ma ten sam problem co L1.
5. **Następny krok M54 (Task 2):** inwentaryzacja obecnego UI TDE — `shell/qml` (6 plików), `lock/qml` (1), `display-settings/qml` (1) — i wyciągnięcie faktycznie używanych wartości (kolory, promienie, spacing, czasy animacji, blur) jako materiału wejściowego do TDL.

---

## 12. Kwestie wymagające decyzji właściciela

| ID | Decyzja | Dlaczego teraz |
|---|---|---|
| D1 | Akceptacja zasady „zero kodu LingmoUI w TuxonUI” (tylko wzorce koncepcyjne) | określa zakres M55 |
| D2 | **Licencja TuxonUI** (np. LGPL-3.0 / MPL-2.0 / MIT / GPL-3.0) | od niej zależy, czy kod GPL może kiedykolwiek wejść do TuxonUI i jak licencjonować aplikacje korzystające z biblioteki |
| D3 | Czy oryginalny FluentUI (MIT) może służyć jako lektura referencyjna przy M55 | rozdziela inspirację od derywacji |
| D4 | Strategia ikon: wyłącznie motywy XDG (`tuxon-icons`) czy dopuszczalny własny font ikon | L1 |
| D5 | Czy TuxonUI dostarcza **styl QQC2** (np. `QtQuick.Controls.Tuxon`), komponenty `Tuxon*`, czy oba | architektura biblioteki (Task 4) |
| D6 | Dekoracje okien aplikacji: SSD z Wayfire (zalecane) czy dopuszczalne CSD w aplikacjach Tuxona | wpływa na komponent Window |
| D7 | Kanał propagacji motywu: `xdg-desktop-portal` Settings (`org.freedesktop.appearance`) czy własna usługa D-Bus Tuxona | zdarzeniowość i zgodność z GTK/Qt |
| D8 | Minimalna wersja Qt dla TuxonUI (6.8 z Trixie) i polityka wobec Forky (6.11) | zasady API (np. `MultiEffect`) |
| D9 | Czy audyt „na starszym systemie” wymaga powtórzenia na konkretnej maszynie z zainstalowanym LingmoUI (nie zidentyfikowałem jej na `kitaro`) — moim zdaniem **nie zmieni to rekomendacji**, bo werdykt wynika z kodu źródłowego, historii i testów runtime | domknięcie formalne Task 1 |

---

## 13. Werdykt

Dla poszczególnych części:

| Część | Rekomendacja |
|---|---|
| Biblioteka komponentów TuxonUI (wszystkie kontrolki, okno, nawigacja, styl QQC2, efekty, ikony, hotkeys, pakietowanie) | **RECOMMENDATION: REIMPLEMENT TUXONUI** |
| Koncepcje: role kolorów semantycznych, Light/Dark/System, rampy akcentu, rampa typograficzna, skala radius, warstwy materiału (na blur Wayfire), styl QQC2 dostarczany przez bibliotekę, zdarzeniowa propagacja motywu | **RECOMMENDATION: ADAPT SELECTED PATTERNS** (bez kopiowania kodu) |
| Bezpośrednie użycie komponentów LingmoUI | **nie rekomenduję** (`REUSE SELECTED COMPONENTS` — brak kandydatów) |
| Dalsze badanie LingmoUI | **nie jest potrzebne** do decyzji architektonicznej (D9 jako ewentualne domknięcie formalne) |

---

### Załącznik A — odtworzenie

```bash
# źródła (scratchpad, poza repozytorium TDE)
git clone https://github.com/LingmoOS/LingmoUI lingmoui      # HEAD 8f453a1
git clone --depth 1 https://github.com/zhuzichu520/FluentUI fluentui   # 7e33a2f (porównanie)
# build upstreamu (oczekiwany błąd ECM)
cmake -S lingmoui -B build-upstream -DCMAKE_BUILD_TYPE=Release
# harness (lokalny materiał roboczy, nieopublikowany): build/m54-task1-lingmoui-audit/harness/{CMakeLists.txt,host.cpp,tests/,shim/}
cmake -S harness -B harness/build -DLINGMO_SRC=$PWD/lingmoui && cmake --build harness/build
env -u WAYLAND_DISPLAY -u DISPLAY DBUS_SESSION_BUS_ADDRESS=unix:path=/nonexistent \
    QT_QPA_PLATFORM=offscreen QML_IMPORT_PATH=harness/shim \
    [QT_QUICK_CONTROLS_STYLE=QtQuick.Controls.LingmoStyle] [HOLD_MS=32000] \
    harness/build/lingmo-audit-host harness/tests/<gallery>.qml out.png [dark]
```
