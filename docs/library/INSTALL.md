# TuxonUI 0.1 — budowanie, pakiety Debiana, instalacja

Status: **TuxonUI 0.1.0** (M55.5, M55.5A; niezależny audyt końcowy M55.6 z wynikiem pozytywnym). Oficjalne pakiety wydania 0.1.0 są budowane ze źródeł taga `v0.1.0` i dołączane do wydania w repozytorium GitHub razem z `SHA256SUMS`; repozytorium APT jeszcze nie istnieje. [Informacja o wydaniu](../releases/TUXONUI-0.1.0.md). Wersja biblioteki 0.x: API nie jest stabilne ([architektura §5.3](../architecture/ARCHITECTURE.md#53-wersjonowanie)).

Powiązane:
- [pakietowanie i licencjonowanie](../architecture/PACKAGING-AND-LICENSING.md);
- [API fundamentów](FOUNDATION-API.md), [styl i Gallery](STYLE.md), [komponenty](COMPONENTS-API.md).

Platforma docelowa: Debian 13 (trixie), Qt 6.8, Wayland i Wayfire. Biblioteka nie zależy od KDE Plasma, KWin ani KDE Frameworks.

## 1. Pakiety

Pakiet źródłowy `tuxonui` tworzy pięć pakietów binarnych:

| Pakiet | Zawartość | Kto go potrzebuje |
|---|---|---|
| `libtuxonui0` | `libTuxonUI.so.0` — runtime C++ | każda aplikacja z TuxonUI |
| `qml6-module-tuxon-ui` | moduły QML `Tuxon.UI`, `Tuxon.UI.Style`, `Tuxon.UI.Components` (i wewnętrzny `Tuxon.UI.impl`) w `/usr/lib/<multiarch>/qt6/qml/Tuxon/UI/` | każda aplikacja z TuxonUI |
| `libtuxonui-dev` | nagłówki `/usr/include/TuxonUI/`, `libTuxonUI.so`, konfiguracja CMake | tylko budowanie aplikacji |
| `tuxonui-tokens` | pliki JSON tokenów w `/usr/share/tuxonui/tokens/` z notą MIT | narzędzia spoza QML; biblioteka go nie potrzebuje |
| `tuxonui-gallery` | aplikacja demonstracyjna `tuxonui-gallery` | opcjonalnie; nic od niej nie zależy |

Aplikacja użytkowa zależy wyłącznie od `libtuxonui0` i `qml6-module-tuxon-ui`. Nie wymaga pakietów deweloperskich, narzędzi Qt, tokenów ani Gallery.

`qml6-module-tuxon-ui` zależy od `qt6-svg-plugins`: ikony motywów są w formacie SVG, a bez wtyczki Qt ich nie wczytuje. Konkretny motyw ikon nie jest wymagany (Gallery zaleca `adwaita-icon-theme`).

**Zalecany** przez `qml6-module-tuxon-ui`: `fonts-noto-core` — fallback fontu, jeśli brak Selawika.

Font interfejsu Selawik nie jest częścią pakietów TuxonUI ([Typography System §2](../design-language/typography/TYPOGRAPHY-SYSTEM.md)). Wybór rodziny fontu:

| Środowisko | Wybrana rodzina | `Typography.familyStatus` |
|---|---|---|
| zainstalowany Selawik | Selawik | `primary` |
| brak Selawika, zainstalowany Noto Sans | Noto Sans | `fallback` |
| brak obu | font systemowy Qt | `system` |

Przyszły pakiet `tuxon-fonts` dostarczy Selawik. Po jego powstaniu moduł QML dostanie wobec niego relację `Recommends`.

## 2. Budowanie ze źródeł (CMake)

```sh
cmake -S . -B build -DCMAKE_BUILD_TYPE=RelWithDebInfo -DCMAKE_INSTALL_PREFIX=<prefiks>
cmake --build build -j2
ctest --test-dir build --output-on-failure
cmake --install build
```

| Opcja | Znaczenie |
|---|---|
| `TUXONUI_BUILD_TESTS` (ON) | testy |
| `TUXONUI_QML_INSTALL_DIR` | katalog modułów QML względem prefiksu; Debian: `lib/<multiarch>/qt6/qml` |

- Biblioteka buduje się wyłącznie jako współdzielona.
- W prefiksie prywatnym wtyczki QML znajdują bibliotekę przez `RUNPATH`.
- Testy wymagają `dbus-daemon`, `fontconfig`, `fonts-dejavu-core`, `fonts-noto-core`, `adwaita-icon-theme`, `qt6-svg-plugins` i modułów QML z `debian/control`. Testy fontu głównego rejestrują się tylko przy zainstalowanym Selawiku.

## 3. Budowanie pakietów Debiana

Pakietowanie jest w katalogu `debian/`:
- `debhelper` 13 z CMake;
- `Rules-Requires-Root: no`;
- format źródła `3.0 (quilt)`, wersja `0.1.0-1`.

```sh
sudo apt build-dep .            # Build-Depends z debian/control
dpkg-buildpackage -us -uc -b    # tylko pakiety binarne
lintian ../tuxonui_0.1.0-1_amd64.changes
```

- Pakiety buduje się w czystym środowisku Debiana 13 (chroot, kontener), aby wykryć brakujące `Build-Depends`.
- Pełny build źródłowy wymaga `tuxonui_0.1.0.orig.tar.gz` z otagowanego wydania: binaria dystrybucyjne powstają wyłącznie z otagowanych źródeł ([pakietowanie §3](../architecture/PACKAGING-AND-LICENSING.md#3-obowiązki-licencyjne-w-pakietach)).
- `DEB_BUILD_OPTIONS=nocheck` pomija testy.

Gallery to osobny projekt CMake (`gallery/`). `debian/rules` buduje ją po bibliotece, względem instalacji w `debian/tmp`. Pusta zmienna `TUXONUI_GALLERY_QML_IMPORT_DIR` sprawia, że Gallery nie wkompilowuje ścieżki budowania i korzysta z domyślnej ścieżki importu Qt.

## 4. Instalacja, aktualizacja, odinstalowanie

Pakiety wydania pobiera się z wydania `v0.1.0` w repozytorium GitHub razem z `SHA256SUMS` i sprawdza przed instalacją:

```sh
sha256sum -c --ignore-missing SHA256SUMS
sudo apt install ./libtuxonui0_0.1.0-1_amd64.deb ./qml6-module-tuxon-ui_0.1.0-1_amd64.deb
# opcjonalnie: ./tuxonui-gallery_0.1.0-1_amd64.deb ./libtuxonui-dev_0.1.0-1_amd64.deb ./tuxonui-tokens_0.1.0-1_all.deb
```

- Aktualizacja odbywa się przez APT. Zależności `(= wersja)` utrzymują spójną wersję biblioteki i modułów QML.
- Odinstalowanie: `sudo apt purge tuxonui-gallery qml6-module-tuxon-ui libtuxonui0 libtuxonui-dev tuxonui-tokens`. Pakiety nie mają plików konfiguracyjnych ani danych użytkownika, więc `purge` nie zostawia plików.
- Gallery można usunąć niezależnie od biblioteki.
- Moduł QML zależy od `qt6-declarative-private-abi`, bo wtyczki stylu korzystają z prywatnego API Qt Quick Templates. Aktualizacja Qt w Debianie wymaga przebudowy pakietów TuxonUI.

## 5. Użycie w aplikacji

**CMake** (z `libtuxonui-dev`):

```cmake
find_package(Qt6 6.8 REQUIRED COMPONENTS Gui Quick)
find_package(TuxonUI 0.1 REQUIRED)        # 0.x: zgodna tylko ta sama wersja pomniejsza
target_link_libraries(app PRIVATE Qt6::Gui Qt6::Quick TuxonUI::TuxonUI)
```

**C++** — styl wybiera się przed pierwszym silnikiem QML:

```cpp
QGuiApplication app(argc, argv);
TuxonUI::initializeStyle();   // nie nadpisuje jawnego QT_QUICK_CONTROLS_STYLE
QQmlApplicationEngine engine;
```

**QML** — standardowy `import QtQuick.Controls` oraz `import Tuxon.UI` i `import Tuxon.UI.Components`.

Zasady:
- Moduły QML są w domyślnej ścieżce importu Qt, więc aplikacja z pakietu nie ustawia `QML_IMPORT_PATH` ani `LD_LIBRARY_PATH`.
- Jawny wybór innego stylu (`QT_QUICK_CONTROLS_STYLE=Fusion`) jest respektowany: `initializeStyle()` zwraca `false`.
- Aplikacja deklaruje zależność od `libtuxonui0` (przez `${shlibs:Depends}`) i od `qml6-module-tuxon-ui` (jawnie, bo moduły QML nie są wykrywane automatycznie).
- Aplikacja nie dołącza kopii biblioteki i nie osadza jej QML. Linkowanie jest wyłącznie dynamiczne ([pakietowanie §4](../architecture/PACKAGING-AND-LICENSING.md#4-techniczne-aspekty-lgpl)).
- Tryb System korzysta z portalu XDG (`org.freedesktop.portal.Settings`). Bez portalu z tym interfejsem obowiązuje motyw jasny, a przyczynę podają `Theme.source` i `Theme.diagnostics`.

## 6. Gallery z pakietu

- Uruchomienie: `tuxonui-gallery` albo pozycja „TuxonUI Gallery” w menu (`org.tuxonlabs.TuxonUIGallery.desktop`).
- Opcje: `man tuxonui-gallery`.
- Skala Qt jest wybierana przy starcie (`QT_SCALE_FACTOR=1.5 tuxonui-gallery`). Skalę tekstu można zmieniać w trakcie działania.
- `tuxonui-gallery --screenshot DIR` z `QT_QPA_PLATFORM=offscreen` zapisuje wszystkie strony w motywie jasnym i ciemnym.

## 7. Wyniki walidacji M55.5

| Obszar | Wynik |
|---|---|
| build pakietów w czystym Debianie 13, testy w buildzie | 28/28 |
| `lintian` | 0 błędów |
| izolowana instalacja w czystym Debianie 13 (offscreen): instalacja bez pakietów zalecanych, zależności, obsługa SVG z kontrolą negatywną, Gallery, `find_package`, aplikacja bez `-dev` i Gallery, motywy, jawny styl, ponowna instalacja, aktualizacja, `purge` | 69/69 |
| test podmiany biblioteki (pakietowanie §6, wariant pakietowy) | PASS |
| Gallery z pakietu na rzeczywistym Wayfire 0.11 | działa; Selawik jako font główny; skale Qt 125, 150, 200% bez przycinania |

Ograniczenia:
- Aktualizacja testowana względem lokalnego buildu testowego, bo poprzednie wydanie nie istnieje.
- Przezroczystości na poziomie kompozytora nie sprawdzono: brak adaptera środowiska zgłaszającego możliwość. Obowiązuje Opaque.
- Dostępność — stan w [COMPONENTS-P1 §23](../design-language/components/COMPONENTS-P1.md):
  - ogłaszanie InfoBanner i akcja `Press` nawigacji potwierdzone zdarzeniami i wywołaniem AT-SPI na Wayfire 0.11;
  - poziom nagłówka nie trafia do AT-SPI (Qt 6.8);
  - z czytnikiem ekranu nie zweryfikowano.
